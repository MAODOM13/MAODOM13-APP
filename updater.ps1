$appDir = "C:\Program Files\MAODOM13 MOD"
if(!(Test-Path $appDir)){ $appDir = "$env:USERPROFILE\Desktop\РџР РР›РћР–Р•РќРР•" }

# РЈРљРђР–Р РЎР’РћР™ GITHUB Р Р•РџРћР—РРўРћР РР™ РќРР–Р•:
$repoUser = "ТВОЙ_НИК_НА_GITHUB"
$repoName = "MAODOM13-APP"
$verUrl   = "https://githubusercontent.com"
$zipUrl   = "https://github.com"

try {
  $locVer = if(Test-Path "$appDir\version.json"){ (Get-Content "$appDir\version.json" -Raw | ConvertFrom-Json).version }else{ "1.0.0" }
  $remObj = Invoke-RestMethod -Uri $verUrl -TimeoutSec 3 -ErrorAction Stop
  if($remObj.version -and $remObj.version -ne $locVer){
    Add-Type -AssemblyName System.Windows.Forms
    $ans = [Windows.Forms.MessageBox]::Show("Р”РѕСЃС‚СѓРїРЅР° РЅРѕРІР°СЏ РІРµСЂСЃРёСЏ MAODOM13 MOD ($($remObj.version))!`nР§С‚Рѕ РЅРѕРІРѕРіРѕ: $($remObj.notes)`n`nРЈСЃС‚Р°РЅРѕРІРёС‚СЊ РѕР±РЅРѕРІР»РµРЅРёРµ СЃРµР№С‡Р°СЃ?", "РђРІС‚РѕРѕР±РЅРѕРІР»РµРЅРёРµ MAODOM13", "YesNo", "Information")
    if($ans -eq "Yes"){
      $tmpZip = "$env:TEMP\maodom_upd.zip"; $tmpExt = "$env:TEMP\maodom_upd"
      Invoke-WebRequest -Uri $zipUrl -OutFile $tmpZip -UseBasicParsing
      if(Test-Path $tmpExt){ Remove-Item $tmpExt -Recurse -Force }
      Expand-Archive -Path $tmpZip -DestinationPath $tmpExt -Force
      $inner = Get-ChildItem $tmpExt -Directory | Select-Object -First 1
      Get-ChildItem $inner.FullName -Exclude "users_db.json","session.json","BACKUPS" | Copy-Item -Destination $appDir -Recurse -Force
      Remove-Item $tmpZip, $tmpExt -Recurse -Force -ErrorAction SilentlyContinue
      [Windows.Forms.MessageBox]::Show("РћР±РЅРѕРІР»РµРЅРёРµ РґРѕ РІРµСЂСЃРёРё $($remObj.version) СѓСЃРїРµС€РЅРѕ СѓСЃС‚Р°РЅРѕРІР»РµРЅРѕ!", "Р“РѕС‚РѕРІРѕ", "OK", "Information") | Out-Null
    }
  }
} catch {}

pwsh -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$appDir\login_win98.ps1"

