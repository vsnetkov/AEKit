Set-StrictMode -Version Latest

function Select-MenuIds([string[]]$Choices,[string[]]$Defaults,[string]$Question) {
    for ($i=0;$i -lt $Choices.Count;$i++) {
        $mark = if ($Defaults -ccontains $Choices[$i]) { '*' } else { ' ' }
        Write-Host ('  {0,2}. [{1}] {2}' -f ($i+1),$mark,$Choices[$i])
    }
    $answer = Read-Host $Question
    if (-not $answer) { return ,@($Defaults) }
    if ($answer -eq '-') { return ,@() }
    $ids = @()
    foreach ($v in $answer.Split(',')) {
        $n=0
        if (-not [int]::TryParse($v.Trim(),[ref]$n) -or $n -lt 1 -or $n -gt $Choices.Count) { throw 'Invalid menu selection.' }
        $ids += $Choices[$n-1]
    }
    return ,$ids
}
function Invoke-Wizard($Defs) {
    Write-Host 'AEKit Workspace Installer'
    $language = Read-Host 'Language (ru/en, default ru)'
    if (-not $language) { $language='ru' }
    if ($language -cnotin @('ru','en')) { throw 'Invalid language.' }
    $msg = $Defs.wizard.$language
    $root = Read-Host $msg.root
    $mode = Read-Host $msg.mode
    if (-not $mode) { $mode='New' }
    if ($mode -notin @('New','Extend')) { throw 'Invalid mode.' }
    $mode = if ($mode -eq 'New') { 'New' } else { 'Extend' }
    $preset = Read-Host $msg.preset
    if (-not $preset) { $preset='developer' }
    $config = New-PresetConfig $preset $language $Defs
    Write-Host $msg.categories
    $config.categories = Select-MenuIds $Defs.categories $config.categories $msg.choose
    $custom = Read-Host $msg.custom
    if ($custom) { $config.customCategories=@($custom.Split(',') | ForEach-Object { $_.Trim() }) }
    Write-Host $msg.modules
    $config.modules = Select-MenuIds $Defs.modules $config.modules $msg.choose
    if ($config.modules -ccontains 'CustomTemplates') {
        Write-Host $msg.templateWarning
        $templates = @()
        for ($i=0;$i -lt 8;$i++) {
            $path = Read-Host $msg.template
            if (-not $path) { break }
            $name = [IO.Path]::GetFileName($path)
            if ($name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,47}\.md\z') { throw 'Only safe Markdown template filenames are accepted.' }
            $templates += [pscustomobject]@{name=$name;content=(Read-Text $path 16384)}
        }
        $config.customTemplates=$templates
    }
    return [pscustomobject]@{Root=$root;Mode=$mode;Config=$config;Message=$msg}
}
function Show-SetupPlan($Plan) {
    Write-Host ''
    Write-Host ("Target: " + $Plan.root + " | " + $Plan.mode)
    foreach ($e in $Plan.entries) {
        Write-Host ('{0,-22} {1,-10} {2}' -f $e.action,$e.kind,$e.path)
    }
    Write-Host ("Create: " + $Plan.counts.create + " | Keep: " + $Plan.counts.keep)
    Write-Host ("Plan SHA256: " + $Plan.planHash)
    Write-Host 'Existing files are not validated or overwritten. No files have been created by preview.'
}
