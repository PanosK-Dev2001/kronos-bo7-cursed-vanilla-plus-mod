# Builds the mod as Kronos wants it, from the feature folders in src\.
#   .\build.ps1          makes build\cursed_vanilla_plus, ready to copy into cod25\kronos\mods
#   .\build.ps1 -Zip     also packs it as build\cursed_vanilla_plus.zip
# In src\ each feature has its own folder. Kronos reads flat folders: every script
# in scripts\, every menu and HUD file in lua\, every picture in images\. So this only
# collects the files; it changes nothing in them.
param([switch]$Zip)
$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'src'
$modId = 'cursed_vanilla_plus'
$target = Join-Path $PSScriptRoot "build\$modId"

$folderOfType = @{ '.gsc' = 'scripts'; '.lua' = 'lua'; '.png' = 'images' }
$files = @(Get-ChildItem $source -Recurse -File | Where-Object { $folderOfType.ContainsKey($_.Extension) })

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

if (Test-Path $target) { Remove-Item $target -Recurse -Force }
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $source 'mod.json') $target
foreach ($file in $files) {
    $folder = Join-Path $target $folderOfType[$file.Extension]
    New-Item -ItemType Directory -Force $folder | Out-Null
    Copy-Item $file.FullName $folder
}
Write-Host "Built $($files.Count + 1) files -> $target"

if ($Zip) {
    $zipFile = "$target.zip"
    Compress-Archive -Path $target -DestinationPath $zipFile -Force
    Write-Host "Packed -> $zipFile"
}
