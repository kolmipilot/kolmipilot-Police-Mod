<#
    Runs the automated check of kolmipilot's Police Mod in Arma 3 and makes a report with screenshots.

    -Mode sp   the game loads the test mission directly (default)
    -Mode mp   a local dedicated server and one client on this computer
    -Mode all  both, one after another
    -Sections  names of files in the sections folder, for example "tablet,dialogue". Empty runs everything.
    -Arma3, -Cba, -Ace, -Mod   folders, only needed when they are not found automatically
#>
param(
    [ValidateSet("sp", "mp", "all")][string]$Mode = "sp",
    [string]$Sections = "",
    [string]$Arma3 = "",
    [string]$Cba = "",
    [string]$Ace = "",
    [string]$Mod = "",
    [int]$TimeoutMinutes = 40
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$missionName = "kolmip_autotest.Stratis"
$port = 2302

function Get-SteamLibraries {
    $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction SilentlyContinue).SteamPath
    if (-not $steam) { return @() }
    $libraries = @($steam)
    $file = Join-Path $steam "steamapps\libraryfolders.vdf"
    if (Test-Path -LiteralPath $file) {
        $libraries += Select-String -LiteralPath $file -Pattern '"path"\s+"([^"]+)"' | ForEach-Object { $_.Matches[0].Groups[1].Value -replace '\\\\', '\' }
    }
    return $libraries
}

function Find-Folder([string]$given, [string]$relative, [string]$name, [string]$help) {
    if ($given) {
        if (Test-Path -LiteralPath $given) { return (Resolve-Path -LiteralPath $given).Path }
        throw "Nie ma folderu: $given"
    }
    foreach ($library in $script:libraries) {
        $path = Join-Path $library $relative
        if (Test-Path -LiteralPath $path) { return (Resolve-Path -LiteralPath $path).Path }
    }
    throw "Nie znaleziono: $name. Podaj folder parametrem $help."
}

function Read-NewLines($state) {
    # The game keeps the log open, so it is read with shared access.
    if (-not $state.Path) {
        $file = Get-ChildItem -LiteralPath $state.Folder -Filter "*.rpt" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
        if (-not $file) { return @() }
        $state.Path = $file.FullName
    }
    $stream = New-Object System.IO.FileStream($state.Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        [void]$stream.Seek($state.Offset, [System.IO.SeekOrigin]::Begin)
        $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
        $text = $state.Rest + $reader.ReadToEnd()
        $state.Offset = $stream.Position
    } finally { $stream.Dispose() }
    $parts = $text -split "`r?`n"
    $state.Rest = $parts[-1]
    if ($parts.Count -lt 2) { return @() }
    return $parts[0..($parts.Count - 2)]
}

function Save-WindowShot($process, [string]$path) {
    $process.Refresh()
    $handle = $process.MainWindowHandle
    if ($handle -eq [IntPtr]::Zero) { return $false }
    # Always on top while the tests run, otherwise another window could end up in the picture.
    [void][KolmipWindow]::SetWindowPos($handle, [IntPtr](-1), 0, 0, 0, 0, 0x0053)
    Start-Sleep -Milliseconds 300
    $rect = New-Object KolmipWindow+RECT
    $point = New-Object KolmipWindow+POINT
    [void][KolmipWindow]::GetClientRect($handle, [ref]$rect)
    [void][KolmipWindow]::ClientToScreen($handle, [ref]$point)
    if ($rect.Right -le 0 -or $rect.Bottom -le 0) { return $false }
    $bitmap = New-Object System.Drawing.Bitmap($rect.Right, $rect.Bottom)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.CopyFromScreen($point.X, $point.Y, 0, 0, $bitmap.Size)
        $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally { $graphics.Dispose(); $bitmap.Dispose() }
    return $true
}

function ConvertTo-Html-Text([string]$text) {
    return $text.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;")
}

function Write-Report([string]$folder, [string]$runMode, $entries, $scriptErrors, [string]$problem) {
    $passed = @($entries | Where-Object { $_.Kind -eq "PASS" }).Count
    $failed = @($entries | Where-Object { $_.Kind -eq "FAIL" }).Count
    $html = New-Object System.Text.StringBuilder
    [void]$html.Append("<!DOCTYPE html><html lang='pl'><head><meta charset='utf-8'><title>Raport testów</title><style>body{font:15px/1.5 Segoe UI,sans-serif;max-width:1100px;margin:30px auto;padding:0 16px;background:#14181d;color:#e6e9ec}h2{margin-top:36px;border-bottom:1px solid #38414b}.PASS{color:#7fd38a}.FAIL{color:#ff8278;font-weight:600}.INFO{color:#a9b4bf}img{width:100%;border:1px solid #38414b}figure{margin:18px 0}small{color:#a9b4bf}pre{white-space:pre-wrap;background:#0d1013;padding:12px}</style></head><body>")
    [void]$html.Append("<h1>kolmipilot's Police Mod: raport testów ($runMode)</h1><p>$(Get-Date -Format 'yyyy-MM-dd HH:mm')</p>")
    [void]$html.Append("<p><span class='PASS'>Zaliczone: $passed</span>, <span class='FAIL'>niezaliczone: $failed</span>, błędy skryptów moda: $($scriptErrors.Count)</p>")
    if ($problem) { [void]$html.Append("<p class='FAIL'>$(ConvertTo-Html-Text $problem)</p>") }
    foreach ($entry in $entries) {
        $name = ConvertTo-Html-Text $entry.Name
        $detail = ConvertTo-Html-Text $entry.Detail
        switch ($entry.Kind) {
            "SECTION" { [void]$html.Append("<h2>$name</h2>") }
            "SHOT" { [void]$html.Append("<figure><img src='$name.png' alt='$name'><figcaption>$name</figcaption></figure>") }
            default {
                $label = @{ PASS = "OK"; FAIL = "BŁĄD"; INFO = "Informacja" }[$entry.Kind]
                [void]$html.Append("<div><span class='$($entry.Kind)'>$label</span> $name <small>$detail</small></div>")
            }
        }
    }
    if ($scriptErrors.Count -gt 0) {
        [void]$html.Append("<h2>Błędy skryptów</h2><pre>$(ConvertTo-Html-Text ($scriptErrors -join "`n"))</pre>")
    }
    [void]$html.Append("</body></html>")
    [System.IO.File]::WriteAllText((Join-Path $folder "report.html"), $html.ToString(), (New-Object System.Text.UTF8Encoding($false)))
}

function Write-SectionFilter([string]$mission) {
    if (-not $Sections) { return }
    $names = $Sections -split "," | ForEach-Object { $_.Trim() }
    foreach ($name in $names) {
        if (-not (Test-Path -LiteralPath (Join-Path $mission "sections\$name.sqf"))) { throw "Nie ma czesci testow: $name" }
    }
    Set-Content -LiteralPath (Join-Path $mission "only.sqf") -Encoding Ascii -Value ('["' + ($names -join '", "') + '"]')
}

function Invoke-Run([string]$runMode) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $results = Join-Path $root "results\$stamp-$runMode"
    $work = Join-Path ([System.IO.Path]::GetTempPath()) "kolmip-autotest-$stamp-$runMode"
    $clientProfile = Join-Path $work "client"
    $serverProfile = Join-Path $work "server"
    New-Item -ItemType Directory -Path $results, $clientProfile, $serverProfile | Out-Null

    $mods = "-mod=$cbaPath;$acePath;$modPath"
    $common = @("`"$mods`"", "-window", "-x=1600", "-y=900", "-noPause", "-noSplash", "-skipIntro", "-world=empty", "-showScriptErrors", "`"-profiles=$clientProfile`"", "-name=kolmip_test")
    $server = $null
    $client = $null
    $missionCopy = ""
    $entries = New-Object System.Collections.ArrayList
    $scriptErrors = New-Object System.Collections.ArrayList
    $problem = ""
    $finished = $false
    try {
        if ($runMode -eq "sp") {
            Copy-Item -LiteralPath (Join-Path $root $missionName) -Destination $work -Recurse
            Write-SectionFilter (Join-Path $work $missionName)
            $config = Join-Path $work "autotest.cfg"
            Set-Content -LiteralPath $config -Encoding Ascii -Value "class TestMissions { class TestCase01 { campaign = `"`"; mission = `"$(Join-Path $work $missionName)`"; }; };"
            $arguments = $common + "`"-autotest=$config`""
        } else {
            $target = Join-Path $armaPath "MPMissions\$missionName"
            if (Test-Path -LiteralPath $target) { throw "Folder $target juz istnieje. Usun go, jesli zostal po przerwanym tescie." }
            $missionCopy = $target
            Copy-Item -LiteralPath (Join-Path $root $missionName) -Destination $target -Recurse
            Write-SectionFilter $target
            $config = Join-Path $work "server.cfg"
            Set-Content -LiteralPath $config -Encoding Ascii -Value @"
hostname = "kolmip autotest";
maxPlayers = 2;
loopback = 1;
upnp = 0;
BattlEye = 0;
verifySignatures = 0;
kickDuplicate = 0;
persistent = 0;
class Missions { class Test { template = "$missionName"; difficulty = "Regular"; }; };
"@
            $server = Start-Process -FilePath $exe -WorkingDirectory $armaPath -PassThru -ArgumentList @("-server", "-port=$port", "`"-config=$config`"", "`"-profiles=$serverProfile`"", "-name=kolmip_server", "-world=empty", "`"$mods`"")
            Start-Sleep -Seconds 45
            if ($server.HasExited) { throw "Serwer testowy zamknal sie przy starcie." }
            $arguments = $common + @("-connect=127.0.0.1", "-port=$port")
        }
        $env:SteamAppId = "107410"
        $client = Start-Process -FilePath $exe -WorkingDirectory $armaPath -PassThru -ArgumentList $arguments

        $logs = @(@{ Name = "client"; Folder = $clientProfile; Path = ""; Offset = 0; Rest = "" })
        if ($server) { $logs += @{ Name = "server"; Folder = $serverProfile; Path = ""; Offset = 0; Rest = "" } }
        $previous = @{ client = @(); server = @() }
        $limit = (Get-Date).AddMinutes($TimeoutMinutes)
        $lastTest = Get-Date
        while (-not $finished) {
            foreach ($log in $logs) {
                foreach ($line in (Read-NewLines $log)) {
                    if ($line -match "KOLMIP_TEST\|(.*)$") {
                        if ($log.Name -eq "server") { continue }
                        $lastTest = Get-Date
                        $fields = $Matches[1] -split "\|"
                        switch ($fields[0]) {
                            "SECTION" { Write-Host "`n$($fields[1])"; [void]$entries.Add(@{ Kind = "SECTION"; Name = $fields[1]; Detail = "" }) }
                            "SHOT" {
                                $shot = $fields[2] -replace '[^\w\-]', '_'
                                if (Save-WindowShot $client (Join-Path $results "$shot.png")) {
                                    [void]$entries.Add(@{ Kind = "SHOT"; Name = $shot; Detail = "" })
                                } else {
                                    [void]$entries.Add(@{ Kind = "FAIL"; Name = "zrzut ekranu $shot"; Detail = "nie znaleziono okna gry" })
                                }
                            }
                            { $_ -in "PASS", "FAIL" } {
                                Write-Host "  $($fields[0]) $($fields[2])" -ForegroundColor $(if ($fields[0] -eq "PASS") { "Green" } else { "Red" })
                                [void]$entries.Add(@{ Kind = $fields[0]; Name = $fields[2]; Detail = ($fields | Select-Object -Skip 3) -join "|" })
                            }
                            "DONE" { $finished = $true }
                            default { [void]$entries.Add(@{ Kind = "INFO"; Name = ($fields -join " "); Detail = "" }) }
                        }
                    } elseif ($line -match "File .*kolmip" -and $line -match "line \d+") {
                        # The lines before contain the expression and the message.
                        $text = (@($previous[$log.Name]) + $line) -join "`n"
                        if (-not $scriptErrors.Contains($text)) { [void]$scriptErrors.Add($text) }
                    }
                    $previous[$log.Name] = @(@($previous[$log.Name]) + $line | Select-Object -Last 4)
                }
            }
            if ($finished) { break }
            if ($client.HasExited) { $problem = "Gra zamknela sie przed koncem testow."; break }
            if ((Get-Date) -gt $limit) { $problem = "Przekroczono czas $TimeoutMinutes min."; break }
            if (((Get-Date) - $lastTest).TotalMinutes -gt 10) { $problem = "Testy nie odpowiadaja od 10 minut."; break }
            Start-Sleep -Milliseconds 200
        }
    } catch {
        $problem = $_.Exception.Message
    } finally {
        # Only the processes started above are closed.
        if ($client -and $finished) { [void]$client.WaitForExit(20000) }
        foreach ($process in @($client, $server)) {
            if ($process -and -not $process.HasExited) { Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue; [void]$process.WaitForExit(15000) }
        }
        if ($missionCopy -and (Test-Path -LiteralPath $missionCopy)) { Remove-Item -LiteralPath $missionCopy -Recurse -Force }
        foreach ($name in "client", "server") {
            Get-ChildItem -LiteralPath (Join-Path $work $name) -Filter "*.rpt" -ErrorAction SilentlyContinue | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $results "$name.rpt") }
        }
        Write-Report $results $runMode $entries $scriptErrors $problem
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
    $failed = @($entries | Where-Object { $_.Kind -eq "FAIL" }).Count
    Write-Host "`nRaport: $(Join-Path $results 'report.html')"
    if ($problem) { Write-Host $problem -ForegroundColor Red }
    return ($finished -and $failed -eq 0 -and $scriptErrors.Count -eq 0)
}

if (Get-Process -Name "arma3", "arma3_x64", "arma3server", "arma3server_x64" -ErrorAction SilentlyContinue) { throw "Arma 3 juz dziala. Zamknij ja i uruchom testy ponownie." }
if (-not (Get-Process -Name "steam" -ErrorAction SilentlyContinue)) { throw "Steam nie dziala. Uruchom Steam i zaloguj sie." }

$libraries = @(Get-SteamLibraries)
$armaPath = Find-Folder $Arma3 "steamapps\common\Arma 3" "Arma 3" "-Arma3"
$cbaPath = Find-Folder $Cba "steamapps\workshop\content\107410\450814997" "CBA_A3" "-Cba"
$acePath = Find-Folder $Ace "steamapps\workshop\content\107410\463939057" "ACE3" "-Ace"
if (-not $Mod) { $Mod = Join-Path $root "@kolmip-test" }
$modPath = Find-Folder $Mod "" "mod testowy" "-Mod"
$exe = Join-Path $armaPath "arma3_x64.exe"
if (-not (Test-Path -LiteralPath $exe)) { throw "Nie ma pliku $exe" }

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class KolmipWindow {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr window, IntPtr after, int x, int y, int width, int height, uint flags);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr window, out RECT rect);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr window, ref POINT point);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
[void][KolmipWindow]::SetProcessDPIAware()

$modes = if ($Mode -eq "all") { @("sp", "mp") } else { @($Mode) }
$success = $true
foreach ($runMode in $modes) { if (-not (Invoke-Run $runMode)) { $success = $false } }
exit $(if ($success) { 0 } else { 1 })
