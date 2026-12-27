param(
    [switch]$NoLaunch,
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$distDir   = Join-Path $scriptDir "dist"
$installDir = Join-Path $env:LOCALAPPDATA "LGMP"
$exeTarget  = Join-Path $installDir "LGMP.exe"

if (-not $SkipBuild -or -not (Test-Path (Join-Path $distDir "LGMP.exe"))) {
    Write-Host "正在构建最新发布包 (dotnet publish -c Release)..."
    dotnet publish (Join-Path $scriptDir "LGMP.csproj") -c Release -o $distDir
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet publish 构建失败 (exit code $LASTEXITCODE)"
    }
}

# 关闭正在运行的 LGMP 进程以免文件占用
Get-Process -Name "LGMP" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

# 同步安装目录
New-Item -ItemType Directory -Path $installDir -Force | Out-Null
Get-ChildItem -Path $distDir -Force | ForEach-Object {
    $dest = Join-Path $installDir $_.Name
    if ($_.PSIsContainer) {
        if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
        Copy-Item $_.FullName -Destination $dest -Recurse -Force
    } else {
        Copy-Item $_.FullName -Destination $dest -Force
    }
}

# 生成干净的卸载脚本（供 Windows「设置 -> 应用」一键卸载）
$uninstallPs1 = Join-Path $installDir "uninstall.ps1"
$uninstallCode = @'
$ErrorActionPreference = "SilentlyContinue"
Get-Process -Name "LGMP" | Stop-Process -Force
Start-Sleep -Milliseconds 400

$desktopLnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "LGMP.lnk"
$startLnk   = Join-Path ([Environment]::GetFolderPath("Programs")) "LGMP.lnk"
if (Test-Path $desktopLnk) { Remove-Item $desktopLnk -Force }
if (Test-Path $startLnk)   { Remove-Item $startLnk -Force }

Remove-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\LGMP" -Recurse -Force

$installDir = Join-Path $env:LOCALAPPDATA "LGMP"
Start-Process -FilePath "cmd.exe" -ArgumentList "/c ping 127.0.0.1 -n 2 >nul & rmdir /s /q `"$installDir`"" -WindowStyle Hidden
'@
Set-Content -Path $uninstallPs1 -Value $uninstallCode -Encoding UTF8

# 创建桌面与开始菜单快捷方式
$wsh = New-Object -ComObject WScript.Shell
$shortcuts = @(
    (Join-Path ([Environment]::GetFolderPath("Desktop"))  "LGMP.lnk"),
    (Join-Path ([Environment]::GetFolderPath("Programs")) "LGMP.lnk")
)
foreach ($lnkPath in $shortcuts) {
    $sc = $wsh.CreateShortcut($lnkPath)
    $sc.TargetPath       = $exeTarget
    $sc.WorkingDirectory = $installDir
    $sc.IconLocation     = "$exeTarget,0"
    $sc.Description      = "LGMP 液态玻璃音乐播放器"
    $sc.Save()
}

# 写入 Windows 用户级卸载注册表项（无需管理员权限）
$sizeKB = [int][Math]::Ceiling(((Get-ChildItem $distDir -Recurse -File | Measure-Object Length -Sum).Sum) / 1KB)
$regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\LGMP"
New-Item -Path $regPath -Force | Out-Null
New-ItemProperty -Path $regPath -Name "DisplayName"          -Value "LGMP 液态玻璃音乐播放器" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "DisplayVersion"       -Value "2.0.0" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "Publisher"            -Value "LGMP" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "InstallLocation"      -Value $installDir -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "DisplayIcon"          -Value "$exeTarget,0" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "EstimatedSize"        -Value $sizeKB -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $regPath -Name "NoModify"             -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $regPath -Name "NoRepair"             -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $regPath -Name "InstallDate"          -Value (Get-Date -Format "yyyyMMdd") -PropertyType String -Force | Out-Null
$uninstCmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$uninstallPs1`""
New-ItemProperty -Path $regPath -Name "UninstallString"      -Value $uninstCmd -PropertyType String -Force | Out-Null
New-ItemProperty -Path $regPath -Name "QuietUninstallString" -Value $uninstCmd -PropertyType String -Force | Out-Null

Write-Host "LGMP 已安装完成：$exeTarget ($sizeKB KB)"
Write-Host "桌面快捷方式：$($shortcuts[0])"
Write-Host "开始菜单快捷方式：$($shortcuts[1])"

if (-not $NoLaunch) {
    Start-Process -FilePath $exeTarget -WorkingDirectory $installDir
    Write-Host "已启动 LGMP 桌面端。"
}
