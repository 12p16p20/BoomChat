# webget.ps1 — установка и обновление BoomChat
# Использование:  webget boomchat
# Или:            iwr https://ВАШ_ХОСТ/webget.ps1 | iex

$ErrorActionPreference = "Stop"

function Get-BoomChat {
    param([string]$SourceUrl = "https://ВАШ_ХОСТ/boomchat/index.html")

    $InstallDir = "$env:LOCALAPPDATA\BoomChat"
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    $Dest = Join-Path $InstallDir "index.html"

    Write-Host "⬇ Загрузка BoomChat..." -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri $SourceUrl -OutFile $Dest -UseBasicParsing
    } catch {
        Write-Host "❌ Не удалось скачать из $SourceUrl" -ForegroundColor Red
        Write-Host "   Скачай index.html вручную и положи в $InstallDir" -ForegroundColor Yellow
        return
    }
    Write-Host "✅ Скачано: $Dest" -ForegroundColor Green

    # Поиск браузера
    $Browsers = @(
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
    )
    $Browser = $Browsers | Where-Object { Test-Path $_ } | Select-Object -First 1
    if(-not $Browser){
        Write-Host "❌ Нужен Edge или Chrome" -ForegroundColor Red; return
    }

    # Ярлык на рабочем столе
    $FileUrl = "file:///" + ($Dest -replace '\\','/')
    $Wsh = New-Object -ComObject WScript.Shell
    $Shortcut = $Wsh.CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\BoomChat.lnk")
    $Shortcut.TargetPath = $Browser
    $Shortcut.Arguments = "--app=`"$FileUrl`" --user-data-dir=`"$InstallDir\profile`" --window-size=1200,800"
    $Shortcut.WorkingDirectory = $InstallDir
    $Shortcut.IconLocation = "$Browser,0"
    $Shortcut.Description = "BoomChat — синхронизированный мессенджер"
    $Shortcut.Save()

    # Ярлык в меню Пуск
    $StartDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $Shortcut2 = $Wsh.CreateShortcut("$StartDir\BoomChat.lnk")
    $Shortcut2.TargetPath = $Browser
    $Shortcut2.Arguments = "--app=`"$FileUrl`" --user-data-dir=`"$InstallDir\profile`" --window-size=1200,800"
    $Shortcut2.WorkingDirectory = $InstallDir
    $Shortcut2.IconLocation = "$Browser,0"
    $Shortcut2.Save()

    # Скрипт удаления
    $Uninstall = @"
Remove-Item "$([Environment]::GetFolderPath('Desktop'))\BoomChat.lnk" -Force -EA SilentlyContinue
Remove-Item "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\BoomChat.lnk" -Force -EA SilentlyContinue
Remove-Item "$InstallDir" -Recurse -Force -EA SilentlyContinue
Write-Host 'BoomChat удалён.' -ForegroundColor Green
"@
    Set-Content "$InstallDir\Uninstall.ps1" $Uninstall -Encoding UTF8

    Write-Host ""
    Write-Host "✅ Установлено: $InstallDir" -ForegroundColor Green
    Write-Host "✅ Ярлык 'BoomChat' на рабочем столе и в меню Пуск" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Запуск..." -ForegroundColor Cyan
    Start-Process $Browser -ArgumentList "--app=`"$FileUrl`" --user-data-dir=`"$InstallDir\profile`" --window-size=1200,800"
}

# Алиас webget
Set-Alias -Name webget -Value Get-BoomChat -Scope Global -Force

# Если вызван с аргументом boomchat — сразу устанавливаем
if($args -contains 'boomchat'){
    Get-BoomChat
} else {
    Write-Host "BoomChat установщик" -ForegroundColor Magenta
    Write-Host "  webget boomchat — установить/обновить" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Запускаю установку..." -ForegroundColor Cyan
    Get-BoomChat
}
