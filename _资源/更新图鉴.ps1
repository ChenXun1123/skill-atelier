<#
  更新图鉴.ps1 —— Skill Atelier 维护脚本
  用法：右键 → 使用 PowerShell 运行；或在本目录执行：
    PowerShell -NoProfile -ExecutionPolicy Bypass -File .\更新图鉴.ps1
  作用：
    1. 读取 catalog.json，按实际技能文件重算分类计数与日期；
    2. 检查每个技能入口文件（SKILL.md）是否还在；
    3. 把目录数据写回 index.html（DATA-START / DATA-END 之间）。
  注意：请保持本文件为 UTF-8 with BOM，避免 Windows PowerShell 5.1 中文乱码。
#>

[CmdletBinding()]
param(
    [switch]$NoStrict
)

$ErrorActionPreference = 'Stop'

# ---- 路径（相对本脚本所在 _资源 目录） ----
$assetsDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir    = Split-Path -Parent $assetsDir
$catalogPath = Join-Path $rootDir 'catalog.json'
$indexPath   = Join-Path $rootDir 'index.html'

Write-Host ''
Write-Host '  SKILL ATELIER · 更新图鉴' -ForegroundColor DarkBlue
Write-Host '  ---------------------------------------------' -ForegroundColor DarkGray

if (-not (Test-Path -LiteralPath $catalogPath)) {
    Write-Host "  [x] 找不到 catalog.json：$catalogPath" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path -LiteralPath $indexPath)) {
    Write-Host "  [x] 找不到 index.html：$indexPath" -ForegroundColor Red
    exit 1
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$utf8Bom   = New-Object System.Text.UTF8Encoding($true)

# ---- 读取 catalog ----
$raw = [System.IO.File]::ReadAllText($catalogPath, [System.Text.Encoding]::UTF8)
$catalog = $raw | ConvertFrom-Json

$skills = @($catalog.skills)
$collections = @($catalog.collections)

# ---- 校验技能入口并重算计数 ----
$missing = New-Object System.Collections.Generic.List[string]
$actualCounts = @{}

foreach ($skill in $skills) {
    if ($skill.entry) {
        # catalog 中 entry 是相对库根目录的完整入口路径（如 "01 学术研究/nature-reader/SKILL.md"）
        $entryPath = Join-Path $rootDir ([string]$skill.entry)
    } else {
        $entryPath = Join-Path (Join-Path $rootDir ([string]$skill.path)) 'SKILL.md'
    }
    if (-not (Test-Path -LiteralPath $entryPath)) {
        $missing.Add("$($skill.id) → $entryPath")
    }
    $cid = [string]$skill.collection
    if (-not $actualCounts.ContainsKey($cid)) { $actualCounts[$cid] = 0 }
    $actualCounts[$cid]++
}

foreach ($c in $collections) {
    $cid = [string]$c.id
    $n = if ($actualCounts.ContainsKey($cid)) { [int]$actualCounts[$cid] } else { 0 }
    $c.count = $n
}

$catalog.updated = (Get-Date).ToString('yyyy-MM-dd')
# 开源版：不写入本机绝对路径（root 由使用者在 catalog.json 中自行决定）

# ---- 发现未登记到 catalog 的技能文件夹 ----
$registered = @{}
foreach ($s in $skills) { $registered[[string]$s.id] = $true }
$unregistered = New-Object System.Collections.Generic.List[string]
foreach ($c in $collections) {
    $catDir = Join-Path $rootDir ([string]$c.dir)
    if (Test-Path -LiteralPath $catDir) {
        foreach ($d in Get-ChildItem -LiteralPath $catDir -Directory) {
            $skillMd = Join-Path $d.FullName 'SKILL.md'
            if ((Test-Path -LiteralPath $skillMd) -and -not $registered.ContainsKey($d.Name)) {
                $unregistered.Add("$($c.dir)/$($d.Name)")
            }
        }
    }
}

# ---- 写回 catalog.json ----
$jsonOut = $catalog | ConvertTo-Json -Depth 12
[System.IO.File]::WriteAllText($catalogPath, $jsonOut, $utf8NoBom)

# ---- 注入 index.html ----
$html = [System.IO.File]::ReadAllText($indexPath, [System.Text.Encoding]::UTF8)
$pattern = '(?s)/\*DATA-START\*/.*?/\*DATA-END\*/'
if (-not [regex]::IsMatch($html, $pattern)) {
    Write-Host '  [x] index.html 中找不到 /*DATA-START*/ … /*DATA-END*/ 标记。' -ForegroundColor Red
    Write-Host '      请确认 index.html 未被改写，或手动恢复这两个标记。' -ForegroundColor DarkGray
    exit 1
}

# 让嵌入 JSON 更安全：转义 < 和 U+2028/U+2029（JSON 本身不转义 <）
$embed = $jsonOut
$embed = $embed.Replace('<', '\u003c').Replace('>', '\u003e')
$embed = $embed.Replace([string][char]0x2028, '\u2028').Replace([string][char]0x2029, '\u2029')

$replacement = "/*DATA-START*/`nconst LIBRARY = $embed;`n/*DATA-END*/"
$evaluator = [System.Text.RegularExpressions.MatchEvaluator]{
    param($m)
    return $replacement
}
$htmlNew = [regex]::Replace($html, $pattern, $evaluator)
[System.IO.File]::WriteAllText($indexPath, $htmlNew, $utf8NoBom)

# ---- 文件夹图标（开源版已移除：desktop.ini 仅适用于 Windows 本地，且会写入绝对路径） ----

# ---- 结果 ----
Write-Host ''
Write-Host "  技能总数：$($skills.Count)" -ForegroundColor Green
foreach ($c in $collections) {
    Write-Host ("  {0} {1} · {2} 件" -f $c.no, $c.name, $c.count) -ForegroundColor DarkGray
}
Write-Host "  日期：$($catalog.updated)" -ForegroundColor DarkGray

if ($missing.Count -gt 0) {
    Write-Host ''
    Write-Host '  [!] 以下技能入口缺失：' -ForegroundColor Yellow
    foreach ($m in $missing) { Write-Host "      · $m" -ForegroundColor Yellow }
    if (-not $NoStrict) {
        Write-Host '  已写入索引，但请先补齐缺失文件。' -ForegroundColor Yellow
        exit 2
    }
}

if ($unregistered.Count -gt 0) {
    Write-Host ''
    Write-Host '  [!] 发现未登记进 catalog.json 的技能文件夹（已跳过，不会出现在图鉴里）：' -ForegroundColor Yellow
    foreach ($m in $unregistered) { Write-Host "      · $m" -ForegroundColor Yellow }
    Write-Host '      请在 catalog.json 的 skills 中补一条（可复制同系列的条目再改），再运行本脚本。' -ForegroundColor DarkGray
}

Write-Host ''
Write-Host '  完成。双击 index.html 打开图鉴，或刷新浏览器。' -ForegroundColor Green
Write-Host ''
