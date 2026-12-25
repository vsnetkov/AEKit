Set-StrictMode -Version Latest

function Add-Directory($Items, [string]$Rel) {
    if ($Items.Contains($Rel)) {
        if ($Items[$Rel].Kind -ne 'Directory') { throw 'Duplicate planned path.' }
        return
    }
    if ($Rel -ne '.' -and $Rel.Contains('/')) {
        Add-Directory $Items $Rel.Substring(0, $Rel.LastIndexOf('/'))
    }
    $Items.Add($Rel, [pscustomobject]@{Path=$Rel; Kind='Directory'; Bytes=$null; CheckConfig=$false})
}
function Add-File($Items, [string]$Rel, [byte[]]$Bytes, [bool]$CheckConfig=$false) {
    if ($Items.Contains($Rel)) { throw 'Duplicate planned path.' }
    if ($Rel.Contains('/')) { Add-Directory $Items $Rel.Substring(0,$Rel.LastIndexOf('/')) }
    $Items.Add($Rel, [pscustomobject]@{Path=$Rel;Kind='File';Bytes=$Bytes;CheckConfig=$CheckConfig})
}
function Add-Text($Items, [string]$Rel, [string]$Text) {
    Add-File $Items $Rel ($script:Utf8.GetBytes($Text))
}
function Add-KitFile($Items, [string]$Target, [string]$Kit, [string]$Source) {
    Add-File $Items $Target (Read-Bounded ([IO.Path]::Combine($Kit,$Source.Replace('/','\'))) 1048576)
}
function Convert-ConfigBytes($Config) {
    return ,($script:Utf8.GetBytes(($Config | ConvertTo-Json -Depth 10 -Compress) + [char]10))
}
function Get-Target([string]$Root, [string]$Rel, [string]$Kit) {
    if ($Rel -eq '.') { return (Resolve-LocalPath $Root) }
    foreach ($s in $Rel.Split('/')) {
        if ($s -cnotmatch '^[A-Za-z0-9_.-]+\z' -or $s -in @('.','..','.git') -or $s.EndsWith('.') -or (Test-DeviceName $s)) {
            throw 'Invalid generated path.'
        }
    }
    $target = [IO.Path]::GetFullPath([IO.Path]::Combine($Root,$Rel.Replace('/','\')))
    if (-not (Test-Within $target $Root) -or (Test-Within $target $Kit) -or $target.Length -gt 240) { throw 'Generated target escapes scope or is too long.' }
    Assert-Chain $target
    $p = if ((Get-NodeKind $target) -eq 'Directory') { $target } else { [IO.Path]::GetDirectoryName($target) }
    while ($p -and (Test-Within $p $Root)) {
        if ((Get-NodeKind ([IO.Path]::Combine($p, '.git'))) -ne 'Missing') { throw 'Planned path intersects a Git working tree.' }
        if ($p -eq $Root) { break }
        $p = [IO.Path]::GetDirectoryName($p)
    }
    return $target
}
function New-CatalogHtml($Core, $Config) {
    $dirs = @($Config.categories) + @($Config.customCategories)
    $rows = ($dirs | ForEach-Object { '<li>' + [Net.WebUtility]::HtmlEncode($_) + '/</li>' }) -join [char]10
    $title = [Net.WebUtility]::HtmlEncode($Core.catalogTitle)
    $body = [Net.WebUtility]::HtmlEncode($Core.catalogText)
    return ('<!doctype html><html lang="' + $Config.language + '"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta http-equiv="Content-Security-Policy" content="default-src ''none''; style-src ''unsafe-inline''"><title>' +
        $title + '</title><style>body{font:16px/1.6 system-ui;max-width:900px;margin:40px auto;padding:0 20px;color:#243037;background:#f5f4ed}h1{font-size:36px}li{font-family:monospace}</style><main><h1>' +
        $title + '</h1><p>' + $body + '</p><p>Verification: NOT RUN</p><h2>Selected directions</h2><ul>' + $rows + '</ul></main></html>' + [char]10)
}
function New-SetupPlan([string]$Root, [string]$Mode, $Config, $Defs, [string]$Kit) {
    $Root = Assert-Root $Root $Kit $Mode
    $items = [ordered]@{}
    Add-Directory $items '.'
    foreach ($dir in @($Config.categories) + @($Config.customCategories)) {
        Add-Directory $items $dir
        if ($dir -eq 'Archive') {
            foreach ($child in @('Completed','Deprecated','Intake','Recovery')) { Add-Directory $items "Archive/$child" }
        }
    }
    foreach ($dir in @('_Workspace/standards','_Workspace/templates','_Workspace/registry','_Workspace/migration','_Workspace/scripts','_Workspace/installer/configs')) {
        Add-Directory $items $dir
    }
    $lang = $Config.language
    $core = $Defs.core.$lang
    Add-Text $items 'README.md' $core.readme
    Add-Text $items 'AGENTS.md' $core.agents
    $standard = if ($lang -eq 'ru') { 'docs/ru/engineering-standard.md' } else { 'docs/engineering-standard.md' }
    # Keep the actual kit standard, without links to unselected optional templates.
    $stdText = Read-Text ([IO.Path]::Combine($Kit,$standard.Replace('/','\')))
    $stdText = [regex]::Replace($stdText, '\[([^\]]+)\]\([^)]+\)', '$1')
    Add-Text $items '_Workspace/standards/engineering-standard.md' $stdText
    Add-KitFile $items '_Workspace/standards/AEKit-LICENSE.txt' $Kit 'LICENSE'
    $authors = (Read-Text ([IO.Path]::Combine($Kit,'AUTHORS.md'))).Replace('(LICENSE)', '(AEKit-LICENSE.txt)')
    Add-Text $items '_Workspace/standards/AEKit-AUTHORS.md' $authors

    $configBytes = Convert-ConfigBytes $Config
    if ($configBytes.Length -gt 262144) { throw 'Normalized configuration exceeds the size limit.' }
    $configHash = Get-Hash $configBytes
    $configRel = "_Workspace/installer/configs/$configHash.json"
    Add-File $items $configRel $configBytes $true

    if ($Mode -eq 'New') {
        $dirs = @($Config.categories) + @($Config.customCategories)
        $top = @($dirs | ForEach-Object { $_.Split('/')[0] } | Select-Object -Unique)
        $placement = [ordered]@{
            Schema='AEKit.PortablePlacement.v1'; Root='.'
            TopLevelDirectories=@($top + '_Workspace')
            InternalDirections=@($dirs | Where-Object { $_.StartsWith('Internal/') } | ForEach-Object { $_.Split('/')[1] })
            ProjectPaths=[ordered]@{}; ArchivedProjectPaths=[ordered]@{}
            Note='Selected directions only. No project inventory or placement verification.'
        }
        Add-Text $items '_Workspace/standards/project-placement.json' (($placement | ConvertTo-Json -Depth 8) + [char]10)
        if ($Config.modules -ccontains 'ProjectCatalog') {
            Add-Text $items 'index.html' (New-CatalogHtml $core $Config)
            Add-Text $items '_Workspace/registry/project-catalog.json' ('{"schema":"AEKit.WorkspacePlan.v1","projects":[]}' + [char]10)
        }
    }
    foreach ($mod in $Config.modules) {
        $prefix = "_Workspace/modules/$mod"
        Add-Text $items "$prefix/README.md" $Defs.guides.$mod.$lang
        if ($mod -eq 'ProjectBuilder') {
            foreach ($file in @('index.html','model.js','content.js','zip.js','ui.js','style.css','responsive.css')) {
                Add-KitFile $items "$prefix/$file" $Kit "workspace/$file"
            }
            Add-KitFile $items "$prefix/LICENSE" $Kit 'LICENSE'
            Add-KitFile $items "$prefix/AUTHORS.md" $Kit 'AUTHORS.md'
        }
        if ($mod -eq 'DocumentationKit') {
            $template = if ($lang -eq 'ru') { 'templates/ru' } else { 'templates' }
            foreach ($file in @('README.md','AGENTS.md','plan.md','CHANGELOG.md','.gitignore')) {
                Add-KitFile $items "_Workspace/templates/project/$file" $Kit "$template/project/$file"
            }
            foreach ($file in @('task.md','review.md','adr.md')) {
                Add-KitFile $items "_Workspace/templates/$file" $Kit "$template/$file"
            }
        }
        if ($mod -eq 'CustomTemplates') {
            Add-Directory $items '_Workspace/templates/custom'
            foreach ($t in $Config.customTemplates) { Add-Text $items ("_Workspace/templates/custom/" + $t.name) $t.content }
        }
    }
    $entries = New-Object 'System.Collections.Generic.List[object]'
    $internal = New-Object 'System.Collections.Generic.List[object]'
    foreach ($item in $items.Values) {
        $target = Get-Target $Root $item.Path $Kit
        $kind = Get-NodeKind $target
        if ($kind -ne 'Missing' -and $kind -ne $item.Kind) { throw "File/directory conflict: $($item.Path)" }
        $action = if ($kind -eq 'Missing') { 'CREATE' } else { 'KEEP' }
        $hash = if ($item.Kind -eq 'File') { Get-Hash $item.Bytes } else { $null }
        if ($item.CheckConfig -and $kind -eq 'File') {
            if ((Get-Hash (Read-Bounded $target 262144)) -cne $hash) { throw 'Saved configuration conflicts with its content hash.' }
            $action = 'KEEP_CONFIG_VERIFIED'
        }
        if ($action -eq 'CREATE' -and $item.Kind -eq 'File' -and (Test-Within $Kit $target)) { throw 'Cannot create over kit source.' }
        $entry = [pscustomobject][ordered]@{path=$item.Path;kind=$item.Kind;action=$action;plannedSha256=$hash}
        $entries.Add($entry)
        $internal.Add([pscustomobject]@{Entry=$entry;Target=$target;Bytes=$item.Bytes;CheckConfig=$item.CheckConfig})
    }
    # Do not mix an existing partial builder with files from another edition.
    $builderFiles = @($entries | Where-Object { $_.kind -eq 'File' -and $_.path.StartsWith('_Workspace/modules/ProjectBuilder/') })
    $builderCreate = @($builderFiles | Where-Object { $_.action -eq 'CREATE' })
    if ($builderCreate.Count -gt 0 -and $builderCreate.Count -lt $builderFiles.Count) { throw 'Partial existing ProjectBuilder. Preserve it; reconcile the complete module separately.' }
    $public = [ordered]@{
        schema='AEKit.SetupPlan.v1';root=$Root;mode=$Mode;configSha256=$configHash
        configuration=$configRel;entries=@($entries.ToArray())
        counts=[ordered]@{
            create=@($entries | Where-Object { $_.action -eq 'CREATE' }).Count
            keep=@($entries | Where-Object { $_.action -ne 'CREATE' }).Count
        }
        verification='NOT RUN'
    }
    $digest = Get-Hash ($script:Utf8.GetBytes(($public | ConvertTo-Json -Depth 10 -Compress)))
    $public.Add('planHash',$digest)
    return [pscustomobject]@{Public=[pscustomobject]$public;Items=@($internal.ToArray())}
}

function Invoke-SetupPlan($Plan, $Config, $Defs, [string]$Kit, [string]$Expected) {
    if ($Expected -cnotmatch '^[A-Fa-f0-9]{64}\z' -or $Plan.Public.planHash -ne $Expected) { throw 'Plan hash mismatch. Generate and review a new plan.' }
    # Re-evaluate the exact planned state before any write.
    $fresh = New-SetupPlan $Plan.Public.root $Plan.Public.mode $Config $Defs $Kit
    if ($fresh.Public.planHash -ne $Expected) { throw 'Plan changed before apply.' }
    $created = New-Object 'System.Collections.Generic.List[object]'
    $kept = New-Object 'System.Collections.Generic.List[object]'
    $attempt = $null
    try {
        foreach ($item in $fresh.Items) {
            $e = $item.Entry
            $attempt = $e.path
            $target = Get-Target $fresh.Public.root $e.path $Kit
            $kind = Get-NodeKind $target
            if ($e.action -ne 'CREATE') {
                if ($kind -ne $e.kind) { throw 'Existing item changed during apply.' }
                if ($item.CheckConfig -and (Get-Hash (Read-Bounded $target 262144)) -cne $e.plannedSha256) { throw 'Saved configuration changed.' }
                $kept.Add($e.path); $attempt=$null
                continue
            }
            if ($kind -ne 'Missing') { throw 'Target appeared after approval; stopped.' }
            $parent = [IO.Path]::GetDirectoryName($target)
            Assert-Chain $parent
            if ((Get-NodeKind $parent) -ne 'Directory') { throw 'Missing parent during apply.' }
            if ($e.kind -eq 'Directory') {
                [void][IO.Directory]::CreateDirectory($target)
                Assert-Chain $target
                if ((Get-NodeKind $target) -ne 'Directory') { throw 'Directory readback failed.' }
            } else {
                # Atomic no-overwrite at the file boundary, even when a file appears concurrently.
                $stream = [IO.File]::Open($target,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
                try { $stream.Write($item.Bytes,0,$item.Bytes.Length); $stream.Flush($true) }
                finally { $stream.Dispose() }
                Assert-Chain $target
                if ((Get-Hash (Read-Bounded $target 1048576)) -cne $e.plannedSha256) { throw 'Created file readback failed.' }
            }
            $created.Add([pscustomobject]@{path=$e.path;kind=$e.kind;sha256=$e.plannedSha256})
            $attempt=$null
        }
        return [pscustomobject][ordered]@{
            result='PASS_CREATED_SCOPE';planHash=$Expected;root=$fresh.Public.root
            created=@($created.ToArray());kept=@($kept.ToArray());createdCount=$created.Count;keptCount=$kept.Count
            existingContentsVerified='NO (except saved configuration)';projectVerification='NOT RUN'
            configuration=$fresh.Public.configuration
        }
    } catch {
        return [pscustomobject][ordered]@{
            result='PARTIAL_OR_BLOCKED';planHash=$Expected;root=$fresh.Public.root
            created=@($created.ToArray());kept=@($kept.ToArray());createdCount=$created.Count;keptCount=$kept.Count
            uncertainPath=$attempt;error=$_.Exception.Message
            note='No automatic deletion, rollback or retry. Inspect actual state before a new plan.'
        }
    }
}
