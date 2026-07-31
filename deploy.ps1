# ============================================================
#  三角洲行动 · 听声辨位调试助手 — Windows 一键部署
#  使用方法：
#    1. 修改下方 $GITHUB_USER 和 $REPO_NAME
#    2. 右键此文件 → 用 PowerShell 运行
#    3. 按提示输入 GitHub Token
# ============================================================

$GITHUB_USER = "你的用户名"           # ← 改成你的 GitHub 用户名
$REPO_NAME   = "delta-force-audio"   # ← 仓库名，可自定义
$COMMIT_MSG  = "feat: 发布三角洲行动听声辨位调试助手 v1.0"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  🎧 三角洲行动 · 听声辨位调试助手" -ForegroundColor Cyan
Write-Host "  Windows 一键部署脚本" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "目标仓库: https://github.com/$GITHUB_USER/$REPO_NAME"
Write-Host ""

# 初始化
if (-not (Test-Path ".git")) {
    Write-Host "📦 初始化 Git 仓库..." -ForegroundColor Yellow
    git init
    git branch -M main
}

# .gitignore
@"
.DS_Store
Thumbs.db
*.log
node_modules/
.vscode/
.idea/
"@ | Out-File -FilePath ".gitignore" -Encoding UTF8

# 暂存 + 提交
Write-Host "📂 添加文件..." -ForegroundColor Yellow
git add README.md index.html "三角洲行动_听声辨位调试助手.html" .gitignore

Write-Host "📝 提交代码..." -ForegroundColor Yellow
git commit -m "$COMMIT_MSG"

# 获取 Token
Write-Host ""
Write-Host "🔐 请输入你的 GitHub Personal Access Token：" -ForegroundColor Magenta
$TOKEN = Read-Host -MaskInput

$REMOTE_URL = "https://${GITHUB_USER}:${TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

# 创建仓库
Write-Host ""
Write-Host "🌐 创建 GitHub 仓库..." -ForegroundColor Yellow
$body = @{
    name        = $REPO_NAME
    description = "三角洲行动·听声辨位调试助手"
    public      = $true
    has_pages   = $true
} | ConvertTo-Json

$headers = @{
    Authorization = "token $TOKEN"
    ContentType   = "application/json"
}

try {
    Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method Post -Headers $headers -Body $body
} catch {
    Write-Host "⚠️ 仓库可能已存在，继续推送..." -ForegroundColor Yellow
}

# 推送
git remote remove origin 2>$null
git remote add origin $REMOTE_URL

Write-Host "🚀 推送到 GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ 部署成功！" -ForegroundColor Green
    Write-Host ""
    Write-Host "📍 仓库地址:  https://github.com/$GITHUB_USER/$REPO_NAME"
    Write-Host "🌐 在线访问:  https://$GITHUB_USER.github.io/$REPO_NAME/"
    Write-Host ""
    Write-Host "⚙️  开启 GitHub Pages：" -ForegroundColor Cyan
    Write-Host "   Settings → Pages → Source: main → Save"
} else {
    Write-Host ""
    Write-Host "❌ 推送失败，请检查用户名和 Token 权限" -ForegroundColor Red
}