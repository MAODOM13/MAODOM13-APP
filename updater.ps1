$appDir = "C:\Program Files\MAODOM13 MOD"
if(!(Test-Path $appDir)){ $appDir = "$env:USERPROFILE\Desktop\GITHUB_UPLOAD" }

$h1 = "raw.githubusercontent" + ".com"
$h2 = "github" + ".com"
$verUrl = "https://$h1/MAODOM13/MAODOM13-APP/main/version.json"
$zipUrl = "https://$h2/MAODOM13/MAODOM13-APP/archive/refs/heads/main.zip"

try {
  $locVer = if(Test-Path "$appDir\version.json"){ (Get-Content "$appDir\version.json" -Raw | ConvertFrom-Json).version }else{ "1.0.0" }
  $remObj = Invoke-RestMethod -Uri $verUrl -TimeoutSec 3 -ErrorAction Stop
  if($remObj.version -and $remObj.version -ne $locVer){
    Add-Type -AssemblyName System.Windows.Forms
    $ans = [Windows.Forms.MessageBox]::Show("Доступна новая версия MAODOM13 MOD ($($remObj.version))!`nЧто нового: $($remObj.notes)`n`nУстановить обновление сейчас?", "Автообновление MAODOM13", "YesNo", "Information")
    if($ans -eq "Yes"){
      $tmpZip = "$env:TEMP\maodom_upd.zip"; $tmpExt = "$env:TEMP\maodom_upd"
      Invoke-WebRequest -Uri $zipUrl -OutFile $tmpZip -UseBasicParsing
      if(Test-Path $tmpExt){ Remove-Item $tmpExt -Recurse -Force }
      Expand-Archive -Path $tmpZip -DestinationPath $tmpExt -Force
      $inner = Get-ChildItem $tmpExt -Directory | Select-Object -First 1
      Get-ChildItem $inner.FullName -Exclude "users_db.json","session.json","BACKUPS" | Copy-Item -Destination $appDir -Recurse -Force
      Remove-Item $tmpZip, $tmpExt -Recurse -Force -ErrorAction SilentlyContinue
      [Windows.Forms.MessageBox]::Show("Обновление до версии $($remObj.version) успешно установлено!", "Готово", "OK", "Information") | Out-Null
    }
  }
} catch {}

powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$appDir\login_win98.ps1"
