Add-Type -AssemblyName System.Windows.Forms, System.Drawing, PresentationFramework, PresentationCore, WindowsBase
function C($h){ [Windows.Media.ColorConverter]::ConvertFromString($h) }
function B($h){ New-Object Windows.Media.SolidColorBrush((C $h)) }
function Get-Hash($s){ [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($s))).Replace("-","") }

$dir = $PSScriptRoot
$dbFile = "$dir\users_db.json"; $sesFile = "$dir\session.json"
$users = @{}
if(Test-Path $dbFile){ $raw = Get-Content $dbFile -Raw | ConvertFrom-Json; if($raw){ $raw.PSObject.Properties | ForEach-Object { $users[$_.Name] = $_.Value } } }
$ses = if(Test-Path $sesFile){ Get-Content $sesFile -Raw | ConvertFrom-Json }else{ $null }

$f = New-Object Windows.Forms.Form -Property @{Text="Аккаунт  MAODOM13 MOD";Size="500,320";StartPosition="CenterScreen";BackColor="#C0C0C0";FormBorderStyle="FixedDialog";MaximizeBox=$false;MinimizeBox=$false}
$hdr = New-Object Windows.Forms.Panel -Property @{Location="6,6";Size="472,26";BackColor="#000080"}
$hdr.Controls.Add((New-Object Windows.Forms.Label -Property @{Text="  АВТОРИЗАЦИЯ И РЕГИСТРАЦИЯ // MAODOM13 MOD";ForeColor="White";Font="Tahoma,9.5,style=Bold";Location="4,5";Size="460,18"}))
$f.Controls.Add($hdr)

$crt = New-Object Windows.Forms.PictureBox -Property @{Location="16,44";Size="130,175";BackColor="#001A1A";BorderStyle="Fixed3D"}
$script:alarmMode = $false; $script:cnt = 5
$crt.Add_Paint({
  $g = $_.Graphics; $g.SmoothingMode = "AntiAlias"
  if(!$script:alarmMode){
    $g.FillRectangle([Drawing.Brushes]::DarkGreen,20,18,88,66); $g.DrawRectangle([Drawing.Pens]::Lime,20,18,88,66)
    $g.DrawString("K",[Drawing.Font]::new("Impact",32,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::Red,44,22)
    $g.DrawString("КАСПЕРСКИЙ",[Drawing.Font]::new("Consolas",9.5,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::Lime,20,96)
    $g.DrawString("БАТЯ 98",[Drawing.Font]::new("Consolas",11,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::Yellow,32,114)
    $g.DrawString("[GUARD PRO]",[Drawing.Font]::new("Consolas",8.5,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::Cyan,26,142)
  } else {
    $g.Clear([Drawing.Color]::DarkRed)
    $g.DrawString("ТРЕВОГА!",[Drawing.Font]::new("Consolas",13,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::Yellow,22,20)
    $g.DrawString("$($script:cnt)",[Drawing.Font]::new("Consolas",46,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::White,42,54)
  }
})

$script:authTab = if($users.Count -eq 0 -and $null -eq $ses){"reg"}else{"login"}
$tabLogin = New-Object Windows.Forms.Button -Property @{Text="Вход";Font="Tahoma,9,style=Bold";Location="160,42";Size="100,26"}
$tabReg   = New-Object Windows.Forms.Button -Property @{Text="Регистрация";Font="Tahoma,9,style=Bold";Location="264,42";Size="108,26"}
$tabAdmin = New-Object Windows.Forms.Button -Property @{Text="Админ";Font="Tahoma,9,style=Bold";ForeColor="DarkRed";Location="376,42";Size="92,26"}

$lNick = New-Object Windows.Forms.Label -Property @{Text="Никнейм:";Font="Tahoma,9";Location="160,80";Size="95,20"}
$tNick = New-Object Windows.Forms.TextBox -Property @{Font="Tahoma,9.5";Location="258,77";Size="210,22"}
$lMail = New-Object Windows.Forms.Label -Property @{Text="Почта (Email):";Font="Tahoma,9";Location="160,110";Size="95,20"}
$tMail = New-Object Windows.Forms.TextBox -Property @{Font="Tahoma,9.5";Location="258,107";Size="210,22"}
$lPass = New-Object Windows.Forms.Label -Property @{Text="Пароль:";Font="Tahoma,9";Location="160,140";Size="95,20"}
$tPass = New-Object Windows.Forms.TextBox -Property @{PasswordChar="*";Font="Tahoma,9.5";Location="258,137";Size="210,22"}
$chkRem = New-Object Windows.Forms.CheckBox -Property @{Text="Запомнить пароль и аккаунт";Font="Tahoma,8.5";Location="258,162";Size="215,20";Checked=$true}
$err = New-Object Windows.Forms.Label -Property @{ForeColor="Red";Font="Tahoma,8.5,style=Bold";Location="160,184";Size="310,20"}

$bOk = New-Object Windows.Forms.Button -Property @{Font="Tahoma,9.5,style=Bold";Location="258,208";Size="112,28"}
$bEx = New-Object Windows.Forms.Button -Property @{Text="Выход";Font="Tahoma,9";Location="376,208";Size="92,28"}
$pwr = New-Object Windows.Forms.Button -Property @{Text="POWER ON";Font="Consolas,9,style=Bold";BackColor="#222222";ForeColor="Lime";Location="185,236";Size="110,26"}
$pwr.Add_Click({ $bOk.PerformClick() }); $f.AcceptButton = $bOk

function Set-Tab($t){
  $script:authTab = $t; $err.Text = ""; $err.ForeColor = [Drawing.Color]::Red
  $lNick.Visible = ($t -eq "reg"); $tNick.Visible = ($t -eq "reg"); if($chkEula){ $chkEula.Visible = ($t -eq "reg"); $lnkEula.Visible = ($t -eq "reg") }
  $lMail.Visible = ($t -ne "admin"); $tMail.Visible = ($t -ne "admin")
  $tabLogin.BackColor = if($t -eq "login"){"#FFFFE1"}else{"#C0C0C0"}
  $tabReg.BackColor   = if($t -eq "reg"){"#FFFFE1"}else{"#C0C0C0"}
  $tabAdmin.BackColor = if($t -eq "admin"){"#FFE4E1"}else{"#C0C0C0"}
  if($t -eq "reg"){ $bOk.Text = "СОЗДАТЬ"; $tPass.Text = "" }
  elseif($t -eq "admin"){ $bOk.Text = "АДМИН ВХОД"; $chkRem.Visible = $false; if($null -ne $ses -and $ses.IsAdmin){ $tPass.Text = "4343"; $err.ForeColor = [Drawing.Color]::DarkGreen; $err.Text = "Запомнен: [ADMIN] MAODOM13" } else { $tPass.Text = ""; $err.ForeColor = [Drawing.Color]::Navy; $err.Text = "Введите мастер-пароль администратора" } }
  else {
    $bOk.Text = "ВОЙТИ"; $chkRem.Visible = $true;
    if($null -ne $ses -and !$ses.IsAdmin){ $tMail.Text = $ses.Email; $tPass.Text = "********"; $err.ForeColor = [Drawing.Color]::DarkGreen; $err.Text = "Запомнен: $($ses.Nick)" }
  }
}
$tabLogin.Add_Click({ Set-Tab "login" }); $tabReg.Add_Click({ Set-Tab "reg" }); $tabAdmin.Add_Click({ Set-Tab "admin" })
if($null -ne $ses -and $ses.IsAdmin){ $script:authTab = "admin" }; Set-Tab $script:authTab
$chkEula = New-Object Windows.Forms.CheckBox -Property @{Text="Принимаю Условия использования";Location="152,216";Size="200,20";Visible=$false;Font="Tahoma,8"}
$lnkEula = New-Object Windows.Forms.LinkLabel -Property @{Text="[Соглашение]";Location="352,218";Size="80,18";Visible=$false;Font="Tahoma,8"}
$lnkEula.Add_LinkClicked({
  $ef = New-Object Windows.Forms.Form -Property @{Text="Пользовательское соглашение — MAODOM13 OS";Size="480,340";StartPosition="CenterScreen";BackColor="#C0C0C0";FormBorderStyle="FixedDialog";MaximizeBox=$false;MinimizeBox=$false}
  $etb = New-Object Windows.Forms.TextBox -Property @{Multiline=$true;ReadOnly=$true;ScrollBars="Vertical";Location="12,12";Size="440,240";BackColor="White";Font="Tahoma,8.5"}
  $etb.Text = "ПОЛЬЗОВАТЕЛЬСКОЕ СОГЛАШЕНИЕ (EULA) — MAODOM13 OS`r`n`r`n1. ОБЩИЕ ПОЛОЖЕНИЯ`r`nПрограммное обеспечение MAODOM13 OS предоставляется по принципу «КАК ЕСТЬ» (AS IS). Нажимая кнопку регистрации, вы подтверждаете, что ознакомились с настоящими условиями и принимаете их в полном объёме.`r`n`r`n2. ОТВЕТСТВЕННОСТЬ ПОЛЬЗОВАТЕЛЯ`r`nВсе изменения параметров реестра Windows, таймеров планировщика, электропитания, конфигурационных файлов (settings.xml, commandline.txt) и модификаций выполняются исключительно по инициативе и выбору самого пользователя.`r`nПользователь самостоятельно несёт полную ответственность за работоспособность и стабильность своей операционной системы, комплектующих ПК, сохранность данных, а также за соблюдение правил сторонних игровых серверов и платформ.`r`n`r`n3. РЕЗЕРВНОЕ КОПИРОВАНИЕ`r`nРазработчик не несёт ответственности за возможные сбои, вызванные индивидуальными особенностями программно-аппаратной конфигурации пользователя или сторонними модификациями. Перед применением настроек рекомендуется создавать точки восстановления системы."
  $ebOk = New-Object Windows.Forms.Button -Property @{Text="Принять и закрыть";Location="165,264";Size="140,28"}
  $ebOk.Add_Click({ $chkEula.Checked = $true; $ef.Close() })
  $ef.Controls.AddRange(@($etb,$ebOk)); $ef.ShowDialog() | Out-Null
})
$f.Controls.AddRange(@($crt,$tabLogin,$tabReg,$tabAdmin,$lNick,$tNick,$lMail,$tMail,$lPass,$tPass,$chkRem,$chkEula,$lnkEula,$err,$bOk,$bEx,$pwr))

$script:ok = $false; $script:activeNick = "Игрок"; $script:isAdmin = $false; $script:firstTime = $false; $script:fxWin = $null
$bOk.Add_Click({
  $mail = $tMail.Text.Trim().ToLower(); $pass = $tPass.Text.Trim(); $nick = $tNick.Text.Trim()
  if($script:authTab -eq "admin"){
    if($pass -eq "4343"){
      $script:activeNick = "[ADMIN] MAODOM13"; $script:isAdmin = $true; $script:firstTime = $false
      @{ Email = "admin@maodom13.ru"; Nick = $script:activeNick; IsAdmin = $true } | ConvertTo-Json | Set-Content $sesFile -Encoding UTF8
      $script:ok = $true; $f.Close(); return
    } else { $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Неверный админ-пароль!"; return }
  }
  if($script:authTab -eq "login" -and $null -ne $ses -and !$ses.IsAdmin -and $mail -eq $ses.Email -and $pass -eq "********"){
    $script:activeNick = $ses.Nick; $script:firstTime = $false
  } else {
    if($mail -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$'){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Укажите корректный Email"; return }
    if($pass.Length -lt 4){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Пароль от 4 символов"; return }
    if($script:authTab -eq "reg"){ if(!$chkEula.Checked){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Примите Условия использования (Соглашение)"; return }
      if($nick.Length -lt 2){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Введите никнейм"; return }
      if($users.ContainsKey($mail)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Почта занята! Нажмите 'Вход'"; return }
      $users[$mail] = @{ Nick = $nick; PassHash = (Get-Hash $pass); Created = (Get-Date -Format "yyyy-MM-dd HH:mm") }
      $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding UTF8
      $script:activeNick = $nick; $script:firstTime = $true
    } else {
      if(!$users.ContainsKey($mail)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Аккаунт не найден"; return }
      if($users[$mail].PassHash -ne (Get-Hash $pass)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Неверный пароль!"; return }
      $script:activeNick = $users[$mail].Nick; $script:firstTime = $false
    }
    if($chkRem.Checked){ @{ Email = $mail; Nick = $script:activeNick; IsAdmin = $false } | ConvertTo-Json | Set-Content $sesFile -Encoding UTF8 } else { Remove-Item $sesFile -Force -EA SilentlyContinue }
  }
  if($script:firstTime){
    $bOk.Enabled = $false; $script:alarmMode = $true
    $rad = [IO.Directory]::GetFiles($dir) | Where-Object { $_ -match '\.(mp3|wav)$' } | Select-Object -First 1
    $script:mp1 = $null
    if($rad){ $script:mp1 = New-Object System.Windows.Media.MediaPlayer; $script:mp1.Open([Uri]::new($rad)); $script:mp1.Volume = 0.75; Start-Sleep -Milliseconds 120; $script:mp1.Play() }
    $sw = [Windows.SystemParameters]::PrimaryScreenWidth; $sh = [Windows.SystemParameters]::PrimaryScreenHeight
    $fx = New-Object Windows.Window -Property @{WindowStyle="None";AllowsTransparency=$true;Background=[Windows.Media.Brushes]::Transparent;Left=0;Top=0;Width=$sw;Height=$sh;Topmost=$true;IsHitTestVisible=$false}
    $cnv = New-Object Windows.Controls.Canvas; $cnv.Effect = New-Object Windows.Media.Effects.BlurEffect -Property @{Radius=65}; $fx.Content = $cnv; $fx.Show()
    $ox = $f.Left; $oy = $f.Top; $rnd = New-Object Random
    for($k=40; $k -ge 0; $k--){
      $script:cnt = [Math]::Ceiling($k / 8)
      if(!$rad -and ($k % 4 -eq 0)){ [Console]::Beep((700 + ($k%2)*320), 85) }
      if($k % 2 -eq 0){
        $el = New-Object Windows.Shapes.Ellipse -Property @{Width=$rnd.Next(340,600);Height=$rnd.Next(280,500);Fill=(B "#E238404B")}
        [Windows.Controls.Canvas]::SetLeft($el,$rnd.Next([int]($sw*0.10),[int]($sw*0.65))); [Windows.Controls.Canvas]::SetTop($el,$rnd.Next([int]($sh*0.10),[int]($sh*0.65)))
        $cnv.Children.Add($el)|Out-Null
      }
      if($k -eq 25 -and (Test-Path "$dir\sfx_boom.wav")){ (New-Object System.Media.SoundPlayer "$dir\sfx_boom.wav").Play() }; if($k -eq 0){ [Mci]::mciSendString("stop siren",$null,0,[IntPtr]::Zero)|Out-Null; [Mci]::mciSendString("close siren",$null,0,[IntPtr]::Zero)|Out-Null; if(Test-Path "$dir\sfx_smoke.wav"){ (New-Object System.Media.SoundPlayer "$dir\sfx_smoke.wav").Play() } }
      $f.Left = $ox + $rnd.Next(-14,15); $f.Top = $oy + $rnd.Next(-12,13)
      $crt.Invalidate(); [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 25
    }
    $script:fxWin = $fx
  }
  $script:ok = $true; $f.Close()
})
$bEx.Add_Click({ $f.Close() })
if($null -ne $ses -and ($ses.IsAdmin -or ($ses.Email -and $users.ContainsKey($ses.Email)))){
  $script:ok = $true
  $script:activeNick = if($ses.Nick){ $ses.Nick } elseif($ses.IsAdmin){ "[ADMIN] MAODOM13" } else { "Игрок" }
  $script:isAdmin = [bool]$ses.IsAdmin
  $script:firstTime = $false
} else {
  $f.ShowDialog() | Out-Null
}

if($script:ok){
  $fonPath = Join-Path $dir "ФОН\fon_win98.ps1"
  $fonCode = [IO.File]::ReadAllText($fonPath, [Text.Encoding]::UTF8)
  $fonCode = $fonCode.Replace('$w.ShowDialog() | Out-Null', '')
  $fonCode = $fonCode.Replace('   MAODOM13 OS   |   Система   |   Античит', "MAODOM13 OS   |   $($script:activeNick)   |   Античит")
  Invoke-Expression $fonCode

  $homeBtn.ToolTip = "ЛКМ: На главную / Сменить тему • ПКМ: Сменить аккаунт"
  $homeBtn.Add_MouseRightButtonUp({
    Add-Type -AssemblyName System.Windows.Forms
    $ans = [System.Windows.Forms.MessageBox]::Show("Выйти из текущего профиля и открыть окно входа?","Смена аккаунта — MAODOM13","YesNo","Question")
    if($ans -eq "Yes"){
      Remove-Item $sesFile -Force -EA SilentlyContinue
      $w.Close()
      Start-Process powershell.exe -ArgumentList "-Sta -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$dir\login_win98.ps1`""
    }
  })
  $homeBtn.ToolTip = "ЛКМ: На главную / Сменить тему • ПКМ: Сменить аккаунт"
  $homeBtn.Add_MouseRightButtonUp({
    Add-Type -AssemblyName System.Windows.Forms
    $ans = [System.Windows.Forms.MessageBox]::Show("Выйти из текущего профиля и открыть окно входа?","Смена аккаунта — MAODOM13","YesNo","Question")
    if($ans -eq "Yes"){
      Remove-Item $sesFile -Force -EA SilentlyContinue
      $w.Close()
      Start-Process powershell.exe -ArgumentList "-Sta -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$dir\login_win98.ps1`""
    }
  })
  if($script:isAdmin){
    $admBtn = New-Object Windows.Controls.Button -Property @{Content="Админ-панель";Height=24;Padding="10,0,10,0";Background=(B "#FFD97706");Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=11.5;FontWeight="Bold";BorderThickness="0";HorizontalAlignment="Center";VerticalAlignment="Center";Cursor="Hand"}
    $admBtn.Add_Click({
      $af = New-Object Windows.Forms.Form -Property @{Text="Админ-панель MAODOM13";Size="520,475";StartPosition="CenterScreen";BackColor="#1E293B";ForeColor="White"}
    $lb = New-Object Windows.Forms.ListBox -Property @{Location="16,16";Size="470,150";BackColor="#0F172A";ForeColor="Cyan";Font="Consolas,10"}
    $refresh = { $lb.Items.Clear(); foreach($k in $users.Keys){ $lb.Items.Add("$k  |  Ник: $($users[$k].Nick)") | Out-Null } }
    & $refresh
    $tn = New-Object Windows.Forms.TextBox -Property @{Location="16,180";Size="225,25"}
    $tp = New-Object Windows.Forms.TextBox -Property @{Location="260,180";Size="226,25"}
    $bs = New-Object Windows.Forms.Button -Property @{Text="Сохранить";Location="16,216";Size="225,34";BackColor="#0284C7";FlatStyle="Flat"}
    $bd = New-Object Windows.Forms.Button -Property @{Text="Удалить";Location="260,216";Size="226,34";BackColor="#DC2626";FlatStyle="Flat"}
    $bs.Add_Click({ if($lb.SelectedItem){ $sm = ($lb.SelectedItem.ToString() -split '\|')[0].Trim(); if($tn.Text.Trim().Length -ge 2){ $users[$sm].Nick = $tn.Text.Trim() }; if($tp.Text.Trim().Length -ge 4){ $users[$sm].PassHash = (Get-Hash $tp.Text.Trim()) }; $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding UTF8; & $refresh; $tn.Text=""; $tp.Text="" } })
    $bd.Add_Click({ if($lb.SelectedItem){ $sm = ($lb.SelectedItem.ToString() -split '\|')[0].Trim(); $users.Remove($sm); $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding UTF8; & $refresh } })
    $lblRel = New-Object Windows.Forms.Label -Property @{Text="СБОРКА РЕЛИЗА (когда всё готово и проверено):";Location="16,270";Size="470,20";ForeColor="#FCD34D";Font="Segoe UI,9,style=Bold"}
    $curV = "1.3.4"
    if(Test-Path "$dir\version.json"){ try{ $curV = (Get-Content "$dir\version.json" -Raw | ConvertFrom-Json).version }catch{} }
    $tv = New-Object Windows.Forms.TextBox -Property @{Location="16,296";Size="110,25";Text=$curV;BackColor="#0F172A";ForeColor="White"}
    $tNotes = New-Object Windows.Forms.TextBox -Property @{Location="136,296";Size="350,25";Text="Обновление MAODOM13 OS: прицел, фикс крашей и твики FPS";BackColor="#0F172A";ForeColor="White"}
    $bGh = New-Object Windows.Forms.Button -Property @{Text="Подготовить ДЛЯ_GITHUB";Location="16,336";Size="225,40";BackColor="#7C3AED";FlatStyle="Flat";Font="Segoe UI,9,style=Bold"}
    $bExe = New-Object Windows.Forms.Button -Property @{Text="Собрать MAODOM13_SETUP.exe";Location="260,336";Size="226,40";BackColor="#16A34A";FlatStyle="Flat";Font="Segoe UI,9,style=Bold"}
    $prepGh = {
      $desk = [Environment]::GetFolderPath("Desktop"); $ghDir = Join-Path $desk "ДЛЯ_GITHUB"
      $vj = @{version=$tv.Text.Trim(); notes=$tNotes.Text.Trim()} | ConvertTo-Json -Compress
      [IO.File]::WriteAllText("$dir\version.json", $vj, [Text.Encoding]::UTF8)
      if(Test-Path $ghDir){ Remove-Item $ghDir -Recurse -Force }
      New-Item -ItemType Directory -Path $ghDir -Force | Out-Null
      Get-ChildItem $dir -Force | Where-Object { $_.Name -notin @("session.json","BACKUPS","ДЛЯ_ДРУГА","installed_state.json") } | ForEach-Object { Copy-Item $_.FullName $ghDir -Recurse -Force }
      [IO.File]::WriteAllText("$ghDir\users_db.json", '{"users":[]}', [Text.Encoding]::UTF8)
      return $ghDir
    }
    $bGh.Add_Click({
      $g = & $prepGh
      [Windows.Forms.MessageBox]::Show("Папка ДЛЯ_GITHUB (v$($tv.Text.Trim())) готова на Рабочем столе!`nМожно выгружать в GitHub.","MAODOM13 Admin","OK","Information") | Out-Null
    })
    $bExe.Add_Click({
      $g = & $prepGh; $desk = [Environment]::GetFolderPath("Desktop"); $frDir = Join-Path $desk "ДЛЯ_ДРУГА"
      if(!(Test-Path $frDir)){ New-Item -ItemType Directory -Path $frDir -Force | Out-Null }
      $outExe = Join-Path $frDir "MAODOM13_SETUP.exe"; if(Test-Path $outExe){ Remove-Item $outExe -Force }
      $zipTmp = "$env:TEMP\m13_rel.zip"; if(Test-Path $zipTmp){ Remove-Item $zipTmp -Force }
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      [System.IO.Compression.ZipFile]::CreateFromDirectory($g, $zipTmp)
      $manTmp = "$env:TEMP\m13_rel.manifest"
      [IO.File]::WriteAllText($manTmp, '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0"><trustInfo xmlns="urn:schemas-microsoft-com:asm.v3"><security><requestedPrivileges><requestedExecutionLevel level="requireAdministrator" uiAccess="false"/></requestedPrivileges></security></trustInfo></assembly>', [Text.Encoding]::UTF8)
      $csTmp = "$env:TEMP\m13_rel.cs"
      $cs = 'using System;using System.Diagnostics;using System.IO;using System.IO.Compression;using System.Reflection;using System.Windows.Forms;class Program{[STAThread]static void Main(){try{string dst=@"C:\Program Files\MAODOM13 MOD";if(!Directory.Exists(dst))Directory.CreateDirectory(dst);string z=Path.Combine(Path.GetTempPath(),"m13_i.zip");using(Stream s=Assembly.GetExecutingAssembly().GetManifestResourceStream("payload.zip"))using(FileStream f=new FileStream(z,FileMode.Create)){s.CopyTo(f);}using(ZipArchive a=ZipFile.OpenRead(z)){foreach(ZipArchiveEntry e in a.Entries){string fp=Path.Combine(dst,e.FullName);if(string.IsNullOrEmpty(e.Name)){Directory.CreateDirectory(fp);continue;}Directory.CreateDirectory(Path.GetDirectoryName(fp));e.ExtractToFile(fp,true);}}File.Delete(z);Process.Start(new ProcessStartInfo("icacls","\""+dst+"\" /grant *S-1-5-32-545:(OI)(CI)F /T /Q"){CreateNoWindow=true,UseShellExecute=false}).WaitForExit();string b=Path.Combine(dst,"INSTALL_MAODOM13.bat");if(File.Exists(b))Process.Start(new ProcessStartInfo("cmd.exe","/c \""+b+"\""){WorkingDirectory=dst,CreateNoWindow=true,UseShellExecute=false}).WaitForExit();MessageBox.Show("MAODOM13 OS успешно установлен!","MAODOM13 SETUP",MessageBoxButtons.OK,MessageBoxIcon.Information);}catch(Exception ex){MessageBox.Show("Ошибка: "+ex.Message,"MAODOM13 SETUP",MessageBoxButtons.OK,MessageBoxIcon.Error);}}}'
      [IO.File]::WriteAllText($csTmp, $cs, [Text.Encoding]::UTF8)
      $csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"; $ico = "$dir\maodom13.ico"
      $argsC = @("/nologo","/target:winexe","/reference:System.IO.Compression.dll","/reference:System.IO.Compression.FileSystem.dll","/win32manifest:$manTmp","/out:$outExe","/resource:$zipTmp,payload.zip",$csTmp)
      if(Test-Path $ico){ $argsC = @("/win32icon:$ico") + $argsC }
      & $csc @argsC
      if(Test-Path $outExe){ [Windows.Forms.MessageBox]::Show("MAODOM13_SETUP.exe (v$($tv.Text.Trim())) собран в папке ДЛЯ_ДРУГА!","MAODOM13 Admin","OK","Information") | Out-Null }
    })
    $af.Controls.AddRange(@($lb,$tn,$tp,$bs,$bd,$lblRel,$tv,$tNotes,$bGh,$bExe)); $af.ShowDialog() | Out-Null
    })
    $tbG.Children.Add($admBtn) | Out-Null
  }

  $macScreen = New-Object Windows.Controls.Border -Property @{CornerRadius="38";IsHitTestVisible=$false}
  $mg = New-Object Windows.Media.LinearGradientBrush -Property @{StartPoint="0,0";EndPoint="1,1"}
  $mg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF06080D"),0.0)))
  $mg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF141B29"),1.0)))
  $macScreen.Background = $mg

  $macBox = New-Object Windows.Controls.StackPanel -Property @{VerticalAlignment="Center";HorizontalAlignment="Center"}
  $logo5d = New-Object Windows.Controls.Grid -Property @{Height=88;HorizontalAlignment="Center";Margin="0,0,0,28"}
  for($d=6;$d -ge 1;$d--){ $logo5d.Children.Add((New-Object Windows.Controls.TextBlock -Property @{Text="MAODOM13 MOD";FontFamily="Segoe UI";FontSize=56;FontWeight="Bold";Foreground=(B "#FF1E293B");Margin="$($d*1.4),$($d*1.4),0,0"}))|Out-Null }
  $mainTxt = New-Object Windows.Controls.TextBlock -Property @{Text="MAODOM13 MOD";FontFamily="Segoe UI";FontSize=56;FontWeight="Bold";Foreground=[Windows.Media.Brushes]::White}
  $logo5d.Children.Add($mainTxt)|Out-Null

  $pbBg = New-Object Windows.Controls.Border -Property @{Width=340;Height=6;CornerRadius="3";Background=(B "#33FFFFFF");HorizontalAlignment="Center"}
  $pbFill = New-Object Windows.Controls.Border -Property @{Width=0;Height=6;CornerRadius="3";Background=(B "#FFFFFFFF");HorizontalAlignment="Left"}
  $pbBg.Child = $pbFill
  $macBox.Children.Add($logo5d)|Out-Null; $macBox.Children.Add($pbBg)|Out-Null
  $macScreen.Child = $macBox; $ui.Children.Add($macScreen)|Out-Null

  $script:st = 0
  $tm = New-Object Windows.Threading.DispatcherTimer -Property @{Interval=[TimeSpan]::FromMilliseconds(60)}
  $tm.Add_Tick({
    $script:st++
    if($null -ne $script:fxWin){ if($script:st -le 18){ $script:fxWin.Opacity = 1 - ($script:st / 18) } elseif($script:fxWin.IsVisible){ $script:fxWin.Close() } }
    $pbFill.Width = $script:st * 13.6
    if($script:st -ge 21){ $macScreen.Opacity = (25 - $script:st) / 4 }
    if($script:st -ge 25){ $tm.Stop(); $ui.Children.Remove($macScreen) }
  })
  $tm.Start(); $w.ShowDialog() | Out-Null
}