# Gets the newest Light addons from GitHub and puts them in World of Warcraft's AddOns folder. For Windows.
#   -Install            also makes an "Update Light addons" icon on the desktop
#   -Anshe              also gets An'she UI, the new look; -NoAnshe takes it away again. Without either it asks once
#   -Voice              also gets the voice that reads Pathlight's tips aloud (English); from then on it is kept up to date
#   -Admin              the test version, before it is released to the others; -NoAdmin: back to the released one
#   -Auto               updates by itself from now on, every four hours, with a message when there was something; -NoAuto: no longer
#   -Folder "C:\...\Interface\AddOns"   uses this folder from now on
# The folders it replaces are kept in %LOCALAPPDATA%\LightAddons\before. Settings in the game are never touched.
param([switch]$Install, [switch]$Voice, [switch]$Anshe, [switch]$NoAnshe, [switch]$Admin, [switch]$NoAdmin, [switch]$Auto, [switch]$NoAuto, [switch]$Quiet, [string]$Folder = "", [switch]$Wait)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$voiceUrl = "https://github.com/Keruberne/light-addons/archive/refs/heads/voice.zip"
$voiceToc = "https://raw.githubusercontent.com/Keruberne/light-addons/voice/Pathlight_Voice/Pathlight_Voice.toc"
if ($env:LIGHT_VOICE) { $voiceUrl = $env:LIGHT_VOICE; $voiceToc = $env:LIGHT_VOICETOC }
$addons = "Pathlight", "Lootlight", "Professionlight", "Talentlight", "Encounterlight", "Combolight", "Friendlight", "Threatlight", "Baglight" # An'she UI is a choice: see below
$data = Join-Path $env:LOCALAPPDATA "LightAddons"
$conf = Join-Path $data "folder.txt"
# two versions: "main" is released, "test" is tried by the admin first
$adminFile = Join-Path $data "admin.txt"; $revFile = Join-Path $data "rev.txt"; $branch = "main"
New-Item -ItemType Directory -Force -Path $data | Out-Null
if ($Admin) { [IO.File]::WriteAllText($adminFile, "") } elseif ($NoAdmin -and (Test-Path -LiteralPath $adminFile)) { Remove-Item -LiteralPath $adminFile }
if (Test-Path -LiteralPath $adminFile) { $branch = "test"; Write-Host "Admin: this is the test version." }
$url = "https://github.com/Keruberne/light-addons/archive/refs/heads/$branch.zip"
if ($env:LIGHT_ZIP) { $url = $env:LIGHT_ZIP }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("light-" + [guid]::NewGuid().ToString("N"))

function Get-File($from, $to) { if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from $to } else { Invoke-WebRequest -UseBasicParsing -Uri $from -OutFile $to } }
function Get-Version($toc) {
	if (-not (Test-Path -LiteralPath $toc)) { return "" }
	foreach ($l in [IO.File]::ReadAllLines($toc)) { if ($l -match '^## Version:\s*(\S+)') { return $Matches[1] } }
	return ""
}
function Get-Parts($toc) { # the list of files and what is saved
	if (-not (Test-Path -LiteralPath $toc)) { return "" }
	$files = @(Get-ChildItem -LiteralPath (Split-Path $toc -Parent) -Recurse -File | Where-Object { $_.Directory.Name -ne 'source' } | ForEach-Object { $_.Name } | Sort-Object)
	return ((@([IO.File]::ReadAllLines($toc) | Where-Object { $_ -notmatch '^## Version' }) + $files) -join "`n")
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
function Show-Note($text) { # a message in the corner of the screen
	Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
	$n = New-Object System.Windows.Forms.NotifyIcon
	$n.Icon = [System.Drawing.SystemIcons]::Information; $n.Visible = $true
	$n.ShowBalloonTip(10000, "Light addons are updated", $text, "Info")
	Start-Sleep -Seconds 11; $n.Dispose()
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
			if ($Quiet) { throw "there is more than one folder." }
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

	# An'she UI changes how the game looks, so it is only there for who wants it. It is asked once.
	# The file says that it was asked: whoever said no, or took the folder away, hears no more of it.
	$no = Join-Path $data "no-anshe.txt"; $extra = Join-Path $Folder "AnsheUI"; $want = "ask"
	if ($NoAnshe) { $want = "no" }
	elseif ($Anshe -or (Test-Path -LiteralPath $extra)) { $want = "yes" }
	elseif ((Test-Path -LiteralPath $no) -or (Test-Path -LiteralPath (Join-Path (Join-Path $data "before") "AnsheUI"))) { $want = "later" }
	elseif (-not $Quiet -and -not [Console]::IsInputRedirected) {
		Write-Host ""
		Write-Host "An'she UI is an extra: a new look with threat colours on the plates of enemies, and signs when you are stunned or hidden."
		$a = Read-Host "Do you want it? (y/n)"
		if ($a -match '^\s*[yj]') { $want = "yes" } elseif ($a -match '^\s*n') { $want = "later"; [IO.File]::WriteAllText($no, "") }
	}
	if ($want -eq "yes") { $addons = @($addons) + "AnsheUI" }

	# everything is checked before anything is replaced
	[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
	# By itself it first asks for the number of the newest change, and downloads only when that is new.
	$rev = ""
	if ($env:LIGHT_REV) { $rev = $env:LIGHT_REV } else { try { $rev = [string](Invoke-RestMethod -UseBasicParsing -TimeoutSec 20 -Uri "https://api.github.com/repos/Keruberne/light-addons/commits/$branch").sha } catch { } }
	if ($Quiet) {
		$seen = ""
		if (Test-Path -LiteralPath $revFile) { $seen = ([IO.File]::ReadAllText($revFile)).Trim() }
		if (-not $rev -or $rev -eq $seen) { Write-Host "Nothing new."; return }
	}
	Write-Host "Getting the newest version..."
	New-Item -ItemType Directory -Path $tmp | Out-Null
	$zip = Join-Path $tmp "new.zip"
	[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
	try { Get-File $url $zip }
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

	if ($want -eq "yes" -or $want -eq "no") { [IO.File]::WriteAllText($no, "") }
	if ($want -eq "no") {
		if ((Test-Path -LiteralPath $extra) -and -not (Get-Item -LiteralPath $extra).LinkType) {
			$before = Join-Path $data "before"; $keep = Join-Path $before "AnsheUI"
			New-Item -ItemType Directory -Force -Path $before | Out-Null
			if (Test-Path -LiteralPath $keep) { Remove-Item -LiteralPath $keep -Recurse -Force }
			Copy-Item -LiteralPath $extra -Destination $keep -Recurse
			Remove-Item -LiteralPath $extra -Recurse -Force
			Write-Host "  AnsheUI: taken away"
			$changed++; $restart = $true
		}
	}

	# the voice: a big download, so only where it is wanted and only when there is a newer one
	$v = Join-Path $Folder "Pathlight_Voice"
	if ($Voice -or (Test-Path -LiteralPath $v)) {
		try {
			$toc = Join-Path $tmp "voice.toc"
			Get-File $voiceToc $toc
			$to = Get-Version $toc; $from = Get-Version (Join-Path $v "Pathlight_Voice.toc")
			if ((Test-Path -LiteralPath $v) -and (Get-Item -LiteralPath $v).LinkType) { Write-Host "  Voice: left alone, it is a link to another folder" }
			elseif ($from -eq $to) { Write-Host "  Voice ${to}: already the newest" }
			else {
				Write-Host "  Getting the voice, this can take a minute..."
				$vz = Join-Path $tmp "voice.zip"
				Get-File $voiceUrl $vz
				Expand-Archive -LiteralPath $vz -DestinationPath (Join-Path $tmp "voice")
				$vs = Join-Path (@(Get-ChildItem -LiteralPath (Join-Path $tmp "voice") -Directory)[0].FullName) "Pathlight_Voice"
				if (-not (Test-Path -LiteralPath (Join-Path $vs "Index.lua"))) { throw "damaged" }
				$half = Join-Path $Folder ".Pathlight_Voice.new"
				if (Test-Path -LiteralPath $half) { Remove-Item -LiteralPath $half -Recurse -Force }
				Copy-Item -LiteralPath $vs -Destination $half -Recurse
				if (Test-Path -LiteralPath $v) { Remove-Item -LiteralPath $v -Recurse -Force }
				Move-Item -LiteralPath $half -Destination $v
				if (-not $from) { $from = "not there" }
				Write-Host "  Voice: $from -> $to"
				$changed++; $restart = $true
			}
		} catch { Write-Host "  Voice: the download failed, so it stays as it is" }
	}

	$self = Join-Path $data "update.ps1"
	# A new updater may know of an addon that this one does not: then the next run by itself must not think that nothing is new
	$newer = Join-Path $src "update.ps1"
	if ((Test-Path -LiteralPath $newer) -and (-not (Test-Path -LiteralPath $self) -or ([IO.File]::ReadAllText($newer) -ne [IO.File]::ReadAllText($self)))) { $rev = ""; if (Test-Path -LiteralPath $revFile) { Remove-Item -LiteralPath $revFile -Force } }
	if (Test-Path -LiteralPath (Join-Path $src "update.ps1")) { Copy-Item -LiteralPath (Join-Path $src "update.ps1") -Destination $self -Force }
	$icon = "shell32.dll,238"
	try {
		$ico = Join-Path $data "updater.ico"
		if (Test-Path -LiteralPath (Join-Path $src "art/updater.ico")) { Copy-Item -LiteralPath (Join-Path $src "art/updater.ico") -Destination $ico -Force; $icon = "$ico,0" }
		$lnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "Update Light addons.lnk"
		if (-not $Install -and (Test-Path -LiteralPath $lnk)) { # made before it had its own picture
			$old = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
			if ($old.IconLocation -like "*shell32.dll,238") { $old.IconLocation = $icon; $old.Save() }
		}
	} catch { }
	if ($Install) { try {
		$shell = New-Object -ComObject WScript.Shell
		$link = $shell.CreateShortcut($lnk)
		$link.TargetPath = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
		$link.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$self`" -Wait"
		$link.IconLocation = $icon
		$link.Save()
		Write-Host "The icon `"Update Light addons`" is on the desktop."
	} catch { Write-Host "The addons are in place, but the icon could not be made." } }
	if ($rev) { [IO.File]::WriteAllText($revFile, $rev) }
	# by itself: a planned task of this user, nothing for the whole computer
	$task = "Light addons"
	if ($Auto) { try {
		$act = New-ScheduledTaskAction -Execute (Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe") -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$self`" -Quiet"
		$me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
		$when = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Hours 4) -RepetitionDuration (New-TimeSpan -Days 3650)
		$set = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
		Register-ScheduledTask -TaskName $task -Action $act -Trigger $when -Settings $set -User $me -Force | Out-Null
		Write-Host "It updates by itself from now on."
	} catch { Write-Host "Updating by itself could not be turned on. The icon still works." } }
	elseif ($NoAuto) { try { Unregister-ScheduledTask -TaskName $task -Confirm:$false } catch { }; Write-Host "It no longer updates by itself." }
	if ($Quiet -and $changed -gt 0) {
		$t = "Is the game running? Click the sun button by the minimap, then Reload."
		if ($restart) { $t = "Is the game running? Close it and start it again." }
		try { Show-Note $t } catch { }
	}
	Write-Host ""
	if ($changed -eq 0) { Write-Host "You already have the newest of everything." }
	elseif ($restart) { Write-Host "Done. If the game is running, close it and start it again: there are new files." }
	else { Write-Host "Done. If the game is running: click the sun button by the minimap, then Reload. Or type /reload in the chat." }
}
try { Update-All }
catch { Write-Host ""; Write-Host ("Not updated: " + $_.Exception.Message) -ForegroundColor Yellow }
finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue } }
if ($Wait) { Read-Host "Press Enter to close" | Out-Null }
