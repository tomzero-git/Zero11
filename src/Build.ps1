<#
.SYNOPSIS  Zero11 - Win11 Pro 精简构建脚本 (Builder)
         原版 ISO → 只留专业版 → 离线砍 Appx/功能 → 植入 $OEM$ → 封 ISO
         纯脚本，不含任何二进制。
#>
param(
    [string]$OriginalISOPath = "D:\Win11_Original",
    [string]$MountPath       = "D:\MountDir",
    [string]$TempISOPath     = "D:\TempISO",
    [string]$OutputISOName   = "D:\Win11_Pro_Custom.iso",
    [string]$BuildRoot       = "D:\Win11_Builder"
)

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "请以管理员身份运行！"; exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Stage 1: 原版 → 只留专业版" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$OrigSources = Join-Path $OriginalISOPath "sources"
$Esd = Join-Path $OrigSources "install.esd"
$Wim = Join-Path $OrigSources "install.wim"
$Src = if (Test-Path $Esd) { $Esd } elseif (Test-Path $Wim) { $Wim } else { Write-Error "sources 下无 install.esd/wim"; exit 1 }
Write-Host "源: $Src"

$Pro = Get-WindowsImage -ImagePath $Src | Where-Object { $_.ImageName -match "Professional" } | Select-Object -First 1
if (-not $Pro) { Write-Error "未找到 Professional 分卷"; exit 1 }
Write-Host "专业版索引: $($Pro.ImageIndex)"

if (Test-Path $TempISOPath) { Remove-Item $TempISOPath -Recurse -Force }
New-Item -ItemType Directory -Path $TempISOPath -Force | Out-Null
robocopy $OriginalISOPath $TempISOPath /E /XD "sources" /R:1 /W:1 /NFL /NDL
New-Item -ItemType Directory -Path (Join-Path $TempISOPath "sources") -Force | Out-Null

$TempWim = Join-Path $TempISOPath "sources\install.wim"
Export-WindowsImage -SourceImagePath $Src -SourceIndex $Pro.ImageIndex -DestinationImagePath $TempWim -CheckIntegrity
Write-Host "✓ 专业版已导出"

# --- Stage 2: 离线精简 ---
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Stage 2: 离线精简" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if (-not (Test-Path $MountPath)) { New-Item -ItemType Directory -Path $MountPath -Force | Out-Null }
Mount-WindowsImage -ImagePath $TempWim -Index 1 -Path $MountPath

$Patterns = @(
    "*Copilot*","*Xbox*","*OneDrive*","*Outlook*","*Teams*","*Clipchamp*",
    "*StickyNotes*","*Notes*","*Todo*","*Alarms*","*Mail*","*Calendar*",
    "*People*","*YourPhone*","*QuickAssist*","*FeedbackHub*","*GetHelp*",
    "*GetStarted*","*Maps*","*BingNews*","*BingWeather*","*ZuneMusic*",
    "*ZuneVideo*","*Solitaire*","*Spotify*","*Disney*","*TikTok*",
    "*MixedReality*","*Skype*","*OfficeHub*"
)
$Prov = Get-AppxProvisionedPackage -Path $MountPath
foreach ($p in $Patterns) {
    foreach ($pkg in ($Prov | Where-Object { $_.DisplayName -like $p })) {
        Write-Host "  [-] $($pkg.DisplayName)" -ForegroundColor DarkGray
        Remove-AppxProvisionedPackage -Path $MountPath -PackageName $pkg.PackageName -EA SilentlyContinue
    }
}
Dism /Image:$MountPath /Optimize-ProvisionedAppxPackages >$null 2>&1
Write-Host "✓ Appx 清理完成"

$Feats = @("Hello-Face","Printing-FaxAndScan","Microsoft-Windows-Subsystem-Linux",
           "Microsoft-Hyper-V-All","Windows-MapControl","AppServerClient","Embedded-Mode")
$All = Get-WindowsOptionalFeature -Path $MountPath -Online:$false
foreach ($f in $Feats) {
    $fe = $All | Where-Object { $_.FeatureName -eq $f }
    if ($fe -and $fe.State -eq "Enabled") {
        Write-Host "  [~] $f" -ForegroundColor DarkYellow
        Disable-WindowsOptionalFeature -Path $MountPath -FeatureName $f -Remove -EA SilentlyContinue
    }
}
Write-Host "✓ 可选功能清理完成"

# --- Stage 3: 植入 $OEM$ ---
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Stage 3: 植入 \$OEM$" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$OEM = Join-Path $MountPath "Windows\Setup\Scripts"
New-Item -ItemType Directory -Path $OEM -Force | Out-Null

# Installers 目录：放模板 + 指南 + 运行时脚本
$Inst = Join-Path $MountPath "Installers"
New-Item -ItemType Directory -Path $Inst -Force | Out-Null
Copy-Item "$BuildRoot\src\Get-Software.ps1" -Destination (Join-Path $OEM "Get-Software.ps1") -Force
Copy-Item "$BuildRoot\src\Get-Software.ps1" -Destination (Join-Path $Inst "Get-Software.ps1") -Force

# 两个模板都拷进去，小白自己选一个改名成 Urls.txt
Copy-Item "$BuildRoot\src\Urls.template.cn.txt" -Destination (Join-Path $Inst "Urls.template.cn.txt") -Force
Copy-Item "$BuildRoot\src\Urls.template.intl.txt" -Destination (Join-Path $Inst "Urls.template.intl.txt") -Force

# 默认给国内模板作为 Urls.txt（境内小白为主），同时留 intl 让进阶用户换
Copy-Item "$BuildRoot\src\Urls.template.cn.txt" -Destination (Join-Path $Inst "Urls.txt") -Force

$GuidesTarget = Join-Path $Inst "Guides"
New-Item -ItemType Directory -Path $GuidesTarget -Force | Out-Null
Copy-Item "$BuildRoot\guides\OpenClaw-Setup.cn.md" -Destination (Join-Path $GuidesTarget "OpenClaw-Setup.cn.md") -Force
Copy-Item "$BuildRoot\guides\OpenClaw-Setup.intl.md" -Destination (Join-Path $GuidesTarget "OpenClaw-Setup.intl.md") -Force

# SetupComplete.cmd
@"
@echo off
chcp 65001 >nul
title 软件安装中，请保持网络畅通...
timeout /t 5 /nobreak >nul
powershell -ExecutionPolicy Bypass -NoProfile -Command "& { & 'C:\Windows\Setup\Scripts\Get-Software.ps1' }"
del /F /Q %0
"@ | Out-File (Join-Path $OEM "SetupComplete.cmd") -Encoding ASCII
Write-Host "✓ \$OEM$ 植入完成"

# --- Stage 4: 清理提交 ---
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Stage 4: 清理 + 卸载" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Start-Process "Dism.exe" -ArgumentList "/Image:$MountPath /Cleanup-Image /StartComponentCleanup /ResetBase" -Wait -NoNewWindow
Write-Host "✓ WinSxS 清理完成"
Dismount-WindowsImage -Path $MountPath -Save
Write-Host "✓ WIM 提交完成"

# --- Stage 5: 封 ISO ---
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Stage 5: 封装 ISO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$Oscdimg = "${env:ProgramFiles(x86)}\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe"
if (-not (Test-Path $Oscdimg)) { Write-Error "找不到 oscdimg，装 ADK Deployment Tools"; exit 1 }

$BootData = '2#p0,e,b"{0}"#pEF,e,b"{1}"' -f (Join-Path $TempISOPath "boot\etfsboot.com"), (Join-Path $TempISOPath "efi\microsoft\boot\efisys.bin")
& $Oscdimg -m -o -u2 -udfver102 -bootdata:$BootData -l"WIN11_PRO_CUSTOM" $TempISOPath $OutputISOName

if (Test-Path $OutputISOName) {
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "✓ 构建完成: $OutputISOName" -ForegroundColor Green
    Write-Host "  体积: $([math]::Round((Get-Item $OutputISOName).Length/1GB,2)) GB" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
} else { Write-Error "ISO 封装失败" }

# Remove-Item $TempISOPath -Recurse -Force
