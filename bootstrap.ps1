#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName='Download')]
param(
    [Parameter(Mandatory=$true,ParameterSetName='Download')]
    [ValidatePattern('^v[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}\z')]
    [string]$Version,
    [Parameter(Mandatory=$true,ParameterSetName='Offline')]
    [string]$ArchivePath,
    [Parameter(Mandatory=$true)]
    [ValidatePattern('^[0-9A-Fa-f]{64}\z')]
    [string]$Sha256,
    [string]$StagingParent = [IO.Path]::GetTempPath(),
    [switch]$Launch
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$MaxArchive=16*1024*1024
$MaxExpanded=64*1024*1024
$MaxEntries=512
$stage=$null
$launched=$false

function Get-Hash([byte[]]$Bytes) {
    $sha=[Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-','') }
    finally { $sha.Dispose() }
}
function Read-Kind([string]$Path) {
    try { $a=[IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { return 'Missing' }
    catch [IO.DirectoryNotFoundException] { return 'Missing' }
    if ($a -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse points are not supported.' }
    if ($a -band [IO.FileAttributes]::Directory) { return 'Directory' }
    return 'File'
}
function Get-Kind([string]$Path) {
    # Probe one component at a time. Never ask the OS about a descendant
    # until its parent is known to be a real directory.
    if ($Path -notmatch '^[A-Za-z]:\\') { throw 'Absolute local path required.' }
    $current=[IO.Path]::GetPathRoot($Path)
    $parts=@($Path.Substring($current.Length).Split('\') | Where-Object { $_ -ne '' })
    if (@($parts | Where-Object { $_ -in @('.','..') }).Count) { throw 'Noncanonical path.' }
    $kind=Read-Kind $current
    foreach ($part in $parts) {
        if ($kind -eq 'Missing') { return 'Missing' }
        if ($kind -ne 'Directory') { throw 'Ancestor is not a directory.' }
        $current=[IO.Path]::Combine($current,$part)
        $kind=Read-Kind $current
    }
    return $kind
}
function Test-Name([string]$Name) {
    return ($Name -cmatch '^[A-Za-z0-9_.-]+\z' -and $Name -notin @('.','..','.git') -and
        -not $Name.EndsWith('.') -and $Name -notmatch '^(CON|CONIN\$|CONOUT\$|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|\z)')
}
function Resolve-Local([string]$Path) {
    $p=$Path.Replace('/','\').TrimEnd('\')
    if ($p -notmatch '^[A-Za-z]:\\' -or $p.Length -gt 240) { throw 'Use an absolute local path below the drive root.' }
    foreach ($s in $p.Substring(3).Split('\')) {
        if (-not $s -or $s -in @('.','..','.git') -or $s -match '[<>:"/\\|?*~\x00-\x1f]|[. ]\z' -or
            $s -match '^(CON|CONIN\$|CONOUT\$|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|\z)') { throw 'Invalid local path segment.' }
    }
    $p=[IO.Path]::GetFullPath($p)
    $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($p))
    if ($drive.DriveType -ne [IO.DriveType]::Fixed) { throw 'Only fixed local drives are supported.' }
    [void](Get-Kind $p)
    return $p
}
function Test-Within([string]$Path,[string]$Parent) {
    $p=$Path.TrimEnd('\');$a=$Parent.TrimEnd('\')
    return $p.Equals($a,[StringComparison]::OrdinalIgnoreCase) -or $p.StartsWith($a+'\',[StringComparison]::OrdinalIgnoreCase)
}
function Assert-StagingParent([string]$Path) {
    $p=Resolve-Local $Path
    if ((Get-Kind $p) -ne 'Directory') { throw 'Staging parent must exist.' }
    foreach ($sys in @($env:SystemRoot,$env:ProgramFiles,[Environment]::GetEnvironmentVariable('ProgramFiles(x86)'),$env:ProgramData)) {
        if ($sys -and ((Test-Within $p $sys) -or (Test-Within $sys $p))) { throw 'System staging location refused.' }
    }
    if ($env:USERPROFILE -and (Test-Within $env:USERPROFILE $p)) { throw 'Profile root or ancestor refused.' }
    $q=$p
    while ($q) {
        if ((Get-Kind ([IO.Path]::Combine($q,'.git'))) -ne 'Missing') { throw 'Staging inside a Git working tree is not allowed.' }
        $q=[IO.Path]::GetDirectoryName($q)
    }
    return $p
}
function Read-Limited($Stream,[long]$Limit,[Threading.CancellationToken]$Token) {
    $mem=[IO.MemoryStream]::new()
    $buf=New-Object byte[] 32768
    try {
        while ($true) {
            $Token.ThrowIfCancellationRequested()
            $task=$Stream.ReadAsync($buf,0,$buf.Length,$Token)
            $task.Wait($Token)
            $n=$task.GetAwaiter().GetResult()
            if ($n -eq 0) { break }
            if ($mem.Length+$n -gt $Limit) { throw 'Input size limit exceeded.' }
            $mem.Write($buf,0,$n)
        }
        return ,$mem.ToArray()
    } finally { $mem.Dispose() }
}
function Assert-ReleaseUri([uri]$Uri,[string]$InitialPath) {
    if (-not $Uri.IsAbsoluteUri -or $Uri.Scheme -cne 'https' -or $Uri.Port -ne 443 -or
        $Uri.UserInfo -or $Uri.Fragment) { throw 'Unapproved release URL.' }
    if ($Uri.Host -ieq 'github.com') {
        if ($Uri.AbsolutePath -cne $InitialPath -or $Uri.Query) { throw 'Unexpected GitHub release path.' }
    } elseif ($Uri.Host -in @('release-assets.githubusercontent.com','objects.githubusercontent.com')) {
        # GitHub signed asset URLs are opaque. Do not log them or forward credentials.
        if ($Uri.AbsolutePath -cnotmatch '^/github-production-release-asset(?:-[A-Za-z0-9]+)?/') { throw 'Unexpected asset delivery path.' }
    } else { throw 'Unapproved release host.' }
}
function Get-ReleaseBytes([string]$Tag) {
    Add-Type -AssemblyName System.Net.Http
    $path="/vsnetkov/AEKit/releases/download/$Tag/AEKit-$Tag.zip"
    $uri=[uri]("https://github.com"+$path)
    $handler=[Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect=$false
    $handler.UseCookies=$false
    $handler.UseDefaultCredentials=$false
    $handler.UseProxy=$false
    $client=[Net.Http.HttpClient]::new($handler)
    $client.DefaultRequestHeaders.UserAgent.ParseAdd('AEKit-Bootstrap/1')
    $timeout=[Threading.CancellationTokenSource]::new([TimeSpan]::FromSeconds(60))
    try {
        for ($i=0;$i -le 3;$i++) {
            Assert-ReleaseUri $uri $path
            $response=$null
            try {
                $response=$client.GetAsync($uri,[Net.Http.HttpCompletionOption]::ResponseHeadersRead,$timeout.Token).GetAwaiter().GetResult()
                $code=[int]$response.StatusCode
                if ($code -in @(301,302,303,307,308)) {
                    if ($i -eq 3 -or -not $response.Headers.Location) { throw 'Redirect limit or missing location.' }
                    $uri=[uri]::new($uri,$response.Headers.Location)
                    continue
                }
                if ($code -ne 200) { throw "Release download failed (HTTP $code)." }
                $length=$response.Content.Headers.ContentLength
                if ($null -ne $length -and $length -gt $MaxArchive) { throw 'Archive exceeds size limit.' }
                $streamTask=$response.Content.ReadAsStreamAsync()
                $streamTask.Wait($timeout.Token)
                $stream=$streamTask.GetAwaiter().GetResult()
                try {
                    $bytes=Read-Limited $stream $MaxArchive $timeout.Token
                    if ($null -ne $length -and $bytes.Length -ne $length) { throw 'Incomplete response.' }
                    return ,$bytes
                } finally { $stream.Dispose() }
            } finally { if ($null -ne $response) { $response.Dispose() } }
        }
        throw 'Download did not complete.'
    } finally { $timeout.Dispose();$client.Dispose();$handler.Dispose() }
}
function Read-LocalArchive([string]$Path) {
    $p=Resolve-Local $Path
    if ((Get-Kind $p) -ne 'File') { throw 'Archive does not exist.' }
    $stream=[IO.File]::Open($p,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
    try {
        if ($stream.Length -gt $MaxArchive) { throw 'Archive exceeds size limit.' }
        return ,(Read-Limited $stream $MaxArchive ([Threading.CancellationToken]::None))
    } finally { $stream.Dispose() }
}
function Get-ArchivePlan($Zip) {
    if ($Zip.Entries.Count -lt 1 -or $Zip.Entries.Count -gt $MaxEntries) { throw 'Invalid archive entry count.' }
    $names=@{}
    $total=[long]0
    $plan=[Collections.Generic.List[object]]::new()
    foreach ($e in $Zip.Entries) {
        $name=$e.FullName
        $dir=$name.EndsWith('/')
        if (-not $name.StartsWith('AEKit/',[StringComparison]::Ordinal) -or $name.Length -gt 180 -or $name.Contains('//')) { throw 'Invalid archive root or path length.' }
        $key=$name.TrimEnd('/')
        foreach ($part in $key.Split('/')) {
            if (-not (Test-Name $part)) { throw 'Unsafe archive path.' }
        }
        if ($names.ContainsKey($key)) { throw 'Duplicate archive path.' }
        # Reject symlinks, device entries, and Windows reparse flags.
        $attr=[long]$e.ExternalAttributes
        $unixType=($attr -shr 16) -band 0xF000
        if (($attr -band 0x400) -or ($unixType -notin @(0,0x4000,0x8000)) -or
            ($unixType -eq 0x4000 -and -not $dir) -or ($unixType -eq 0x8000 -and $dir)) { throw 'Unsupported archive entry type.' }
        if ($e.Length -lt 0 -or ($dir -and $e.Length -ne 0)) { throw 'Invalid archive entry size.' }
        $total+=$e.Length
        if ($total -gt $MaxExpanded) { throw 'Expanded archive exceeds size limit.' }
        $names[$key]=$dir
        $plan.Add([pscustomobject]@{Name=$key;Directory=$dir;Entry=$e})
    }
    foreach ($item in $plan) {
        $p=$item.Name
        while ($p.Contains('/')) {
            $p=$p.Substring(0,$p.LastIndexOf('/'))
            if ($names.ContainsKey($p) -and -not $names[$p]) { throw 'File used as an archive parent.' }
        }
    }
    foreach ($required in @('AEKit/setup.ps1','AEKit/deploy/validation.ps1','AEKit/deploy/plan.ps1','AEKit/deploy/wizard.ps1','AEKit/deploy/resources.json','AEKit/LICENSE','AEKit/README.md')) {
        if (-not $names.ContainsKey($required) -or $names[$required]) { throw 'Archive is missing required installer files.' }
        if (-not @($plan | Where-Object { $_.Name -ceq $required }).Count) { throw 'Required archive filename has wrong case.' }
    }
    return ,$plan.ToArray()
}
function Expand-VerifiedArchive($Plan,[string]$Stage) {
    $expanded=[long]0
    foreach ($item in $Plan) {
        $target=[IO.Path]::GetFullPath([IO.Path]::Combine($Stage,$item.Name.Replace('/','\')))
        if (-not (Test-Within $target $Stage) -or $target.Length -gt 240) { throw 'Extraction target is out of scope or too long.' }
        [void](Resolve-Local $target)
        if ($item.Directory) {
            if ((Get-Kind $target) -eq 'File') { throw 'Directory conflict.' }
            [void][IO.Directory]::CreateDirectory($target)
            [void](Resolve-Local $target)
            continue
        }
        $parent=[IO.Path]::GetDirectoryName($target)
        [void][IO.Directory]::CreateDirectory($parent)
        [void](Resolve-Local $target)
        $source=$item.Entry.Open()
        $dest=$null
        try {
            $dest=[IO.File]::Open($target,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
            $buf=New-Object byte[] 32768
            $written=[long]0
            while (($n=$source.Read($buf,0,$buf.Length)) -gt 0) {
                $written+=$n;$expanded+=$n
                if ($written -gt $item.Entry.Length -or $expanded -gt $MaxExpanded) { throw 'Expanded stream exceeds declared limits.' }
                $dest.Write($buf,0,$n)
            }
            if ($written -ne $item.Entry.Length) { throw 'Incomplete archive entry.' }
            $dest.Flush($true)
        } finally { if ($null -ne $dest) { $dest.Dispose() };$source.Dispose() }
        [void](Resolve-Local $target)
        if ([IO.FileInfo]::new($target).Length -ne $item.Entry.Length) { throw 'Extraction readback size mismatch.' }
        $sha=[Security.Cryptography.SHA256]::Create()
        $reference=$item.Entry.Open()
        $actual=$null
        try {
            $expected=[BitConverter]::ToString($sha.ComputeHash($reference))
            $actual=[IO.File]::Open($target,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
            if ([BitConverter]::ToString($sha.ComputeHash($actual)) -cne $expected) { throw 'Extraction readback hash mismatch.' }
        } finally { if ($null -ne $actual) { $actual.Dispose() };$reference.Dispose();$sha.Dispose() }
    }
}
try {
    if ($env:OS -ne 'Windows_NT') { throw 'Windows required.' }
    $parent=Assert-StagingParent $StagingParent
    if ($PSCmdlet.ParameterSetName -eq 'Offline') { $bytes=Read-LocalArchive $ArchivePath }
    else { $bytes=Get-ReleaseBytes $Version }
    if ((Get-Hash $bytes) -ine $Sha256) { throw 'SHA-256 mismatch. No extraction or execution performed.' }
    Add-Type -AssemblyName System.IO.Compression
    $mem=[IO.MemoryStream]::new($bytes,$false)
    $zip=$null
    try {
        $zip=[IO.Compression.ZipArchive]::new($mem,[IO.Compression.ZipArchiveMode]::Read,$true)
        $plan=Get-ArchivePlan $zip
        $stage=[IO.Path]::Combine($parent,'AEKit-'+[guid]::NewGuid().ToString('N'))
        [void](Resolve-Local $stage)
        if ((Get-Kind $stage) -ne 'Missing') { throw 'Staging collision.' }
        # Check lengths for all targets before first write.
        foreach ($item in $plan) {
            $target=[IO.Path]::Combine($stage,$item.Name.Replace('/','\'))
            if ($target.Length -gt 240) { throw 'Staging path too long; choose a shorter parent.' }
        }
        [void][IO.Directory]::CreateDirectory($stage)
        Expand-VerifiedArchive $plan $stage
    } finally { if ($null -ne $zip) { $zip.Dispose() };$mem.Dispose() }
    $setup=[IO.Path]::Combine($stage,'AEKit','setup.ps1')
    [void](Resolve-Local $setup)
    if ((Get-Kind $setup) -ne 'File') { throw 'Installer is missing.' }
    $report=[ordered]@{result='PASS_VERIFIED_PREPARED';sha256=$Sha256.ToUpperInvariant();staging=$stage;setup=$setup;entries=$plan.Count;launched=$false}
    if ($Launch) {
        $ps=[IO.Path]::Combine($env:SystemRoot,'System32','WindowsPowerShell','v1.0','powershell.exe')
        if ((Get-Kind $ps) -ne 'File') { throw 'Windows PowerShell not found.' }
        Write-Host ('Verified kit: '+$setup)
        $launched=$true
        & $ps -NoLogo -NoProfile -File $setup
        $code=$LASTEXITCODE
        $report.launched=$true
        $report['installerExitCode']=$code
        $report.result=if ($code -eq 0) { 'INSTALLER_EXIT_ZERO' } else { 'INSTALLER_FAILED_OR_PARTIAL' }
        $report | ConvertTo-Json -Depth 4
        exit $code
    }
    $report | ConvertTo-Json -Depth 4
    exit 0
} catch {
    # Never echo HTTP exceptions containing signed redirect URLs.
    $message=if ($_.Exception.Message -match 'https?://') { 'Download or processing failed; inspect local state.' } else { $_.Exception.Message }
    [ordered]@{result='BLOCKED_OR_PARTIAL';error=$message;staging=$stage;installerStarted=$launched;note='No automatic deletion or retry. Staging, if created, is retained.'} | ConvertTo-Json -Depth 4
    exit 1
}
