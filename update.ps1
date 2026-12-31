# Gets the newest Light addons from GitHub and puts them in World of Warcraft's AddOns folder. For Windows.
#   -Install            also makes an "Update Light addons" icon on the desktop
#   -Folder "C:\...\Interface\AddOns"   uses this folder from now on
# The folders it replaces are kept in %LOCALAPPDATA%\LightAddons\before. Settings in the game are never touched.
param([switch]$Install, [string]$Folder = "", [switch]$Wait)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$url = "https://github.com/Keruberne/light-addons/archive/refs/heads/main.zip"
if ($env:LIGHT_ZIP) { $url = $env:LIGHT_ZIP }
$addons = "Pathlight", "Lootlight", "Professionlight", "Talentlight", "Encounterlight"
$data = Join-Path $env:LOCALAPPDATA "LightAddons"
$conf = Join-Path $data "folder.txt"
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("light-" + [guid]::NewGuid().ToString("N"))

function Get-Version($toc) {
	if (-not (Test-Path -LiteralPath $toc)) { return "" }
	foreach ($l in [IO.File]::ReadAllLines($toc)) { if ($l -match '^## Version:\s*(\S+)') { return $Matches[1] } }
	return ""
}
function Get-Parts($toc) { # the list of files and what is saved
	if (-not (Test-Path -LiteralPath $toc)) { return "" }
	return (@([IO.File]::ReadAllLines($toc) | Where-Object { $_ -notmatch '^## Version' }) -join "`n")
}
function Get-Print($dir) { # every file and its content, to see whether two folders are the same
	$root = (Get-Item -LiteralPath $dir).FullName
	return (@(Get-ChildItem -LiteralPath $dir -Recurse -File | ForEach-Object {
		$_.FullName.Substring($root.Length) + " " + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash } | Sort-Object) -join "`n")
}
function Find-AddOns {
	$roots = @()
	foreach ($k in "HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft", "HKLM:\SOFTWARE\Blizzard Entertainment\World of Warcraft") {
		try { $p = (Get-ItemProperty -Path $k).InstallPath; if ($p) { $roots += $p; $roots += (Split-Path $p.TrimEnd('\') -Parent) } } catch { }
	}
	foreach ($d in [IO.DriveInfo]::GetDrives()) {
		if ($d.DriveType -ne "Fixed" -or -not $d.IsReady) { continue }
		foreach ($s in "Program Files (x86)", "Program Files", "Games", "Spel", "Blizzard", "") { $roots += [IO.Path]::Combine($d.RootDirectory.FullName, $s, "World of Warcraft") }
	}
	if ($env:LIGHT_ROOT) { $roots = @($env:LIGHT_ROOT) }
	$found = @()
	foreach ($r in $roots) {
		if (-not $r -or -not (Test-Path -LiteralPath $r)) { continue }
		foreach ($v in @(Get-ChildItem -LiteralPath $r -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "_*_" })) {
			$i = Join-Path $v.FullName "Interface"
			if (Test-Path -LiteralPath $i) { $found += (Join-Path $i "AddOns") }
		}
	}
	return @($found | Sort-Object -Unique)
}
function Update-All {
	New-Item -ItemType Directory -Force -Path $data | Out-Null
	if (-not $Folder -and (Test-Path -LiteralPath $conf)) { $Folder = ([IO.File]::ReadAllText($conf)).Trim() }
	if (-not $Folder) {
		Write-Host "Looking for the AddOns folder of World of Warcraft..."
		$all = @(Find-AddOns)
		$have = @($all | Where-Object { $a = $_; @($addons | Where-Object { Test-Path -LiteralPath (Join-Path $a $_) }).Count -gt 0 })
		if ($have.Count -gt 0) { $all = $have } # where one of them is already
		if ($all.Count -eq 1) { $Folder = $all[0] }
		elseif ($all.Count -gt 1) {
			Write-Host "There is more than one:"
			for ($i = 0; $i -lt $all.Count; $i++) { Write-Host ("  {0}) {1}" -f ($i + 1), $all[$i]) }
			$n = 0
			if (-not [int]::TryParse((Read-Host "Which number?"), [ref]$n) -or $n -lt 1 -or $n -gt $all.Count) { throw "no folder was chosen." }
			$Folder = $all[$n - 1]
		}
	}
	if (-not $Folder) { throw "I can't find the AddOns folder." }
	$Folder = $Folder.TrimEnd('\', '/')
	if ((Split-Path $Folder -Leaf) -ne "AddOns") { throw "this isn't an AddOns folder: $Folder" }
	if (-not (Test-Path -LiteralPath (Split-Path $Folder -Parent))) { throw "this folder isn't there: $Folder" }
	New-Item -ItemType Directory -Force -Path $Folder | Out-Null
	[IO.File]::WriteAllText($conf, $Folder)

	# everything is checked before anything is replaced
	Write-Host "Getting the newest version..."
	New-Item -ItemType Directory -Path $tmp | Out-Null
	$zip = Join-Path $tmp "new.zip"
	[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
	try { if (Test-Path -LiteralPath $url) { Copy-Item -LiteralPath $url $zip } else { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip } }
	catch { throw "GitHub can't be reached. Is the internet on?" }
	try { Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $tmp "new") } catch { throw "the download was damaged. Try again." }
	$src = @(Get-ChildItem -LiteralPath (Join-Path $tmp "new") -Directory)[0].FullName
	foreach ($n in $addons) { if (-not (Get-Version ([IO.Path]::Combine($src, $n, "$n.toc")))) { throw "$n is missing in the download." } }

	$changed = 0; $restart = $false
	foreach ($n in $addons) {
		$new = Join-Path $src $n; $old = Join-Path $Folder $n
		$there = Test-Path -LiteralPath $old
		$to = Get-Version (Join-Path $new "$n.toc")
		if ($there -and (Get-Item -LiteralPath $old).LinkType) { Write-Host "  ${n}: left alone, it is a link to another folder"; continue }
		if ($there -and (Get-Print $new) -eq (Get-Print $old)) { Write-Host "  $n ${to}: already the newest"; continue }
		$from = Get-Version (Join-Path $old "$n.toc")
		if (-not $there -or (Get-Parts (Join-Path $old "$n.toc")) -ne (Get-Parts (Join-Path $new "$n.toc"))) { $restart = $true }
		$half = Join-Path $Folder ".$n.new"
		if (Test-Path -LiteralPath $half) { Remove-Item -LiteralPath $half -Recurse -Force }
		Copy-Item -LiteralPath $new -Destination $half -Recurse
		if ($there) {
			$before = Join-Path $data "before"
			New-Item -ItemType Directory -Force -Path $before | Out-Null
			$keep = Join-Path $before $n
			if (Test-Path -LiteralPath $keep) { Remove-Item -LiteralPath $keep -Recurse -Force }
			Copy-Item -LiteralPath $old -Destination $keep -Recurse
			Remove-Item -LiteralPath $old -Recurse -Force
		}
		Move-Item -LiteralPath $half -Destination $old
		if (-not $from) { $from = "not there" }
		Write-Host "  ${n}: $from -> $to"
		$changed++
	}

	$self = Join-Path $data "update.ps1"
	if (Test-Path -LiteralPath (Join-Path $src "update.ps1")) { Copy-Item -LiteralPath (Join-Path $src "update.ps1") -Destination $self -Force }
	if ($Install) { try {
		$shell = New-Object -ComObject WScript.Shell
		$link = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "Update Light addons.lnk"))
		$link.TargetPath = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
		$link.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$self`" -Wait"
		$link.IconLocation = "shell32.dll,238"
		$link.Save()
		Write-Host "The icon `"Update Light addons`" is on the desktop."
	} catch { Write-Host "The addons are in place, but the icon could not be made." } }
	Write-Host ""
	if ($changed -eq 0) { Write-Host "You already have the newest of everything." }
	elseif ($restart) { Write-Host "Done. If the game is running, close it and start it again: there are new files." }
	else { Write-Host "Done. If the game is running, type /reload in the chat." }
}
try { Update-All }
catch { Write-Host ""; Write-Host ("Not updated: " + $_.Exception.Message) -ForegroundColor Yellow }
finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue } }
if ($Wait) { Read-Host "Press Enter to close" | Out-Null }
