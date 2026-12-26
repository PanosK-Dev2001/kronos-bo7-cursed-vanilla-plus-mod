# Builds the mod as Kronos wants it, from the feature folders in src\.
#   .\build.ps1          makes build\cursed_vanilla_plus, ready to copy into cod25\kronos\mods
#   .\build.ps1 -Zip     also packs it as build\cursed_vanilla_plus.zip
# In src\ each feature has its own folder. Kronos reads flat folders: every script
# in scripts\, every menu and HUD file in lua\, every picture in images\. So this only
# collects the files. One thing it changes: in the menu and HUD files it writes the game's
# names from src\core\ui\shared_game_names.lua in the place of GAME_NAMES.<label>.
param([switch]$Zip)
$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'src'
$modId = 'cursed_vanilla_plus'
$target = Join-Path $PSScriptRoot "build\$modId"

$folderOfType = @{ '.gsc' = 'scripts'; '.lua' = 'lua'; '.png' = 'images' }
$gameNamesFile = Join-Path $source 'core\ui\shared_game_names.lua'    # read by this script, not installed
$files = @(Get-ChildItem $source -Recurse -File | Where-Object { $folderOfType.ContainsKey($_.Extension) -and $_.FullName -ne $gameNamesFile })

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
    } else {
        Copy-Item $file.FullName $folder
    }
}
Write-Host "Built $($files.Count + 1) files -> $target"

if ($Zip) {
    $zipFile = "$target.zip"
    Compress-Archive -Path $target -DestinationPath $zipFile -Force
    Write-Host "Packed -> $zipFile"
}
