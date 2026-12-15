$src = "$env:USERPROFILE\Desktop\ПРИЛОЖЕНИЕ"
$target = "C:\Program Files\MAODOM13 MOD"
New-Item -Path $target -ItemType Directory -Force | Out-Null
Copy-Item "$src\*" $target -Recurse -Force
icacls "$target" /grant "*S-1-5-32-545:(OI)(CI)F" /T /Q | Out-Null
$lnk = "$env:USERPROFILE\Desktop\ＭＡＯＤＯＭ１３.lnk"
$ws = New-Object -ComObject WScript.Shell; $sc = $ws.CreateShortcut($lnk)
$sc.TargetPath = (Get-Command pwsh.exe).Source
$sc.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$target\updater.ps1`""
$sc.WorkingDirectory = $target; $sc.IconLocation = "$target\maodom13.ico,0"; $sc.Save()
ie4uinit.exe -show 2>$null


