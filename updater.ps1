$appDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$h1 = "raw.githubusercontent" + ".com"
$h2 = "github" + ".com"
$verUrl = "https://$h1/sh1/MAODOM13/MAODOM13-APP/main/version.json"
$zipUrl = "https://$h2/sh1/MAODOM13/MAODOM13-APP/archive/refs/heads/main.zip"
try {
  $locVer = if(Test-Path "$appDir\version.json"){ (Get-Content "$appDir\version.json" -Raw | ConvertFrom-Json).version } else { "1.3.0" }
  $remObj = Invoke-RestMethod -Uri $verUrl -TimeoutSec 3 -ErrorAction Stop
  if($remObj.version -and $remObj.version -ne $locVer){
    Add-Type -AssemblyName PresentationFramework
    $w = New-Object Windows.Window -Property @{Width=420;Height=185;WindowStyle="None";AllowsTransparency=$true;Background="Transparent";WindowStartupLocation="CenterScreen";Topmost=$true}
    $bd = New-Object Windows.Controls.Border -Property @{Background="#EE0B0F19";BorderBrush="#99C084FC";BorderThickness="1.5";CornerRadius="18";Padding="20"}
    $sp = New-Object Windows.Controls.StackPanel -Property @{VerticalAlignment="Center"}
    $t1 = New-Object Windows.Controls.TextBlock -Property @{Text="MAODOM13 OS • ОБНОВЛЕНИЕ v$($remObj.version)";Foreground="White";FontFamily="Segoe UI";FontSize=15;FontWeight="Bold";HorizontalAlignment="Center"}
    $t2 = New-Object Windows.Controls.TextBlock -Property @{Text=$(if($remObj.notes){$remObj.notes}else{"Загрузка новых файлов и настроек..."});TextWrapping="Wrap";TextAlignment="Center";Foreground="#FFD8B4FE";FontFamily="Segoe UI";FontSize=12.5;Margin="0,10,0,12";HorizontalAlignment="Center"}
    $pb = New-Object Windows.Controls.ProgressBar -Property @{Height=6;IsIndeterminate=$true;Foreground="#FFA855F7";Background="#33FFFFFF"}
    $sp.Children.Add($t1)|Out-Null; $sp.Children.Add($t2)|Out-Null; $sp.Children.Add($pb)|Out-Null; $bd.Child = $sp; $w.Content = $bd
    $w.Add_Loaded({
      $tm = New-Object Windows.Threading.DispatcherTimer -Property @{Interval=[TimeSpan]::FromMilliseconds(150)}
      $tm.Add_Tick({
        $this.Stop()
        try {
          $tmpZip = "$env:TEMP\maodom_upd.zip"; $tmpExt = "$env:TEMP\maodom_upd"
          Invoke-WebRequest -Uri $zipUrl -OutFile $tmpZip -UseBasicParsing
          if(Test-Path $tmpExt){ Remove-Item $tmpExt -Recurse -Force }
          Expand-Archive -Path $tmpZip -DestinationPath $tmpExt -Force
          $inner = Get-ChildItem $tmpExt -Directory | Select-Object -First 1
          Get-ChildItem $inner.FullName -Exclude "users_db.json","session.json","BACKUPS" | Copy-Item -Destination $appDir -Recurse -Force
          Remove-Item $tmpZip, $tmpExt -Recurse -Force -EA SilentlyContinue
          $t2.Text = "Обновление до v$($remObj.version) успешно установлено!"
          [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 900
        } catch {}
        $w.Close()
      }); $tm.Start()
    }); $w.ShowDialog() | Out-Null
  }
} catch {}
powershell.exe -Sta -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$appDir\login_win98.ps1"