Add-Type -AssemblyName System.Windows.Forms, System.Drawing, PresentationFramework, PresentationCore, WindowsBase
function C($h){ [Windows.Media.ColorConverter]::ConvertFromString($h) }
function B($h){ New-Object Windows.Media.SolidColorBrush((C $h)) }
function Get-Hash($s){ [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($s))).Replace("-","") }

$dir = "$env:USERPROFILE\Desktop\ПРИЛОЖЕНИЕ"
$dbFile = "$dir\users_db.json"; $sesFile = "$dir\session.json"
$users = @{}
if(Test-Path $dbFile){ $raw = Get-Content $dbFile -Raw | ConvertFrom-Json; if($raw){ $raw.PSObject.Properties | ForEach-Object { $users[$_.Name] = $_.Value } } }
$ses = if(Test-Path $sesFile){ Get-Content $sesFile -Raw | ConvertFrom-Json }else{ $null }

$f = New-Object Windows.Forms.Form -Property @{Text="Аккаунт — MAODOM13 MOD";Size="500,320";StartPosition="CenterScreen";BackColor="#C0C0C0";FormBorderStyle="FixedDialog";MaximizeBox=$false;MinimizeBox=$false}
$hdr = New-Object Windows.Forms.Panel -Property @{Location="6,6";Size="472,26";BackColor="#000080"}
$hLbl = New-Object Windows.Forms.Label -Property @{Text="  АВТОРИЗАЦИЯ И РЕГИСТРАЦИЯ // MAODOM13 MOD";ForeColor="White";Font="Tahoma,9.5,style=Bold";Location="4,5";Size="460,18"}
$hdr.Controls.Add($hLbl); $f.Controls.Add($hdr)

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
$tNick = New-Object Windows.Forms.TextBox -Property @{PlaceholderText="Например: Maodom_Player";Font="Tahoma,9.5";Location="258,77";Size="210,22"}
$lMail = New-Object Windows.Forms.Label -Property @{Text="Почта (Email):";Font="Tahoma,9";Location="160,110";Size="95,20"}
$tMail = New-Object Windows.Forms.TextBox -Property @{PlaceholderText="player@mail.ru";Font="Tahoma,9.5";Location="258,107";Size="210,22"}
$lPass = New-Object Windows.Forms.Label -Property @{Text="Пароль:";Font="Tahoma,9";Location="160,140";Size="95,20"}
$tPass = New-Object Windows.Forms.TextBox -Property @{PasswordChar="*";PlaceholderText="Введите пароль";Font="Tahoma,9.5";Location="258,137";Size="210,22"}
$err = New-Object Windows.Forms.Label -Property @{ForeColor="Red";Font="Tahoma,8.5,style=Bold";Location="160,164";Size="310,22"}

$bOk = New-Object Windows.Forms.Button -Property @{Font="Tahoma,9.5,style=Bold";Location="258,190";Size="112,28"}
$bEx = New-Object Windows.Forms.Button -Property @{Text="Выход";Font="Tahoma,9";Location="376,190";Size="92,28"}
$pwr = New-Object Windows.Forms.Button -Property @{Text="⏻  POWER ON";Font="Consolas,9,style=Bold";BackColor="#222222";ForeColor="Lime";Location="185,236";Size="110,26"}
$pwr.Add_Click({ $bOk.PerformClick() }); $f.AcceptButton = $bOk

function Set-Tab($t){
  $script:authTab = $t; $err.Text = ""; $err.ForeColor = [Drawing.Color]::Red
  $lNick.Visible = ($t -eq "reg"); $tNick.Visible = ($t -eq "reg")
  $lMail.Visible = ($t -ne "admin"); $tMail.Visible = ($t -ne "admin")
  $tabLogin.BackColor = if($t -eq "login"){"#FFFFE1"}else{"#C0C0C0"}
  $tabReg.BackColor   = if($t -eq "reg"){"#FFFFE1"}else{"#C0C0C0"}
  $tabAdmin.BackColor = if($t -eq "admin"){"#FFE4E1"}else{"#C0C0C0"}
  if($t -eq "reg"){ $bOk.Text = "СОЗДАТЬ"; $tPass.Text = "" }
  elseif($t -eq "admin"){ $bOk.Text = "АДМИН ВХОД"; $tPass.Text = ""; $err.ForeColor = [Drawing.Color]::Navy; $err.Text = "Введите мастер-пароль администратора" }
  else {
    $bOk.Text = "ВОЙТИ"
    if($null -ne $ses -and !$ses.IsAdmin){
      $tMail.Text = $ses.Email; $tPass.Text = "********"
      $err.ForeColor = [Drawing.Color]::DarkGreen; $err.Text = "✔ Запомнен: $($ses.Nick) (вход без дыма)"
    }
  }
}
$tabLogin.Add_Click({ Set-Tab "login" })
$tabReg.Add_Click({ Set-Tab "reg" })
$tabAdmin.Add_Click({ Set-Tab "admin" })
Set-Tab $script:authTab
$f.Controls.AddRange(@($crt,$tabLogin,$tabReg,$tabAdmin,$lNick,$tNick,$lMail,$tMail,$lPass,$tPass,$err,$bOk,$bEx,$pwr))
$script:ok = $false; $script:activeNick = "Игрок"; $script:isAdmin = $false; $script:firstTime = $false; $script:fxWin = $null
$bOk.Add_Click({
  $mail = $tMail.Text.Trim().ToLower()
  $pass = $tPass.Text.Trim()
  $nick = $tNick.Text.Trim()

  if($script:authTab -eq "admin"){
    if($pass -eq "4343"){
      $script:activeNick = "[ADMIN] MAODOM13"; $script:isAdmin = $true; $script:firstTime = $false
      @{ Email = "admin@maodom13.ru"; Nick = $script:activeNick; IsAdmin = $true } | ConvertTo-Json | Set-Content $sesFile -Encoding utf8
      $script:ok = $true; $f.Close(); return
    } else { $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Неверный админ-пароль!"; return }
  }

  if($script:authTab -eq "login" -and $null -ne $ses -and !$ses.IsAdmin -and $mail -eq $ses.Email -and $pass -eq "********"){
    $script:activeNick = $ses.Nick; $script:firstTime = $false
  } else {
    if($mail -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$'){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Укажите корректный Email (name@mail.ru)"; return }
    if($pass.Length -lt 4){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Пароль должен быть от 4 символов"; return }
    if($script:authTab -eq "reg"){
      if($nick.Length -lt 2){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Введите ваш игровой никнейм"; return }
      if($users.ContainsKey($mail)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Эта почта уже занята! Нажмите 'Вход'"; return }
      $users[$mail] = @{ Nick = $nick; PassHash = (Get-Hash $pass); Created = (Get-Date -Format "yyyy-MM-dd HH:mm") }
      $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding utf8
      $script:activeNick = $nick; $script:firstTime = $true
    } else {
      if(!$users.ContainsKey($mail)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Аккаунт не найден. Нажмите 'Регистрация'"; return }
      if($users[$mail].PassHash -ne (Get-Hash $pass)){ $err.ForeColor=[Drawing.Color]::Red; $err.Text = "Неверный пароль от аккаунта!"; return }
      $script:activeNick = $users[$mail].Nick; $script:firstTime = $false
    }
    @{ Email = $mail; Nick = $script:activeNick; IsAdmin = $false } | ConvertTo-Json | Set-Content $sesFile -Encoding utf8
  }

  if($script:firstTime){
    $bOk.Enabled = $false; $script:alarmMode = $true
    $rad = [IO.Directory]::GetFiles($dir) | Where-Object { $_ -match '\.(mp3|wav)$' -and $_ -notmatch '(boot|sfx_)' } | Select-Object -First 1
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
      if($k -eq 0 -and $script:mp1){ $script:mp1.Stop(); $script:mp1.Close() }
      $f.Left = $ox + $rnd.Next(-14,15); $f.Top = $oy + $rnd.Next(-12,13)
      $crt.Invalidate(); [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 95
    }
    $script:fxWin = $fx
  }
  $script:ok = $true; $f.Close()
})
$bEx.Add_Click({ $f.Close() }); $f.ShowDialog() | Out-Null

if($script:ok){
  $fonCode = (Get-Content "$dir\ФОН\fon_win98.ps1" -Raw) -replace '\$w\.ShowDialog\(\)\s*\|\s*Out-Null',''
  $fonCode = $fonCode.Replace('   MAODOM13 OS   |   Система   |   Античит', "   MAODOM13 OS   |   $($script:activeNick)   |   Античит")
  Invoke-Expression $fonCode

  if($script:isAdmin){
    $admBtn = New-Object Windows.Controls.Button -Property @{Content="👑 Админ-панель";Height=24;Padding="10,0,10,0";Background=(B "#FFD97706");Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=11.5;FontWeight="Bold";BorderThickness="0";HorizontalAlignment="Center";VerticalAlignment="Center";Cursor="Hand"}
    $admBtn.Add_Click({
      $af = New-Object Windows.Forms.Form -Property @{Text="Админ-панель MAODOM13 — Управление пользователями";Size="520,380";StartPosition="CenterScreen";BackColor="#1E293B";ForeColor="White"}
      $lb = New-Object Windows.Forms.ListBox -Property @{Location="16,16";Size="470,170";BackColor="#0F172A";ForeColor="Cyan";Font="Consolas,10"}
      $refresh = { $lb.Items.Clear(); foreach($k in $users.Keys){ $lb.Items.Add("$k  |  Ник: $($users[$k].Nick)  |  Создан: $($users[$k].Created)") | Out-Null } }
      & $refresh
      $tn = New-Object Windows.Forms.TextBox -Property @{PlaceholderText="Новый никнейм";Location="16,200";Size="225,25"}
      $tp = New-Object Windows.Forms.TextBox -Property @{PlaceholderText="Новый пароль (от 4 симв.)";Location="260,200";Size="226,25"}
      $bs = New-Object Windows.Forms.Button -Property @{Text="Сохранить изменения";Location="16,240";Size="225,34";BackColor="#0284C7";FlatStyle="Flat"}
      $bd = New-Object Windows.Forms.Button -Property @{Text="Удалить аккаунт";Location="260,240";Size="226,34";BackColor="#DC2626";FlatStyle="Flat"}
      $bs.Add_Click({
        if($lb.SelectedItem){
          $selMail = ($lb.SelectedItem.ToString() -split '\|')[0].Trim()
          if($tn.Text.Trim().Length -ge 2){ $users[$selMail].Nick = $tn.Text.Trim() }
          if($tp.Text.Trim().Length -ge 4){ $users[$selMail].PassHash = (Get-Hash $tp.Text.Trim()) }
          $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding utf8; & $refresh; $tn.Text=""; $tp.Text=""
        }
      })
      $bd.Add_Click({
        if($lb.SelectedItem){
          $selMail = ($lb.SelectedItem.ToString() -split '\|')[0].Trim()
          $users.Remove($selMail); $users | ConvertTo-Json -Depth 4 | Set-Content $dbFile -Encoding utf8; & $refresh
        }
      })
      $af.Controls.AddRange(@($lb,$tn,$tp,$bs,$bd)); $af.ShowDialog() | Out-Null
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
  for($d=6;$d -ge 1;$d--){
    $sh = New-Object Windows.Controls.TextBlock -Property @{Text="MAODOM13 MOD";FontFamily="Segoe UI";FontSize=56;FontWeight="Bold";Foreground=(B "#FF1E293B");Margin="$($d*1.4),$($d*1.4),0,0"}
    $logo5d.Children.Add($sh)|Out-Null
  }
  $mainTxt = New-Object Windows.Controls.TextBlock -Property @{Text="MAODOM13 MOD";FontFamily="Segoe UI";FontSize=56;FontWeight="Bold"}
  $lg = New-Object Windows.Media.LinearGradientBrush -Property @{StartPoint="0,0";EndPoint="0,1"}
  $lg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FFFFFFFF"),0.0)))
  $lg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FFCBD5E1"),1.0)))
  $mainTxt.Foreground = $lg
  $mainTxt.Effect = New-Object Windows.Media.Effects.DropShadowEffect -Property @{Color=(C "#FFFFFF");BlurRadius=24;ShadowDepth=0;Opacity=0.4}
  $logo5d.Children.Add($mainTxt)|Out-Null

  $pbBg = New-Object Windows.Controls.Border -Property @{Width=340;Height=6;CornerRadius="3";Background=(B "#33FFFFFF");HorizontalAlignment="Center"}
  $pbFill = New-Object Windows.Controls.Border -Property @{Width=0;Height=6;CornerRadius="3";Background=(B "#FFFFFFFF");HorizontalAlignment="Left"}
  $pbBg.Child = $pbFill
  $macBox.Children.Add($logo5d)|Out-Null; $macBox.Children.Add($pbBg)|Out-Null
  $macScreen.Child = $macBox; $ui.Children.Add($macScreen)|Out-Null

  $script:st = 0
  $tm = New-Object Windows.Threading.DispatcherTimer -Property @{Interval=[TimeSpan]::FromMilliseconds(100)}
  $tm.Add_Tick({
    $script:st++
    if($null -ne $script:fxWin){ if($script:st -le 30){ $script:fxWin.Opacity = 1 - ($script:st / 30) } elseif($script:fxWin.IsVisible){ $script:fxWin.Close() } }
    $pbFill.Width = $script:st * 8.5
    if($script:st -ge 34){ $macScreen.Opacity = (40 - $script:st) / 6 }
    if($script:st -ge 40){ $tm.Stop(); $ui.Children.Remove($macScreen) }
  })
  $tm.Start(); $w.ShowDialog() | Out-Null
}

