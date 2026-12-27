# Builds the mod as Kronos wants it, from the feature folders in src\.
#   .\build.ps1          makes build\cursed_vanilla_plus, ready to copy into cod25\kronos\mods
#   .\build.ps1 -Zip     also packs it as build\cursed_vanilla_plus.zip
#   .\build.ps1 -Tools   also builds the tool mods of tools\, each in build\<its name>
# In src\ each feature has its own folder. Kronos reads flat folders: every script
# in scripts\, every menu and HUD file in lua\, every picture in images\. So this only
# collects the files. One thing it changes: it writes the game's own names in the place of our
# readable labels. Menu and HUD files: GAME_NAMES.<label>, from src\core\ui\shared_game_names.lua.
# Scripts: GAME_<label>, from src\core\scripts\game_names.gsc.
param([switch]$Zip, [switch]$Tools)
$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'src'
$modId = 'cursed_vanilla_plus'
$target = Join-Path $PSScriptRoot "build\$modId"

$folderOfType = @{ '.gsc' = 'scripts'; '.lua' = 'lua'; '.png' = 'images' }
# Lists of labels: read by this script, not installed
$gameNamesFile = Join-Path $source 'core\ui\shared_game_names.lua'
$scriptGameNamesFile = Join-Path $source 'core\scripts\game_names.gsc'
$files = @(Get-ChildItem $source -Recurse -File | Where-Object { $folderOfType.ContainsKey($_.Extension) -and $_.FullName -notin $gameNamesFile, $scriptGameNamesFile })

# In the game all files of a type share one folder, so a name may exist only once
$double = @($files | Group-Object Name | Where-Object { $_.Count -gt 1 })
if ($double) {
    throw "The same file name in two folders: $(($double | ForEach-Object { $_.Name }) -join ', ')"
}
foreach ($file in $files) {
    # Scripts of all installed mods share one name space, so ours carry the mod's name
    if ($file.Extension -ne '.png' -and -not $file.Name.StartsWith($modId)) {
        throw "The name must start with ${modId}: $($file.FullName)"
    }
    # Kronos runs only Lua files that end like this
    if ($file.Extension -eq '.lua' -and -not $file.Name.EndsWith('_post.lua')) {
        throw "The name must end with _post.lua: $($file.FullName)"
    }
}

# The names of the game that several menu and HUD files share: label -> hash
$gameNames = @{}
foreach ($line in [IO.File]::ReadAllLines($gameNamesFile)) {
    if ($line -cmatch '^\s+([A-Z0-9_]+)\s*=\s*"(0x[0-9a-f]{16})",') {
        if ($gameNames.ContainsKey($Matches[1]) -or $gameNames.ContainsValue($Matches[2])) {
            throw "Twice in shared_game_names.lua: $($Matches[1]) or its hash"
        }
        $gameNames[$Matches[1]] = $Matches[2]
    }
}

# The names of the game in the scripts: label -> hash
$scriptGameNames = @{}
foreach ($line in [IO.File]::ReadAllLines($scriptGameNamesFile)) {
    if ($line -cmatch '^\s*(//|$)') { continue }
    if ($line -cnotmatch '^(GAME_[A-Z0-9_]+)\s*=\s*((?:var|function|hash)_[0-9a-f]+);') {
        throw "Not a label in game_names.gsc: $line"
    }
    if ($scriptGameNames.ContainsKey($Matches[1]) -or $scriptGameNames.ContainsValue($Matches[2])) {
        throw "Twice in game_names.gsc: $($Matches[1]) or its hash"
    }
    $scriptGameNames[$Matches[1]] = $Matches[2]
}

# The text of a script, with every GAME_<label> replaced by its hash
function Get-FilledInScript($file) {
    $text = [IO.File]::ReadAllText($file.FullName)
    $code = [regex]::Replace($text, '//[^\r\n]*', '')    # a comment may name a hash we do not use
    $written = [regex]::Match($code, '\b(var|function|hash)_[0-9a-f]{12,16}\b')
    if ($written.Success) {
        throw "Give $($written.Value) a label in game_names.gsc, used in $($file.Name)"
    }
    return [regex]::Replace($text, '\bGAME_\w+', {
        param($found)
        if (-not $scriptGameNames.ContainsKey($found.Value)) {
            throw "$($found.Value) is not in game_names.gsc, used in $($file.Name)"
        }
        return $scriptGameNames[$found.Value]
    })
}

# The text of a menu or HUD file, with every GAME_NAMES.<label> replaced by its hash
function Get-FilledIn($file) {
    $text = [IO.File]::ReadAllText($file.FullName)
    foreach ($label in $gameNames.Keys) {
        if ($text.Contains("`"$($gameNames[$label])`"")) {
            throw "Write GAME_NAMES.$label, not its hash, in $($file.Name)"
        }
    }
    return [regex]::Replace($text, '\bGAME_NAMES\.(\w+)', {
        param($found)
        $label = $found.Groups[1].Value
        if (-not $gameNames.ContainsKey($label)) {
            throw "GAME_NAMES.$label is not in shared_game_names.lua, used in $($file.Name)"
        }
        return "`"$($gameNames[$label])`""
    })
}

if (Test-Path $target) { Remove-Item $target -Recurse -Force }
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $source 'mod.json') $target
foreach ($file in $files) {
    $folder = Join-Path $target $folderOfType[$file.Extension]
    New-Item -ItemType Directory -Force $folder | Out-Null
    if ($file.Extension -eq '.lua') {
        [IO.File]::WriteAllText((Join-Path $folder $file.Name), (Get-FilledIn $file))    # UTF-8
    } elseif ($file.Extension -eq '.gsc') {
        [IO.File]::WriteAllText((Join-Path $folder $file.Name), (Get-FilledInScript $file))
    } else {
        Copy-Item $file.FullName $folder
    }
}
Write-Host "Built $($files.Count + 1) files -> $target"

# The tool mods already have the folders Kronos wants, so they only get the names filled in
if ($Tools) {
    foreach ($toolMod in (Get-ChildItem (Join-Path $PSScriptRoot 'tools') -Recurse -Filter 'mod.json')) {
        $tool = $toolMod.Directory
        $toolTarget = Join-Path $PSScriptRoot "build\$($tool.Name)"
        if (Test-Path $toolTarget) { Remove-Item $toolTarget -Recurse -Force }
        New-Item -ItemType Directory -Force $toolTarget | Out-Null
        Copy-Item $toolMod.FullName $toolTarget
        foreach ($file in (Get-ChildItem $tool.FullName -Recurse -File | Where-Object { $_.Extension -in '.gsc', '.lua' })) {
            $folder = Join-Path $toolTarget $folderOfType[$file.Extension]
            New-Item -ItemType Directory -Force $folder | Out-Null
            $text = if ($file.Extension -eq '.lua') { Get-FilledIn $file } else { Get-FilledInScript $file }
            [IO.File]::WriteAllText((Join-Path $folder $file.Name), $text)
        }
        Write-Host "Built the tool $($tool.Name)"
    }
}

if ($Zip) {
    $zipFile = "$target.zip"
    Compress-Archive -Path $target -DestinationPath $zipFile -Force
    Write-Host "Packed -> $zipFile"
}
