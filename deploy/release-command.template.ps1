# Maintainer template. Replace all three tokens with reviewed release values.
& {
    $ErrorActionPreference='Stop'
    $version='__TAG__'
    $bootstrapSha='__BOOTSTRAP_SHA256__'
    $archiveSha='__ARCHIVE_SHA256__'
    if ($version -cnotmatch '^v[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}\z' -or
        $bootstrapSha -cnotmatch '^[A-Fa-f0-9]{64}\z' -or $archiveSha -cnotmatch '^[A-Fa-f0-9]{64}\z') {
        throw 'This is a release-command template, not an active installer.'
    }
    if ($env:OS -ne 'Windows_NT') { throw 'Windows required.' }
    function Read-StagingKind([string]$Path) {
        try { $a=[IO.File]::GetAttributes($Path) }
        catch [IO.FileNotFoundException] { return 'Missing' }
        catch [IO.DirectoryNotFoundException] { return 'Missing' }
        if ($a -band [IO.FileAttributes]::ReparsePoint) { throw 'Unsafe temporary directory.' }
        if ($a -band [IO.FileAttributes]::Directory) { return 'Directory' }
        return 'File'
    }
    function Get-StagingKind([string]$Path) {
        # Probe one component at a time. Never ask the OS about a descendant
        # until its parent is known to be a real directory.
        if ($Path -notmatch '^[A-Za-z]:\\') { throw 'Absolute local path required.' }
        $current=[IO.Path]::GetPathRoot($Path)
        $parts=@($Path.Substring($current.Length).Split('\') | Where-Object { $_ -ne '' })
        if (@($parts | Where-Object { $_ -in @('.','..') }).Count) { throw 'Noncanonical path.' }
        $kind=Read-StagingKind $current
        foreach ($part in $parts) {
            if ($kind -eq 'Missing') { return 'Missing' }
            if ($kind -ne 'Directory') { throw 'Ancestor is not a directory.' }
            $current=[IO.Path]::Combine($current,$part)
            $kind=Read-StagingKind $current
        }
        return $kind
    }
    function Resolve-StagingParent([string]$Path) {
        $p=$Path.Replace('/','\').TrimEnd('\')
        if ($p -notmatch '^[A-Za-z]:\\' -or $p.Length -gt 240) { throw 'Local temporary directory required.' }
        foreach ($part in $p.Substring(3).Split('\')) {
            if (-not $part -or $part -in @('.','..','.git') -or $part -match '[<>:"/\\|?*~\x00-\x1f]|[. ]\z' -or
                $part -match '^(CON|CONIN\$|CONOUT\$|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|\z)') { throw 'Invalid temporary path segment.' }
        }
        $p=[IO.Path]::GetFullPath($p)
        if (([IO.DriveInfo]::new([IO.Path]::GetPathRoot($p))).DriveType -ne [IO.DriveType]::Fixed) { throw 'Local temporary directory required.' }
        if ((Get-StagingKind $p) -ne 'Directory') { throw 'Temporary directory must exist.' }
        foreach ($sys in @($env:SystemRoot,$env:ProgramFiles,[Environment]::GetEnvironmentVariable('ProgramFiles(x86)'),$env:ProgramData)) {
            if ($sys -and ($p.Equals($sys,[StringComparison]::OrdinalIgnoreCase) -or $p.StartsWith($sys.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -or $sys.StartsWith($p+'\',[StringComparison]::OrdinalIgnoreCase))) { throw 'System temporary directory refused.' }
        }
        if ($env:USERPROFILE -and ($env:USERPROFILE.Equals($p,[StringComparison]::OrdinalIgnoreCase) -or $env:USERPROFILE.StartsWith($p+'\',[StringComparison]::OrdinalIgnoreCase))) { throw 'Profile root or ancestor refused.' }
        $q=$p
        while ($q) {
            if ((Get-StagingKind ([IO.Path]::Combine($q,'.git'))) -ne 'Missing') { throw 'Temporary directory is inside a Git working tree.' }
            $q=[IO.Path]::GetDirectoryName($q)
        }
        return $p
    }
    $parent=Resolve-StagingParent ([IO.Path]::GetTempPath())
    Add-Type -AssemblyName System.Net.Http
    $handler=[Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect=$false
    $handler.UseCookies=$false
    $handler.UseDefaultCredentials=$false
    $handler.UseProxy=$false
    $client=[Net.Http.HttpClient]::new($handler)
    $timer=[Threading.CancellationTokenSource]::new([TimeSpan]::FromSeconds(30))
    $memory=[IO.MemoryStream]::new()
    $response=$null;$stream=$null
    try {
        $url=[uri]("https://raw.githubusercontent.com/vsnetkov/AEKit/$version/bootstrap.ps1")
        $response=$client.GetAsync($url,[Net.Http.HttpCompletionOption]::ResponseHeadersRead,$timer.Token).GetAwaiter().GetResult()
        if ([int]$response.StatusCode -ne 200) { throw 'Bootstrap download failed.' }
        $task=$response.Content.ReadAsStreamAsync()
        $task.Wait($timer.Token)
        $stream=$task.GetAwaiter().GetResult()
        $buffer=New-Object byte[] 8192
        while ($true) {
            $timer.Token.ThrowIfCancellationRequested()
            $task=$stream.ReadAsync($buffer,0,$buffer.Length,$timer.Token)
            $task.Wait($timer.Token)
            $n=$task.GetAwaiter().GetResult()
            if ($n -eq 0) { break }
            if ($memory.Length+$n -gt 65536) { throw 'Bootstrap is too large.' }
            $memory.Write($buffer,0,$n)
        }
        $bytes=$memory.ToArray()
    } finally {
        if ($null -ne $stream) { $stream.Dispose() }
        if ($null -ne $response) { $response.Dispose() }
        $memory.Dispose();$timer.Dispose();$client.Dispose();$handler.Dispose()
    }
    $sha=[Security.Cryptography.SHA256]::Create()
    try { $actual=([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-','') }
    finally { $sha.Dispose() }
    if ($actual -ine $bootstrapSha) { throw 'Bootstrap SHA-256 mismatch.' }
    [void](Resolve-StagingParent $parent)
    $file=[IO.Path]::Combine($parent,'AEKit-bootstrap-'+[guid]::NewGuid().ToString('N')+'.ps1')
    if ((Get-StagingKind $file) -ne 'Missing' -or $file.Length -gt 240) { throw 'Invalid bootstrap staging target.' }
    $out=[IO.File]::Open($file,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $out.Write($bytes,0,$bytes.Length);$out.Flush($true) }
    finally { $out.Dispose() }
    if ((Get-StagingKind $file) -ne 'File') { throw 'Bootstrap staging readback failed.' }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ine $bootstrapSha) { throw 'Bootstrap readback mismatch.' }
    & $file -Version $version -Sha256 $archiveSha -Launch
    if ($LASTEXITCODE -ne 0) { throw 'AEKit bootstrap or installer stopped; inspect its report.' }
}
