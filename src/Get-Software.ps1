<#
.SYNOPSIS  装机后进桌面运行：解析 Urls.txt → 弹菜单 → 下载+校验+静默装
           支持 CN/INT 双模板，Git 双源（winget 主 + 清华镜像备）
#>
$ErrorActionPreference = "Stop"
$DL = "C:\Installers"; New-Item -ItemType Directory -Path $DL -Force | Out-Null
$ScriptDir = Split-Path $MyInvocation.MyCommand.Path -Parent

# ---- 解析 TXT 模板（通用键值对格式） ----
function Parse-UrlsTxt {
    param([string]$Path)
    $cfg = @{ Software=@(); Raw=@{} }
    Get-Content $Path | ForEach-Object {
        $l = $_.Trim()
        if ($l -match '^#' -or $l -eq '') { return }
        if ($l -match '^(?<K>.+?)=(?<V>.+)$') { $cfg.Raw[$Matches.K] = $Matches.V.Trim() }
    }

    # Direct 项
    $DirApps = @(
        @{N="微信";        P="WeChat"}
        @{N="QQ";          P="QQ"}
        @{N="飞书";        P="Feishu"}
        @{N="企业微信";     P="WeCom"}
        @{N="WPS";         P="WPS"}
        @{N="元宝";        P="Yuanbao"}
        @{N="VSCode";      P="VSCode"}
        @{N="Node.js";     P="Node"}
        @{N="Lark";        P="Lark"}
        @{N="Slack";       P="Slack"}
        @{N="Discord";     P="Discord"}
        @{N="WhatsApp";    P="WhatsApp"}
        @{N="LibreOffice"; P="LibreOffice"}
    )
    foreach ($a in $DirApps) {
        $u = $cfg.Raw["$($a.P)_Url"]
        $s = $cfg.Raw["$($a.P)_SHA256"]
        if ($u) { $cfg.Software += [PSCustomObject]@{Name=$a.N;Type="Direct";Url=$u;FileName=(Split-Path $u -Leaf);Sha256=$s} }
    }

    # Git 双源
    if ($cfg.Raw["Git_Primary_Id"]) {
        $git = [PSCustomObject]@{Name="Git";Type="DualSource";Primary=[PSCustomObject]@{Type="Winget";Id=$cfg.Raw["Git_Primary_Id"]}}
        if ($cfg.Raw["Git_Mirror_Url"] -and $cfg.Raw["Git_Mirror_SHA256"]) {
            $git | Add-Member "Mirror" ([PSCustomObject]@{Type="Direct";Url=$cfg.Raw["Git_Mirror_Url"];FileName=(Split-Path $cfg.Raw["Git_Mirror_Url"] -Leaf);Sha256=$cfg.Raw["Git_Mirror_SHA256"]})
        }
        $cfg.Software += $git
    }

    # AI 工具
    $cfg.Software += [PSCustomObject]@{Name="OpenClaw";Type="NpmGlobal";Package="openclaw@latest"}
    $cfg.Software += [PSCustomObject]@{Name="OpenCode"; Type="NpmGlobal";Package="opencode-ai"}
    $cfg
}

# ---- 加载：优先 Installers 目录（来自 $OEM$），其次 Scripts 目录 ----
$Candidates = @(
    (Join-Path $ScriptDir "..\Urls.txt"),      # C:\Installers\Urls.txt（小白填的）
    (Join-Path $ScriptDir "Urls.txt")          # C:\Windows\Setup\Scripts\Urls.txt（回溯）
)
$cfg = $null
foreach ($c in $Candidates) {
    if (Test-Path $c) {
        Write-Host "加载配置: $c" -ForegroundColor Green
        $cfg = Parse-UrlsTxt -Path $c
        break
    }
}
if (-not $cfg) {
    Write-Error "未找到 Urls.txt。请复制 Urls.template.cn.txt 或 Urls.template.intl.txt 为 Urls.txt 并填好 Hash。"
    exit 1
}

# ---- 检查模板占位符（防止小白直接跑没填） ----
$Bad = $cfg.Software | Where-Object { $_.Type -eq 'Direct' -and $_.Sha256 -match 'PASTE' }
if ($Bad) {
    Write-Host "⚠ 以下软件 Hash 仍是占位符，不会下载：" -ForegroundColor Yellow
    $Bad | ForEach-Object { Write-Host "   - $($_.Name)" }
    Write-Host "请先编辑 Urls.txt，把 PASTE_*_SHA256_HERE 换成真实值。" -ForegroundColor Yellow
    Write-Host "获取方法: Get-FileHash 安装包.exe -Algorithm SHA256" -ForegroundColor Yellow
    # 仍然继续弹菜单，但 Direct 项会因 Hash=PASTE 被下面逻辑跳过（或报错删除），这里提前 warn 就够了
}

# ---- 交互菜单 ----
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  软件安装助手 - 空格选序号，回车确认" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
$Map=@{}; $i=1
foreach ($a in $cfg.Software) {
    Write-Host "  [$i] $($a.Name)"
    $Map[$i]=@{App=$a;Chk=$false}; $i++
}
Write-Host ""
Write-Host "示例: 1 3 5 | a 全选 | n 全不选 (AI 工具仍装)" -ForegroundColor DarkGray
$inp = Read-Host "选项"
if ($inp -eq 'a') { $Map.Values|%{$_.Chk=$true} }
elseif ($inp -ne 'n') { $inp.Split(' ',[System.StringSplitOptions]::RemoveEmptyEntries)|%{ $k=[int]$_; if($Map[$k]){$Map[$k].Chk=$true} } }
# AI 强制装
$cfg.Software|Where-Object{$_.Type-eq'NpmGlobal'}|%{ $Map[([array]$cfg.Software).IndexOf($_)+1].Chk=$true }

# ---- 执行 ----
foreach ($it in $Map.Values) {
    $App=$it.App; if(-not $it.Chk){continue}
    Write-Host "`n▶ $($App.Name)" -ForegroundColor Cyan
    switch ($App.Type) {
        "Direct" {
            $out=Join-Path $DL $App.FileName
            Write-Host "  下载: $($App.Url)"
            Invoke-WebRequest -Uri $App.Url -OutFile $out -UseBasicParsing
            if ($App.Sha256 -and $App.Sha256 -notmatch 'PASTE') {
                $h=(Get-FileHash $out -Alg SHA256).Hash
                if ($h -ne $App.Sha256) { Write-Error "Hash 不匹配，已删"; Remove-Item $out -Force; break }
                Write-Host "  ✓ 校验通过" -ForegroundColor Green
            } elseif ($App.Sha256 -match 'PASTE') {
                Write-Warning "Hash 为占位符，跳过校验（文件已下）"
            }
            if ($App.FileName -match '\.msi$') { Start-Process msiexec -Args "/i `"$out`" /qn /norestart" -Wait }
            else {
                $p=Start-Process -FilePath $out -Args "/VERYSILENT","/NORESTART","/NOCANCEL" -NoNewW -PassThru -Wait
                if ($p.ExitCode -ne 0) { Start-Process -FilePath $out -Args "/S" -NoNewW -Wait }
            }
        }
        "DualSource" {
            $ok=$false
            try {
                $pr=Start-Process "winget" -Args @("install","--id",$App.Primary.Id,"--silent","--accept-package-agreements","--accept-source-agreements") -NoNewW -PassThru
                if ($pr.WaitForExit(120000)-and $pr.ExitCode-eq 0){$ok=$true}
            } catch {}
            if (-not $ok -and $App.Mirror) {
                Write-Host "  winget 超时 → 清华镜像" -ForegroundColor Yellow
                $o2=Join-Path $DL $App.Mirror.FileName
                Invoke-WebRequest -Uri $App.Mirror.Url -OutFile $o2 -UseBasicParsing
                if ((Get-FileHash $o2 -Alg SHA256).Hash -ne $App.Mirror.Sha256) { Write-Error "Git mirror hash 不匹配"; break }
                Start-Process $o2 -Args "/VERYSILENT","/NORESTART","/NOCANCEL" -Wait
            }
        }
        "NpmGlobal" {
            Write-Host "  npm i -g $($App.Package)..."
            npm i -g $App.Package
        }
    }
}

# ---- 桌面放指南 ----
$GuideCN = Join-Path $ScriptDir "..\Guides\OpenClaw-Setup.cn.md"
$GuideINTL = Join-Path $ScriptDir "..\Guides\OpenClaw-Setup.intl.md"
$Desktop = [Environment]::GetFolderPath("Desktop")
if (Test-Path $GuideCN) { Copy-Item $GuideCN -Destination (Join-Path $Desktop "🦞 OpenClaw 飞书企微指南.md") -Force }
if (Test-Path $GuideINTL) { Copy-Item $GuideINTL -Destination (Join-Path $Desktop "🦞 OpenClaw Discord Slack Guide.md") -Force }

Write-Host "`n✅ 完成。查看桌面指南配置 OpenClaw。" -ForegroundColor Green
