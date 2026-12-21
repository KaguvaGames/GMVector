# Builds the GMVector demo with Igor and runs its autotest (GMVECTOR_AUTOTEST=1). Must run in the desktop session
# (see va_task.ps1). Usage: va_run.ps1 -Root <repo folder> -Work <scratch folder> [-Speed]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = 'C:\gmx\gmvector\work', [switch]$Speed)
$ErrorActionPreference = 'Continue'
$proj = "$Root\source\GMVector_gml\GMVector.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
# a stale Igor cache runs old GML: always start clean
Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\game.zip" -ErrorAction SilentlyContinue
$bin = "$Work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $Work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$bin\game.win" "--tf=$Work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$Work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 25
    exit 1
}
'build ok'
if (Select-String -Path "$out\igor.log" -Pattern '^Error :|Final Compile\.\.\.Error' -Quiet) { 'GML ERRORS'; Select-String -Path "$out\igor.log" -Pattern 'Error :' | ForEach-Object { $_.Line }; exit 1 }
Expand-Archive "$Work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMVector'
Get-ChildItem $save -Filter 'gmvector_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -Confirm:$false
$env:GMVECTOR_AUTOTEST = '1'
if ($Speed) { $env:GMVECTOR_SPEED = '1' }  # only the speed page, with 60 rounds
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(600000)) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'gmvector_autotest_*' -File -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\gmvector_autotest_log.txt") { Get-Content "$out\gmvector_autotest_log.txt" } else { 'NO gmvector_autotest_log.txt' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|not found|failed to load' | ForEach-Object { $_.Line } | Select-Object -First 30
