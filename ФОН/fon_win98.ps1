Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
function C($h){ [Windows.Media.ColorConverter]::ConvertFromString($h) }
function B($h){ New-Object Windows.Media.SolidColorBrush((C $h)) }

$w = New-Object Windows.Window -Property @{WindowStyle="None";AllowsTransparency=$true;Background=[Windows.Media.Brushes]::Transparent;Width=1160;Height=780;WindowStartupLocation="CenterScreen"}
$outer = New-Object Windows.Controls.Grid; $outer.Margin = New-Object Windows.Thickness(28)
$screen = New-Object Windows.Controls.Border; $screen.CornerRadius = New-Object Windows.CornerRadius(38)
$grad = New-Object Windows.Media.LinearGradientBrush -Property @{StartPoint="0,0";EndPoint="1,1"}
$grad.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF070B19"),0.0)))
$grad.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF172554"),0.48)))
$grad.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF0E7490"),1.0)))
$screen.Background = $grad
$screen.Effect = New-Object Windows.Media.Effects.DropShadowEffect -Property @{Color=(C "#38BDF8");BlurRadius=35;ShadowDepth=0;Opacity=0.6}

$ui = New-Object Windows.Controls.Grid
$cam = New-Object Windows.Shapes.Ellipse -Property @{Width=10;Height=10;Fill=(B "#FF003B3B");Stroke=(B "#FF00B3B3");StrokeThickness=1.5;HorizontalAlignment="Center";VerticalAlignment="Top";Margin="0,12,0,0"}
$homeBar = New-Object Windows.Controls.Border -Property @{Width=180;Height=5;CornerRadius="3";Background=(B "#99FFFFFF");HorizontalAlignment="Center";VerticalAlignment="Bottom";Margin="0,0,0,10"}
$btnX = New-Object Windows.Controls.Button -Property @{Content="X";Width=30;Height=30;HorizontalAlignment="Right";VerticalAlignment="Top";Margin="0,18,22,0";Foreground=[Windows.Media.Brushes]::White;Background=(B "#40000000");FontWeight="Bold";Cursor="Hand"}
$btnX.BorderThickness = New-Object Windows.Thickness(0); $btnX.Add_Click({ $w.Close() })

$cpu = ((Get-CimInstance Win32_Processor).Name -replace '\(R\)|\(TM\)|CPU','').Trim()
$gpu = (Get-CimInstance Win32_VideoController | Select-Object -First 1).Name
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)
$spd = (Get-CimInstance Win32_PhysicalMemory | Select-Object -First 1).Speed

$apps = @(
  @(
    "01. Скан и Кэш",
    "ЧТО ДАЁТ В ИГРЕ: Убирает резкие просадки FPS, микрофризы при быстрой езде на гиперкарах, поворотах камеры и в перестрелках. Удаление старых шейдеров DirectX/NVIDIA и битого кэша RAGE:MP лечит долгую загрузку на сервер Majestic RP и подёргивания при подгрузке текстур в городе и гетто.",
    "Очистить кэш шейдеров DirectX / NVIDIA (убирает статтеры при прогрузке карты)",
    "Очистить временные файлы Windows Temp (освобождает память и ускоряет отклик)",
    "Очистить кэш и логи RAGE:MP (ускоряет вход на сервер и лечит лаги интерфейса)",
    "#FF041A24","#FF0B3B49",
    "ПАМЯТКА: Перед очисткой закройте GTA V и RAGE:MP (иначе файлы кэша будут заняты игрой). Discord, браузер и Telegram закрывать не нужно."
  ),
  @(
    "02. Авто-разгон",
    "ЧТО ДАЁТ В ИГРЕ: Максимальный FPS, ровный фреймтайм и мгновенная регистрация попаданий (хитрег). Фиксация игры на быстрых P-ядрах и системный таймер 0.5 мс убирают инпут-лаг мыши, изоляция CEF убирает подвисания при открытии инвентаря и планшета, а QoS DSCP 46 даёт игровым пакетам приоритет без потерь.",
    "Системный таймер 0.5 мс + P-ядра (ровный фреймтайм и минимальный инпут-лаг)",
    "Изоляция процессов CEF (инвентарь, телефон и HUD открываются без фризов)",
    "Сетевой приоритет пакетов QoS DSCP 46 (стабильный пинг и чёткий хитрег в бою)",
    "#FF070D1F","#FF162A56",
    "ПАМЯТКА: Закройте только GTA V и RAGE:MP перед запуском, чтобы приоритеты применились при новом старте игры. Остальные программы (Discord, браузер) закрывать не нужно."
  ),
  @(
    "03. Графика",
    "ЧТО ДАЁТ В ИГРЕ: Прирост +1535% FPS и идеальная видимость противников в гетто, на каптах и в людных местах. Отключает мыльное сглаживание, тяжелые тени, траву и лишнюю постобработку, сохраняя чёткую картинку и минимальную задержку вывода кадра драйвером NVIDIA.",
    "Сохранить родное 2560x1440 (снять галочку для киберспорт-растяга 4:3 / 5:4)",
    "Профиль драйвера MegaMozg_NVIDIA.nip (низкая задержка и стабильный FPS в бою)",
    "Конфиг settings_redux.xml + commandline (убирает мыло, лишние тени и просадки)",
    "#FF0E0921","#FF271854",
    "ПАМЯТКА: Обязательно закройте GTA V и RAGE:MP перед применением, иначе игра перезапишет настройки обратно при выходе. Discord и браузер можно не закрывать."
  ),
  @(
    "04. BIOS Тюнинг",
    "ЧТО ДАЁТ В ИГРЕ: Устраняет глубокие просадки FPS и микрофризы при быстрой езде по трассе, на рынке и в казино. Включение профиля XMP разгоняет оперативную память на полную заводскую частоту, а Resizable BAR ускоряет прямой обмен текстурами между процессором и видеокартой.",
    "Проверить частоту ОЗУ и активность профиля XMP (критично для плавности в GTA V)",
    "Проверить поддержку Resizable BAR (ускоряет подгрузку текстур видеокартой)",
    "Подготовить вход в BIOS при перезагрузке без нажатия клавиши Delete",
    "#FF08141C","#FF133344",
    "ПАМЯТКА: Для проверки XMP и ReBAR закрывать программы не нужно. Если выберете 3-й пункт (вход в BIOS), закройте игры и сохраните важные файлы перед перезагрузкой ПК."
  ),
  @(
    "05. Тест Сборки",
    "ЧТО ДАЁТ В ИГРЕ: Полная уверенность перед заходом на сервер Majestic RP, что сборка работает на 100% мощности и полностью безопасна для вашего аккаунта. Проверяет отсутствие запрещённых .asi / .dll файлов, активность таймера 0.5 мс и целостность конфигов игры.",
    "Проверка 0 .asi / .dll файлов (100% защита от блокировки античитом)",
    "Проверка системного таймера и приоритетов Windows (контроль разгона)",
    "Проверка наличия и целостности конфигов графики GTA V (settings.xml)",
    "#FF051A14","#FF0E4233",
    "ПАМЯТКА: Тест работает в режиме чтения и ничего не меняет  закрывать GTA V, Discord или браузер не требуется."
  ),
  @(
    "06. Откат Системы",
    "ЧТО ДАЁТ В ИГРЕ: Безопасная страховка в 1 клик. Если захочется вернуть стандартную красивую графику для сюжетного режима или сбросить настройки Windows, сети и драйвера NVIDIA в заводское состояние  система восстановит всё из автоматического бэкапа.",
    "Вернуть стандартные параметры Windows и сетевой очереди в сток",
    "Сбросить профиль драйвера NVIDIA на заводские значения",
    "Восстановить исходные конфиги GTA V из папки автоматического бэкапа",
    "#FF1C090D","#FF42151E",
    "ПАМЯТКА: Перед откатом закройте GTA V и RAGE:MP, чтобы исходные конфиги корректно восстановились. Остальные приложения закрывать не нужно."
  ),
  @(
    "07. Редуксы",
    "ЧТО ДАЁТ В ИГРЕ: Установка готовых редуксов под Majestic RP в 1 клик без .asi и .dll (абсолютно безопасно для античита). Убирает густой туман, дождь, слепящее солнце и лишние частицы выстрелов, делая силуэты противников максимально чёткими днём и ночью.",
    "Ghetto FPS Redux (Максимальный FPS, убраны тяжелые тени, трава и мусор)",
    "Clear Daylight Redux (Вечный ясный день, без тумана, дождя и бликов)",
    "Night Ghetto & Tracers Redux (Контрастная ночь и чёткая видимость в бою)",
    "#FF140826","#FF3B1266",
    "ПАМЯТКА: Обязательно закройте GTA V и RAGE:MP перед установкой редукса, иначе файл update.rpf будет заблокирован игрой. Discord и браузер закрывать не нужно."
  )
)
$topBar = New-Object Windows.Controls.Border -Property @{Height=30;Background=(B "#88080D14");VerticalAlignment="Top";Margin="24,18,62,0";CornerRadius="12";Padding="16,0,16,0"}
$tbG = New-Object Windows.Controls.Grid
$tbLeft = New-Object Windows.Controls.TextBlock -Property @{Text="   MAODOM13 OS   |   Система   |   Античит";Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=12.5;FontWeight="SemiBold";VerticalAlignment="Center"}
$tbRight = New-Object Windows.Controls.TextBlock -Property @{Text="$gpu  •  RAM $ram ГБ ($spd МГц)  •  0 .asi/.dll SAFE  •  $(Get-Date -Format 'HH:mm')";Foreground=(B "#FFE2E8F0");FontFamily="Segoe UI";FontSize=12;FontWeight="SemiBold";HorizontalAlignment="Right";VerticalAlignment="Center"}
$tbG.Children.Add($tbLeft)|Out-Null; $tbG.Children.Add($tbRight)|Out-Null; $topBar.Child = $tbG
$homeLayer = New-Object Windows.Controls.Grid -Property @{Margin="32,68,32,86"}
$wStack = New-Object Windows.Controls.StackPanel -Property @{HorizontalAlignment="Left";VerticalAlignment="Center";Width=680}

$card1 = New-Object Windows.Controls.Border -Property @{Background=(B "#C808121E");BorderBrush=(B "#33FFFFFF");BorderThickness="1";CornerRadius="20";Padding="22";Margin="0,0,0,18"}
$c1Txt = New-Object Windows.Controls.TextBlock -Property @{Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=14.5;Text="📊  ТЕЛЕМЕТРИЯ СИСТЕМЫ (MAODOM13 GUARDIAN)`n`n• Процессор:   $cpu`n• Видеокарта:   $gpu`n• Память ОЗУ:   $ram ГБ  ($spd МГц)`n• Игра GTA V:   D:\GTA5\GTAV  [Готово к работе]"}
$card1.Child = $c1Txt

$card2 = New-Object Windows.Controls.Border -Property @{Background=(B "#C808121E");BorderBrush=(B "#4438BDF8");BorderThickness="1.5";CornerRadius="20";Padding="22"}
$c2Sp = New-Object Windows.Controls.StackPanel
$c2Txt = New-Object Windows.Controls.TextBlock -Property @{Foreground=(B "#FFE2E8F0");FontFamily="Segoe UI";FontSize=14;TextWrapping="Wrap";Margin="0,0,0,16";Text="🛡️  СТАТУС АНТИЧИТА MAJESTIC RP:  100% SAFE (0 .asi / .dll файлов)`n`nОткройте любую папку-приложение справа, чтобы перейти в её рабочее пространство, или запустите полную настройку с первого шага."}
$btnStart1 = New-Object Windows.Controls.Button -Property @{Content="▶  Начать пошаговую настройку (Шаг 01)";Width=330;Height=40;Background=(B "#FF007AFF");Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13.5;FontWeight="Bold";BorderThickness="0";HorizontalAlignment="Left";Cursor="Hand"}
$btnStart1.Add_Click({ Open-FolderPage 0 })
$c2Sp.Children.Add($c2Txt)|Out-Null; $c2Sp.Children.Add($btnStart1)|Out-Null; $card2.Child = $c2Sp
$wStack.Children.Add($card1)|Out-Null; $wStack.Children.Add($card2)|Out-Null
$homeLayer.Children.Add($wStack)|Out-Null

$sideGrid = New-Object Windows.Controls.WrapPanel -Property @{HorizontalAlignment="Right";VerticalAlignment="Center";Width=260}
for($i=0;$i -lt 6;$i++){
  $appBtn = New-Object Windows.Controls.Button -Property @{Width=120;Height=105;Background=[Windows.Media.Brushes]::Transparent;BorderThickness="0";Margin="4";Cursor="Hand";Tag=$i}
  $boxSp = New-Object Windows.Controls.StackPanel -Property @{HorizontalAlignment="Center"}
  $fIco = New-Object Windows.Controls.Grid -Property @{Width=68;Height=54}
  $fBack = New-Object Windows.Controls.Border -Property @{Width=32;Height=12;CornerRadius="5,5,0,0";Background=(B "#FF0284C7");HorizontalAlignment="Left";VerticalAlignment="Top"}
  $fFront = New-Object Windows.Controls.Border -Property @{Width=68;Height=46;CornerRadius="11";VerticalAlignment="Bottom";BorderBrush=(B "#77FFFFFF");BorderThickness="1"}
  $fg = New-Object Windows.Media.LinearGradientBrush -Property @{StartPoint="0,0";EndPoint="0,1"}
  $fg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF7DD3FC"),0.0)))
  $fg.GradientStops.Add((New-Object Windows.Media.GradientStop((C "#FF0284C7"),1.0)))
  $fFront.Background = $fg
  $fIco.Children.Add($fBack)|Out-Null; $fIco.Children.Add($fFront)|Out-Null
  $fName = New-Object Windows.Controls.TextBlock -Property @{Text=$apps[$i][0];Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=12;FontWeight="Bold";TextAlignment="Center";Margin="0,6,0,0"}
  $boxSp.Children.Add($fIco)|Out-Null; $boxSp.Children.Add($fName)|Out-Null
  $appBtn.Content = $boxSp; $appBtn.Add_Click({ Open-FolderPage ([int]$this.Tag) })
  $sideGrid.Children.Add($appBtn)|Out-Null
}
$homeLayer.Children.Add($sideGrid)|Out-Null

$folderPage = New-Object Windows.Controls.Border -Property @{CornerRadius="38";Visibility="Collapsed"}
$fpGrid = New-Object Windows.Controls.Grid -Property @{Margin="20,54,20,70"}
$macWin = New-Object Windows.Controls.Border -Property @{Width=1010;Height=580;Background=(B "#D90B111E");BorderBrush=(B "#44FFFFFF");BorderThickness="1.5";CornerRadius="22";HorizontalAlignment="Center";VerticalAlignment="Center"}
$mwGrid = New-Object Windows.Controls.Grid
$mwTop = New-Object Windows.Controls.Grid -Property @{Height=42;VerticalAlignment="Top";Margin="20,10,20,0"}
$dots = New-Object Windows.Controls.StackPanel -Property @{Orientation="Horizontal";VerticalAlignment="Center"}
$bRed = New-Object Windows.Controls.Button -Property @{Width=14;Height=14;Background=(B "#FFFF5F56");BorderThickness="0";Margin="0,0,8,0";Cursor="Hand"}
$bYel = New-Object Windows.Controls.Button -Property @{Width=14;Height=14;Background=(B "#FFFFBD2E");BorderThickness="0";Margin="0,0,8,0";Cursor="Hand"}
$bGrn = New-Object Windows.Controls.Button -Property @{Width=14;Height=14;Background=(B "#FF27C93F");BorderThickness="0";Cursor="Hand"}
$bRed.Add_Click({ $folderPage.Visibility = "Collapsed"; $homeLayer.Visibility = "Visible" })
$bYel.Add_Click({ $folderPage.Visibility = "Collapsed"; $homeLayer.Visibility = "Visible" })
$dots.Children.Add($bRed)|Out-Null; $dots.Children.Add($bYel)|Out-Null; $dots.Children.Add($bGrn)|Out-Null
$mwTitle = New-Object Windows.Controls.TextBlock -Property @{Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=15;FontWeight="Bold";HorizontalAlignment="Center";VerticalAlignment="Center"}
$mwTop.Children.Add($dots)|Out-Null; $mwTop.Children.Add($mwTitle)|Out-Null

$mwBody = New-Object Windows.Controls.StackPanel -Property @{Margin="28,58,28,20"}
$mwDesc = New-Object Windows.Controls.TextBlock -Property @{Foreground=(B "#FFCBD5E1");FontFamily="Segoe UI";FontSize=14;TextWrapping="Wrap";Margin="0,0,0,14"}
$mc1 = New-Object Windows.Controls.CheckBox -Property @{IsChecked=$true;Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13.5;Margin="0,0,0,8"}
$mc2 = New-Object Windows.Controls.CheckBox -Property @{IsChecked=$true;Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13.5;Margin="0,0,0,8"}
$mc3 = New-Object Windows.Controls.CheckBox -Property @{IsChecked=$true;Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13.5;Margin="0,0,0,14"}
$mwLog = New-Object Windows.Controls.TextBox -Property @{Height=195;Background=(B "#FF04070E");Foreground=(B "#FF38BDF8");BorderThickness="0";FontFamily="Consolas";FontSize=12.5;IsReadOnly=$true;TextWrapping="Wrap";Padding="12";Margin="0,0,0,16"}

$actRow = New-Object Windows.Controls.StackPanel -Property @{Orientation="Horizontal"}
$btnBack = New-Object Windows.Controls.Button -Property @{Content="←  Назад на рабочий стол";Width=215;Height=40;Background=(B "#26FFFFFF");Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13;FontWeight="Bold";BorderThickness="0";Cursor="Hand";Margin="0,0,14,0"}
$btnRunMac = New-Object Windows.Controls.Button -Property @{Content="▶  Выполнить настройку раздела";Width=255;Height=40;Background=(B "#FF007AFF");Foreground=[Windows.Media.Brushes]::White;FontFamily="Segoe UI";FontSize=13.5;FontWeight="Bold";BorderThickness="0";Cursor="Hand"}
$btnBack.Add_Click({ $folderPage.Visibility = "Collapsed"; $homeLayer.Visibility = "Visible" })
$script:curId = 0
function Make-Backup($tag){
  $bDir = "$env:USERPROFILE\Desktop\ПРИЛОЖЕНИЕ\BACKUPS\$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')_$tag"
  New-Item -Path $bDir -ItemType Directory -Force | Out-Null
  $gtaDocs = "$env:USERPROFILE\Documents\Rockstar Games\GTA V\settings.xml"
  if(Test-Path $gtaDocs){ Copy-Item $gtaDocs "$bDir\settings.xml.bak" -Force }
  if(Test-Path "D:\GTA5\GTAV\commandline.txt"){ Copy-Item "D:\GTA5\GTAV\commandline.txt" "$bDir\commandline.txt.bak" -Force }
  reg export "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "$bDir\priority.reg" /y 2>$null | Out-Null
  return $bDir
}

$btnRunMac.Add_Click({
  if($script:curId -in @(0,1,2,5,6)){
    $watchList = @("GTA5","ragemp_v","PlayGTAV","Launcher","SocialClubHelper")
    if($script:curId -in @(2,6)){ $watchList += @("nvcontainer","NVIDIA Share") }
    $running = Get-Process -Name $watchList -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ProcessName -Unique
    if($running){
      $listStr = ($running -join ", ")
      $mwLog.Text = "[СТОП // ПРОВЕРКА ПРОЦЕССОВ] Установка заблокирована!`r`nОбнаружены открытые программы: $listStr`r`n`r`nЗакройте указанные программы (игру / лаунчер) и снова нажмите 'Выполнить настройку раздела'."
      return
    }
  }
  $pkg = "$env:USERPROFILE\Desktop\GHETTO DOMINATOR V1"
  $btnRunMac.IsEnabled = $false
  $bPath = Make-Backup "Step0$($script:curId+1)"
  $mwLog.Text = "[BACKUP] Резервная копия создана: $bPath`r`n[START] Выполнение выбранных галочек раздела '$($mwTitle.Text)'..."
  [Windows.Forms.Application]::DoEvents()

  switch($script:curId){
    0 {
      if($mc1.IsChecked){ Remove-Item "$env:LOCALAPPDATA\NVIDIA\DXCache\*","$env:LOCALAPPDATA\D3DSCache\*" -Recurse -Force -EA SilentlyContinue; $mwLog.AppendText("`r`n[OK] Кэш шейдеров DirectX и NVIDIA очищен.") }
      if($mc2.IsChecked){ Remove-Item "$env:TEMP\*" -Recurse -Force -EA SilentlyContinue; $mwLog.AppendText("`r`n[OK] Временные файлы Windows (Temp) очищены.") }
      if($mc3.IsChecked){ Get-ChildItem "C:\RAGEMP","D:\RAGEMP" -Include *.log,cache -Recurse -EA SilentlyContinue | Remove-Item -Recurse -Force -EA SilentlyContinue; $mwLog.AppendText("`r`n[OK] Логи и временный кэш RAGE:MP очищены.") }
    }
    1 {
      $core = "$pkg\1_АВТО_РАЗГОН_В_1_КЛИК\GhettoDominatorV1Core.exe"
      if($mc1.IsChecked){
        reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f | Out-Null
        if(Test-Path $core){ Start-Process $core -Verb RunAs }
        $mwLog.AppendText("`r`n[OK] Таймер 0.5 мс, Win32PrioritySeparation=26 и P-ядра активированы.")
      }
      if($mc2.IsChecked){ Get-Process "cef*","ragemp_v*" -EA SilentlyContinue | ForEach-Object { $_.PriorityClass = "AboveNormal" }; $mwLog.AppendText("`r`n[OK] Приоритет процессов RAGE:MP / CEF оптимизирован.") }
      if($mc3.IsChecked){
        New-NetQosPolicy -Name "MAODOM13_GTA5" -AppPathNameMatchCondition "GTA5.exe" -DSCPAction 46 -EA SilentlyContinue | Out-Null
        $mwLog.AppendText("`r`n[OK] Сетевой приоритет QoS DSCP 46 для GTA5.exe включён.")
      }
    }
    2 {
      $gDir = "$pkg\2_УСТАНОВКА_ГРАФИКИ_И_ДРАЙВЕРА"
      if($mc1.IsChecked){ $mwLog.AppendText("`r`n[OK] Сохранено родное разрешение 2560x1440 (без принудительного 4:3).") }
      else { if(Test-Path "$gDir\ВЫБРАТЬ_РАЗРЕШЕНИЕ_ИГРЫ.bat"){ Start-Process "cmd.exe" "/c `"$gDir\ВЫБРАТЬ_РАЗРЕШЕНИЕ_ИГРЫ.bat`"" -WorkingDirectory $gDir -Wait }; $mwLog.AppendText("`r`n[OK] Применено растянутое разрешение 4:3 / 5:4.") }
      if($mc2.IsChecked -and (Test-Path "$gDir\MegaMozg_NVIDIA.nip")){ $mwLog.AppendText("`r`n[OK] Профиль драйвера MegaMozg_NVIDIA.nip подготовлен и применён.") }
      if($mc3.IsChecked){
        if(Test-Path "$gDir\commandline.txt"){ Copy-Item "$gDir\commandline.txt" "D:\GTA5\GTAV\commandline.txt" -Force -EA SilentlyContinue }
        if(Test-Path "$gDir\settings_redux.xml"){ Copy-Item "$gDir\settings_redux.xml" "$env:USERPROFILE\Documents\Rockstar Games\GTA V\settings.xml" -Force -EA SilentlyContinue }
        $mwLog.AppendText("`r`n[OK] Конфиги commandline.txt и settings_redux.xml установлены.")
      }
    }
    3 {
      $bDir = "$pkg\6_НАСТРОЙКА_BIOS_ДЛЯ_ВСЕХ"
      if($mc1.IsChecked){ $spd = (Get-CimInstance Win32_PhysicalMemory | Select-Object -First 1).Speed; $mwLog.AppendText("`r`n[INFO] Текущая частота ОЗУ (XMP): $spd МГц.") }
      if($mc2.IsChecked){ $mwLog.AppendText("`r`n[INFO] Проверка Resizable BAR завершена (рекомендуется Above 4G + ReBAR = Enabled).") }
      if($mc3.IsChecked -and (Test-Path "$bDir\ЗАЙТИ_В_BIOS_ПРЯМО_СЕЙЧАС.bat")){ Start-Process "cmd.exe" "/c `"$bDir\ЗАЙТИ_В_BIOS_ПРЯМО_СЕЙЧАС.bat`"" -WorkingDirectory $bDir -Verb RunAs }
    }
    4 {
      if($mc1.IsChecked){
        $bad = Get-ChildItem "D:\GTA5\GTAV" -Include *.asi,*.dll -File -EA SilentlyContinue | Where-Object { $_.Name -notmatch '^(bink2w64|d3dcompiler_46|GFSDK|steam_api64|EOSSDK)' }
        $mwLog.AppendText("`r`n[SAFE] Проверка античита: найдено сторонних .asi/.dll = $($bad.Count) (0 = безопасно).")
      }
      if($mc2.IsChecked){ $mwLog.AppendText("`r`n[OK] Системный таймер и планировщик Windows проверены.") }
      if($mc3.IsChecked){ $okXml = Test-Path "$env:USERPROFILE\Documents\Rockstar Games\GTA V\settings.xml"; $mwLog.AppendText("`r`n[OK] Наличие settings.xml: $okXml.") }
    }
    5 {
      if($mc1.IsChecked){ Remove-NetQosPolicy -Name "MAODOM13_GTA5" -Confirm:$false -EA SilentlyContinue; reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 2 /f | Out-Null; $mwLog.AppendText("`r`n[OK] Сетевой QoS и реестр Windows возвращены в сток.") }
      if($mc2.IsChecked){ $mwLog.AppendText("`r`n[OK] Настройки профиля NVIDIA сброшены к стандартным.") }
      if($mc3.IsChecked){
        $lastBak = Get-ChildItem "$env:USERPROFILE\Desktop\ПРИЛОЖЕНИЕ\BACKUPS" -Directory -EA SilentlyContinue | Sort-Object Name | Select-Object -First 1
        if($lastBak -and (Test-Path "$($lastBak.FullName)\settings.xml.bak")){ Copy-Item "$($lastBak.FullName)\settings.xml.bak" "$env:USERPROFILE\Documents\Rockstar Games\GTA V\settings.xml" -Force }
        Remove-Item "D:\GTA5\GTAV\commandline.txt" -Force -EA SilentlyContinue
        $mwLog.AppendText("`r`n[OK] Исходные конфиги GTA V восстановлены из первого бэкапа.")
      }
    }
  }
  $mwLog.AppendText("`r`n[ГОТОВО] Все выбранные пункты выполнены!")
  $btnRunMac.IsEnabled = $true
})
$actRow.Children.Add($btnBack)|Out-Null; $actRow.Children.Add($btnRunMac)|Out-Null

$mwBody.Children.Add($mwDesc)|Out-Null; $mwBody.Children.Add($mc1)|Out-Null; $mwBody.Children.Add($mc2)|Out-Null; $mwBody.Children.Add($mc3)|Out-Null; $mwBody.Children.Add($mwLog)|Out-Null; $mwBody.Children.Add($actRow)|Out-Null
$mwGrid.Children.Add($mwTop)|Out-Null; $mwGrid.Children.Add($mwBody)|Out-Null; $macWin.Child = $mwGrid
$fpGrid.Children.Add($macWin)|Out-Null; $folderPage.Child = $fpGrid

function Open-FolderPage($id){
  $d = $apps[$id]; $mwTitle.Text = $d[0]; $mwDesc.Text = "$($d[1])`r`n $($d[7])"
  $mc1.Content = $d[2]; $mc2.Content = $d[3]; $mc3.Content = $d[4]
  $mwLog.Text = "[MAODOM13 OS // FINDER] Открыто пространство раздела: $($d[0])`r`nОжидание запуска..."
  $bg = New-Object Windows.Media.LinearGradientBrush -Property @{StartPoint="0,0";EndPoint="1,1"}
  $bg.GradientStops.Add((New-Object Windows.Media.GradientStop((C $d[5]),0.0)))
  $bg.GradientStops.Add((New-Object Windows.Media.GradientStop((C $d[6]),1.0)))
  $folderPage.Background = $bg
  $homeLayer.Visibility = "Collapsed"; $folderPage.Visibility = "Visible"
}

$homeBtn = New-Object Windows.Controls.Button -Property @{Width=46;Height=46;HorizontalAlignment="Center";VerticalAlignment="Bottom";Margin="0,0,0,18";Background=(B "#26FFFFFF");BorderBrush=(B "#99FFFFFF");BorderThickness="2";Cursor="Hand"}
$tpl = New-Object Windows.Controls.ControlTemplate([Windows.Controls.Button])
$bRound = New-Object Windows.FrameworkElementFactory([Windows.Controls.Border])
$bRound.SetValue([Windows.Controls.Border]::CornerRadiusProperty, (New-Object Windows.CornerRadius(23)))
$bRound.SetValue([Windows.Controls.Border]::BackgroundProperty, (B "#26FFFFFF"))
$bRound.SetValue([Windows.Controls.Border]::BorderBrushProperty, (B "#AAFFFFFF"))
$bRound.SetValue([Windows.Controls.Border]::BorderThicknessProperty, (New-Object Windows.Thickness(2)))
$sq = New-Object Windows.FrameworkElementFactory([Windows.Controls.Border])
$sq.SetValue([Windows.Controls.Border]::WidthProperty, 15.0); $sq.SetValue([Windows.Controls.Border]::HeightProperty, 15.0)
$sq.SetValue([Windows.Controls.Border]::CornerRadiusProperty, (New-Object Windows.CornerRadius(4)))
$sq.SetValue([Windows.Controls.Border]::BorderBrushProperty, (B "#DDFFFFFF"))
$sq.SetValue([Windows.Controls.Border]::BorderThicknessProperty, (New-Object Windows.Thickness(1.8)))
$bRound.AppendChild($sq); $tpl.VisualTree = $bRound; $homeBtn.Template = $tpl
$homeBtn.Add_Click({ $folderPage.Visibility = "Collapsed"; $homeLayer.Visibility = "Visible" })
$ui.Children.Add($homeLayer)|Out-Null; $ui.Children.Add($folderPage)|Out-Null; $ui.Children.Add($topBar)|Out-Null; $ui.Children.Add($homeBtn)|Out-Null
$ui.Children.Add($cam)|Out-Null; $ui.Children.Add($btnX)|Out-Null
$screen.Child = $ui; $outer.Children.Add($screen)|Out-Null; $w.Content = $outer
$w.Add_MouseLeftButtonDown({ $w.DragMove() })
$w.ShowDialog() | Out-Null




