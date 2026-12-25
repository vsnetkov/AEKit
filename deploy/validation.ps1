Set-StrictMode -Version Latest
$script:Utf8 = New-Object System.Text.UTF8Encoding($false, $true)
function Get-Hash([byte[]]$Bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-', '') }
    finally { $sha.Dispose() }
}
function Read-NodeKind([string]$Path) {
    try { $a = [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { return 'Missing' }
    catch [IO.DirectoryNotFoundException] { return 'Missing' }
    if ($a -band [IO.FileAttributes]::ReparsePoint) { throw "Reparse point refused: $Path" }
    if ($a -band [IO.FileAttributes]::Directory) { return 'Directory' }
    return 'File'
}
function Get-NodeKind([string]$Path) {
    # Probe one component at a time. Never ask the OS about a descendant
    # until its parent is known to be a real directory.
    if ($Path -notmatch '^[A-Za-z]:\\') { throw 'Absolute local path required.' }
    $current=[IO.Path]::GetPathRoot($Path)
    $parts=@($Path.Substring($current.Length).Split('\') | Where-Object { $_ -ne '' })
    if (@($parts | Where-Object { $_ -in @('.','..') }).Count) { throw 'Noncanonical path.' }
    $kind=Read-NodeKind $current
    foreach ($part in $parts) {
        if ($kind -eq 'Missing') { return 'Missing' }
        if ($kind -ne 'Directory') { throw 'Ancestor is not a directory.' }
        $current=[IO.Path]::Combine($current,$part)
        $kind=Read-NodeKind $current
    }
    return $kind
}
function Assert-Chain([string]$Path) {
    [void](Get-NodeKind $Path)
}
function Test-DeviceName([string]$Name) {
    return $Name -match '^(CON|CONIN\$|CONOUT\$|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|\z)'
}
function Resolve-LocalPath([string]$Path) {
    if (-not $Path -or $Path.Length -gt 240) { throw 'Empty or overlong path.' }
    $p = $Path.Replace('/', '\').TrimEnd('\')
    if ($p -notmatch '^[A-Za-z]:\\' -or $p.Length -le 3) { throw 'Use an absolute local path below the drive root.' }
    foreach ($part in $p.Substring(3).Split('\')) {
        if (-not $part -or $part -in @('.', '..', '.git') -or $part -match '[<>:"/\\|?*~\x00-\x1f]|[. ]\z' -or (Test-DeviceName $part)) { throw 'Invalid or reserved path segment.' }
    }
    $full = [IO.Path]::GetFullPath($p)
    $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($full))
    if ($drive.DriveType -ne [IO.DriveType]::Fixed) { throw 'Only fixed local drives are supported.' }
    Assert-Chain $full
    return $full
}
function Test-Within([string]$Path, [string]$Parent) {
    $a = $Path.TrimEnd('\'); $b = $Parent.TrimEnd('\')
    return $a.Equals($b, [StringComparison]::OrdinalIgnoreCase) -or $a.StartsWith($b + '\', [StringComparison]::OrdinalIgnoreCase)
}
function Assert-Root([string]$Root, [string]$Kit, [string]$Mode) {
    $rootPath = Resolve-LocalPath $Root
    if (Test-Within $rootPath $Kit) { throw 'Target must not be inside AEKit source.' }
    if ((Get-NodeKind ([IO.Path]::GetDirectoryName($rootPath))) -ne 'Directory') { throw 'Target parent must already exist.' }
    foreach ($p in @($env:SystemRoot, $env:ProgramFiles, [Environment]::GetEnvironmentVariable('ProgramFiles(x86)'), $env:ProgramData)) {
        if ($p -and ((Test-Within $rootPath $p) -or (Test-Within $p $rootPath))) { throw 'System directories are not allowed.' }
    }
    if ($env:USERPROFILE -and (Test-Within $env:USERPROFILE $rootPath)) { throw 'User profile root or ancestor refused.' }
    $parent = $rootPath
    while ($parent) {
        if ((Get-NodeKind ([IO.Path]::Combine($parent, '.git'))) -ne 'Missing') { throw 'Do not install into a Git working tree.' }
        $next = [IO.Path]::GetDirectoryName($parent)
        if (-not $next -or $next -eq $parent) { break }
        $parent = $next
    }
    $kind = Get-NodeKind $rootPath
    if ($kind -eq 'File') { throw 'Target is a file.' }
    if ($Mode -eq 'Extend' -and $kind -ne 'Directory') { throw 'Extend requires an existing workspace directory.' }
    if ($Mode -eq 'New' -and $kind -eq 'Directory') {
        $it = [IO.Directory]::EnumerateFileSystemEntries($rootPath).GetEnumerator()
        try { if ($it.MoveNext()) { throw 'New requires an empty target. Use Extend.' } }
        finally { $it.Dispose() }
    }
    return $rootPath
}
function Read-Bounded([string]$Path, [int]$Limit) {
    $p = Resolve-LocalPath $Path
    if ((Get-NodeKind $p) -ne 'File') { throw "Input is not a file: $p" }
    $stream = [IO.File]::Open($p, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
    try {
        if ($stream.Length -gt $Limit) { throw 'Input size limit exceeded.' }
        $reader = [IO.BinaryReader]::new($stream)
        try {
            $bytes = $reader.ReadBytes([int]$stream.Length)
            if ($bytes.Length -ne $stream.Length) { throw 'Input changed during read.' }
            return ,$bytes
        } finally { $reader.Dispose() }
    } finally { $stream.Dispose() }
}
function Read-Text([string]$Path, [int]$Limit = 262144) {
    $bytes = Read-Bounded $Path $Limit
    $s = $script:Utf8.GetString($bytes)
    if ($s.Length -and $s[0] -eq [char]0xFEFF) { $s = $s.Substring(1) }
    return $s
}
function Assert-ExactFields($Obj, [string[]]$Fields) {
    if ($null -eq $Obj -or $Obj -isnot [pscustomobject]) { throw 'Expected JSON object.' }
    $names = @($Obj.PSObject.Properties.Name)
    if ($names.Count -ne $Fields.Count) { throw 'Unexpected configuration fields.' }
    foreach ($f in $Fields) { if ($names -cnotcontains $f) { throw 'Unexpected configuration fields.' } }
}
function Assert-Array($Value, [int]$Max) {
    if ($Value -isnot [array] -or $Value.Count -gt $Max) { throw 'Expected bounded JSON array.' }
}
function Assert-Name([string]$Name) {
    if ($Name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,47}\z' -or (Test-DeviceName $Name)) { throw 'Invalid directory or template name.' }
}
function Select-Ids($Value, [string[]]$Allowed) {
    Assert-Array $Value $Allowed.Count
    $seen = @{}
    foreach ($v in $Value) {
        if ($v -isnot [string] -or $Allowed -cnotcontains $v -or $seen.ContainsKey($v)) { throw 'Invalid or duplicate selection.' }
        $seen[$v] = $true
    }
    return ,@($Allowed | Where-Object { $seen.ContainsKey($_) })
}
function Normalize-Config($Config, $Defs) {
    Assert-ExactFields $Config @('schema','language','categories','customCategories','modules','customTemplates')
    if ($Config.schema -isnot [string] -or $Config.schema -cne 'AEKit.Setup.v1') { throw 'Unsupported setup schema.' }
    if ($Config.language -isnot [string] -or @('ru','en') -cnotcontains $Config.language) { throw 'Unsupported language.' }
    $categories = Select-Ids $Config.categories $Defs.categories
    $modules = Select-Ids $Config.modules $Defs.modules
    Assert-Array $Config.customCategories 16
    $reserved = @('Products','Clients','Business','Media','Web','Internal','Archive','_Workspace')
    $seen = @{}; $custom = @()
    foreach ($v in $Config.customCategories) {
        if ($v -isnot [string]) { throw 'Custom category must be a string.' }
        $parts = $v.Split('/')
        if ($parts.Count -eq 1) {
            Assert-Name $parts[0]
            if ($reserved -contains $v) { throw 'Use built-in category selector.' }
        } elseif ($parts.Count -eq 2 -and $parts[0] -ceq 'Internal') {
            Assert-Name $parts[1]
            if ($Defs.categories -contains $v) { throw 'Use built-in category selector.' }
        } else { throw 'Custom categories must be Name or Internal/Name.' }
        if ($seen.ContainsKey($v)) { throw 'Duplicate custom category.' }
        $seen[$v] = $true; $custom += $v
    }
    Assert-Array $Config.customTemplates 8
    $seen = @{}; $templates = @()
    foreach ($v in $Config.customTemplates) {
        Assert-ExactFields $v @('name','content')
        if ($v.name -isnot [string] -or $v.name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,47}\.md\z') { throw 'Only named Markdown templates supported.' }
        Assert-Name ([IO.Path]::GetFileNameWithoutExtension($v.name))
        if ($v.content -isnot [string] -or $script:Utf8.GetByteCount($v.content) -gt 16384 -or $v.content.Contains([char]0)) { throw 'Invalid or oversized Markdown template.' }
        if ($seen.ContainsKey($v.name)) { throw 'Duplicate template name.' }
        $seen[$v.name] = $true; $templates += [pscustomobject][ordered]@{name=$v.name;content=$v.content}
    }
    if ($templates.Count -and $modules -cnotcontains 'CustomTemplates') { throw 'Select CustomTemplates before adding personal templates.' }
    return [pscustomobject][ordered]@{
        schema='AEKit.Setup.v1';language=$Config.language;categories=@($categories)
        customCategories=@($custom | Sort-Object);modules=@($modules)
        customTemplates=@($templates | Sort-Object -Property name)
    }
}
function New-PresetConfig([string]$Preset, [string]$Language, $Defs) {
    $p = $Defs.presets.PSObject.Properties[$Preset]
    if (-not $p) { throw 'Unknown preset.' }
    return [pscustomobject][ordered]@{
        schema='AEKit.Setup.v1';language=$Language;categories=@($p.Value.categories)
        customCategories=@();modules=@($p.Value.modules);customTemplates=@()
    }
}
