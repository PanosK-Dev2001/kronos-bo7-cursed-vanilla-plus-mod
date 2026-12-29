# Checks the whole mod without starting the game. Run it after every change, before deploy.ps1.
#   .\check.ps1                          everything
#   .\check.ps1 -Only weapon_tabs        only the Lua tests with this in their name
#   .\check.ps1 -KronosDir "E:\...\kronos" -LuaDll "E:\...\lua51.dll"   other install locations
# What it does:
#   1. builds the mod and the tools of tools\ (build.ps1), which also checks file names and GAME_NAMES labels,
#      and checks that the description in mod.json fits in the Workshop
#   2. compiles every game script with Kronos's own compiler
#   3. checks that every function our scripts call exists, in the same script or another one: the
#      compiler does not look, so a wrong name would only show up as a match that does not load
#      The same for level.cvp_ constants that are read but never set (level.tt_ in the test tools)
#   4. runs the Lua tests in tests\ on the built files, with Lua 5.1 out of OBS Studio, and checks
#      that every test is in the folder of its feature, as in src\
# The last line says whether everything passed; the exit code is 0 only then.
# It cannot replace a match: what the game itself does is not checked here.
param(
    [string]$Only = '',
    [string]$KronosDir = 'D:\Games\Kronos BO7\cod25\kronos',
    [string]$LuaDll = 'C:\Program Files\obs-studio\bin\64bit\lua51.dll'
)
$ErrorActionPreference = 'Stop'

$compiler = Join-Path $KronosDir 'tools\acts.exe'
if (-not (Test-Path $compiler)) { throw "Script compiler not found: $compiler (pass -KronosDir)" }
if (-not (Test-Path $LuaDll)) { throw "Lua 5.1 not found: $LuaDll (install OBS Studio, or pass -LuaDll)" }

$builtMod = Join-Path $PSScriptRoot 'build\cursed_vanilla_plus'
$workFolder = Join-Path ([IO.Path]::GetTempPath()) "cursed_vanilla_plus_check_$PID"
New-Item -ItemType Directory -Force $workFolder | Out-Null
$problems = New-Object System.Collections.Generic.List[string]

function Add-Problem([string]$Text) {
    $problems.Add($Text)
    Write-Host "  FAIL $Text" -ForegroundColor Red
}

# ---- 1. Description ----
# The Kronos launcher keeps this many characters of a description and cuts off the rest (read in the launcher, 2026-12-29)
$LONGEST_DESCRIPTION = 599
function Test-DescriptionFits {
    $description = ([IO.File]::ReadAllText((Join-Path $builtMod 'mod.json')) | ConvertFrom-Json).description
    if ($description.Length -gt $LONGEST_DESCRIPTION) { Add-Problem "mod.json: the description has $($description.Length) characters, the Workshop shows $LONGEST_DESCRIPTION" }
}

# ---- 2. Compile ----
function Test-ScriptsCompile($Scripts) {
    foreach ($script in $Scripts) {
        Copy-Item $script.FullName $workFolder
        Push-Location $workFolder
        # The compiler writes its errors to stderr, which PowerShell 5.1 would stop on
        $ErrorActionPreference = 'Continue'
        $answer = & $compiler gscc $script.Name -o $script.BaseName -g bo7 -p bo7 --name "custom_scripts/$($script.Name)" 2>&1 | ForEach-Object { "$_" }
        $exitCode = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        Pop-Location
        if ($exitCode -ne 0 -or -not (Test-Path (Join-Path $workFolder "$($script.BaseName).gscc"))) {
            Add-Problem "$($script.Name) does not compile: $(($answer | Where-Object { $_ -match '\.gsc#|error' }) -join ' | ')"
        }
    }
}

# ---- 3. Calls to our own functions ----
# The text without comments and without what stands in quotes
function Get-CodeOnly($File) {
    $text = [IO.File]::ReadAllText($File.FullName)
    return [regex]::Replace($text, '"(?:\\.|[^"\\\r\n])*"|//[^\r\n]*|/\*[\s\S]*?\*/', { param($found) if ($found.Value[0] -eq '"') { '""' } else { '' } })
}

function Test-Calls($Scripts) {
    $scriptOfNamespace = @{}
    foreach ($script in $Scripts) {
        $code = Get-CodeOnly $script
        $functions = @{}    # name -> is it private?
        foreach ($found in [regex]::Matches($code, '(?m)^\s*function\s+((?:(?:private|autoexec|event)\s+)*)(\w+)\s*\(')) {
            $functions[$found.Groups[2].Value] = $found.Groups[1].Value -match 'private'
        }
        $namespace = [regex]::Match($code, '(?m)^\s*#namespace\s+(\w+)\s*;').Groups[1].Value
        $scriptOfNamespace[$namespace] = @{ File = $script.BaseName; Functions = $functions }
    }
    $callsChecked = 0
    foreach ($script in $Scripts) {
        $code = Get-CodeOnly $script
        $loaded = @([regex]::Matches($code, '(?m)^\s*#using\s+custom_scripts\\(\w+)\s*;') | ForEach-Object { $_.Groups[1].Value })
        foreach ($name in $loaded) {
            if (-not ($Scripts | Where-Object { $_.BaseName -eq $name })) { Add-Problem "$($script.Name) loads $name, which does not exist" }
        }
        # Calls inside the script, and functions handed over with &
        $own = ($scriptOfNamespace.Values | Where-Object { $_.File -eq $script.BaseName }).Functions
        foreach ($name in ([regex]::Matches($code, "(?<![\w:.])&?((?:cvp|tt)_\w+)\s*\(|&((?:cvp|tt)_\w+)(?!\w|::)") | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Sort-Object -Unique)) {
            $callsChecked++
            if (-not $own.ContainsKey($name)) { Add-Problem "$($script.Name) calls $name, which it does not have" }
        }
        foreach ($call in ([regex]::Matches($code, '\b((?:cvp|tt)_\w+)::(\w+)') | ForEach-Object { $_.Value } | Sort-Object -Unique)) {
            $callsChecked++
            $namespace, $function = $call -split '::'
            $target = $scriptOfNamespace[$namespace]
            if ($null -eq $target) { Add-Problem "$($script.Name) calls $call, but no script has that namespace"; continue }
            if (-not $target.Functions.ContainsKey($function)) { Add-Problem "$($script.Name) calls $call, which does not exist"; continue }
            if ($target.File -eq $script.BaseName) { continue }
            if ($target.Functions[$function]) { Add-Problem "$($script.Name) calls $call, which is private" }
            if ($loaded -notcontains $target.File) { Add-Problem "$($script.Name) calls $call without #using custom_scripts\$($target.File);" }
        }
    }
    return $callsChecked
}

# A constant that is read but set nowhere (a misspelled name) is undefined in the game. The mod's
# scripts and the test tools' are checked together: a tool may set a field that the mod reads.
function Test-FieldsAreSet($Scripts) {
    $codeOfAll = ($Scripts | ForEach-Object { Get-CodeOnly $_ }) -join "`n"
    $set = @{}
    foreach ($found in [regex]::Matches($codeOfAll, "\blevel\.((?:cvp|tt)_\w+)(?:\s*\[[^\]]*\])*\s*(?:=(?!=)|\+\+|\+=|-=)")) { $set[$found.Groups[1].Value] = 1 }
    $read = [regex]::Matches($codeOfAll, "\blevel\.((?:cvp|tt)_\w+)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($name in $read) {
        if (-not $set.ContainsKey($name)) { Add-Problem "level.$name is read, but never set" }
    }
}

# ---- 4. Lua tests ----
function Import-Lua {
    $code = @'
using System; using System.Runtime.InteropServices;
public static class CheckLua {
    const string Dll = @"LUA_DLL"; const CallingConvention C = CallingConvention.Cdecl; const int Globals = -10002;
    [DllImport(Dll, CallingConvention = C)] static extern IntPtr luaL_newstate();
    [DllImport(Dll, CallingConvention = C)] static extern void luaL_openlibs(IntPtr lua);
    [DllImport(Dll, CallingConvention = C)] static extern int luaL_loadfile(IntPtr lua, string file);
    [DllImport(Dll, CallingConvention = C)] static extern int lua_pcall(IntPtr lua, int arguments, int results, int handler);
    [DllImport(Dll, CallingConvention = C)] static extern IntPtr lua_tolstring(IntPtr lua, int index, IntPtr length);
    [DllImport(Dll, CallingConvention = C)] static extern void lua_pushstring(IntPtr lua, string text);
    [DllImport(Dll, CallingConvention = C)] static extern void lua_setfield(IntPtr lua, int index, string name);
    [DllImport(Dll, CallingConvention = C)] static extern void lua_close(IntPtr lua);
    static string Error(IntPtr lua) { return Marshal.PtrToStringAnsi(lua_tolstring(lua, -1, IntPtr.Zero)); }
    // Each returns the error, or null.
    public static string Syntax(string file) {
        IntPtr lua = luaL_newstate();
        try { return luaL_loadfile(lua, file) == 0 ? null : Error(lua); } finally { lua_close(lua); }
    }
    // The test reads the file it tests from MOD_FILE and writes its results to OUT_FILE.
    public static string Run(string test, string modFile, string outFile) {
        IntPtr lua = luaL_newstate();
        try {
            luaL_openlibs(lua);
            lua_pushstring(lua, modFile); lua_setfield(lua, Globals, "MOD_FILE");
            lua_pushstring(lua, outFile); lua_setfield(lua, Globals, "OUT_FILE");
            if (luaL_loadfile(lua, test) != 0 || lua_pcall(lua, 0, 0, 0) != 0) return Error(lua);
            return null;
        } finally { lua_close(lua); }
    }
}
'@
    Add-Type $code.Replace('LUA_DLL', $LuaDll)
}

# tests\<feature>\test_<name>.lua tests cursed_vanilla_plus_<name>_post.lua, which is in src\<feature>\ or src\<feature>\ui\
function Get-TestedFile($Test) {
    $name = $Test.BaseName -replace "^test_", ""
    return Join-Path $builtMod "lua\cursed_vanilla_plus_${name}_post.lua"
}

function Test-TestFolders($Tests) {
    $testsFolder = Join-Path $PSScriptRoot 'tests'
    $sourceFolder = Join-Path $PSScriptRoot 'src'
    foreach ($test in $Tests) {
        $testedName = Split-Path (Get-TestedFile $test) -Leaf
        $source = Get-ChildItem $sourceFolder -Recurse -Filter $testedName | Select-Object -First 1
        if (-not $source) { continue }    # Invoke-LuaTests reports it
        $feature = $source.DirectoryName.Substring($sourceFolder.Length) -replace '\\ui$', ''
        $rightFolder = $testsFolder + $feature
        if ($test.DirectoryName -ne $rightFolder) { Add-Problem "$($test.Name) belongs in tests$feature, like the file it tests" }
    }
}

function Invoke-LuaTests($Tests) {
    $passed = 0
    foreach ($test in $Tests) {
        $testedFile = Get-TestedFile $test
        if (-not (Test-Path $testedFile)) { Add-Problem "$($test.Name): the file it tests is gone, $testedFile"; continue }
        $outFile = Join-Path $workFolder "$($test.BaseName).out"
        $luaError = [CheckLua]::Run($test.FullName, $testedFile, $outFile)
        $lines = @(if (Test-Path $outFile) { [IO.File]::ReadAllLines($outFile) })
        $passedHere = @($lines | Where-Object { $_ -match '^\s*PASS' }).Count
        $passed += $passedHere
        foreach ($line in ($lines | Where-Object { $_ -match '^\s*FAIL' })) { Add-Problem "$($test.BaseName): $($line.Trim() -replace '^FAIL ', '')" }
        if ($luaError) { Add-Problem "$($test.BaseName) stopped: $luaError" }
        elseif ($passedHere -eq 0) { Add-Problem "$($test.BaseName) checked nothing" }
    }
    return $passed
}

try {
    & (Join-Path $PSScriptRoot 'build.ps1') -Tools
    Test-DescriptionFits
    $scripts = @(Get-ChildItem (Join-Path $builtMod 'scripts') -Filter *.gsc)
    $luaFiles = @(Get-ChildItem (Join-Path $builtMod 'lua') -Filter *.lua)
    # The tools of tools\, built beside the mod
    $builtTools = @(Get-ChildItem (Join-Path $PSScriptRoot 'tools') -Recurse -Filter 'mod.json' | ForEach-Object { Join-Path $PSScriptRoot "build\$($_.Directory.Name)" })
    $toolScripts = @(Get-ChildItem $builtTools -Recurse -Filter *.gsc)
    $toolLuaFiles = @(Get-ChildItem $builtTools -Recurse -Filter *.lua)
    $tests = @(Get-ChildItem (Join-Path $PSScriptRoot 'tests') -Recurse -Filter "test_*$Only*.lua")
    if (-not $tests) { throw "No test in tests\ has '$Only' in its name" }

    if (-not $Only) {
        $allScripts = $scripts + $toolScripts
        Write-Host "Scripts: compiling $($scripts.Count) of the mod, $($toolScripts.Count) of the tools"
        Test-ScriptsCompile $allScripts
        $calls = Test-Calls $allScripts
        Test-FieldsAreSet $allScripts
        Write-Host "Scripts: checked $calls calls to functions of ours"
    }
    Import-Lua
    foreach ($file in $luaFiles + $toolLuaFiles) {
        $syntaxError = [CheckLua]::Syntax($file.FullName)
        if ($syntaxError) { Add-Problem "Lua syntax: $syntaxError" }
    }
    Copy-Item (Join-Path $PSScriptRoot 'tests\test_data\*') $workFolder    # example files: the tests look for them beside their results
    Test-TestFolders $tests
    $passed = Invoke-LuaTests $tests
    Write-Host "Lua: $($luaFiles.Count) files, $($tests.Count) tests, $passed checks passed"
    if (-not $Only) {
        $testNames = @($tests | ForEach-Object { $_.BaseName })
        foreach ($file in $luaFiles) {
            $name = $file.BaseName -replace '^cursed_vanilla_plus_', '' -replace '_post$', ''
            if ($testNames -notcontains "test_$name") { Write-Host "  no test yet: $($file.Name)" }
        }
    }
} finally {
    Remove-Item $workFolder -Recurse -Force -ErrorAction SilentlyContinue
}

if ($problems.Count) {
    Write-Host "FAILED: $($problems.Count) problem(s)" -ForegroundColor Red
    exit 1
}
Write-Host 'ALL CHECKS PASSED' -ForegroundColor Green
exit 0
