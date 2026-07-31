#!/bin/bash
# ============================================================
#  三角洲行动 · 听声辨位调试助手 — 一键部署到 GitHub
#  使用方法：
#    1. 修改下方 GITHUB_USER 和 REPO_NAME 为你的信息
#    2. 在终端执行：bash deploy.sh
#    3. 按提示输入 GitHub Personal Access Token
# ============================================================

GITHUB_USER="你的用户名"          # ← 改成你的 GitHub 用户名
REPO_NAME="delta-force-audio"    # ← 仓库名，可自定义
COMMIT_MSG="feat: 发布三角洲行动听声辨位调试助手 v1.0"

echo "=========================================="
echo "  🎧 三角洲行动 · 听声辨位调试助手"
echo "  一键部署脚本"
echo "=========================================="
echo ""
echo "目标仓库: https://github.com/${GITHUB_USER}/${REPO_NAME}"
echo ""

# 检查是否已初始化
if [ ! -d ".git" ]; then
  echo "📦 初始化 Git 仓库..."
  git init
  git branch -M main
fi

# 创建 .gitignore
cat > .gitignore << 'EOF'
.DS_Store
Thumbs.db
*.log
node_modules/
.vscode/
.idea/
EOF

# 暂存所有文件
echo "📂 添加文件..."
git add README.md index.html "三角洲行动_听声辨位调试助手.html" .gitignore

# 提交
echo "📝 提交代码..."
git commit -m "${COMMIT_MSG}"

# 添加远程仓库
echo ""
echo "🔐 请输入你的 GitHub Personal Access Token（输入时不可见）："
read -s TOKEN

REMOTE_URL="https://${GITHUB_USER}:${TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

# 尝试创建仓库（需要 gh 或 curl）
echo ""
echo "🌐 创建 GitHub 仓库..."
curl -s -u "${GITHUB_USER}:${TOKEN}" https://api.github.com/user/repos -d "{\"name\":\"${REPO_NAME}\",\"description\":\"三角洲行动·听声辨位调试助手 - 5大测试模块生成专属听觉参数\",\"homepage\":\"\",\"public\":true,\"has_pages\":true}" > /dev/null

# 添加远程并推送
git remote remove origin 2>/dev/null
git remote add origin "${REMOTE_URL}"

echo "🚀 推送到 GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
  echo ""
  echo "✅ 部署成功！"
  echo ""
  echo "📍 仓库地址:  https://github.com/${GITHUB_USER}/${REPO_NAME}"
  echo "🌐 在线访问:  https://${GITHUB_USER}.github.io/${REPO_NAME}/"
  echo ""
  echo "⚙️  别忘了开启 GitHub Pages："
  echo "    Settings → Pages → Source: main → Save"
else
  echo ""
  echo "❌ 推送失败，请检查用户名、Token 权限是否正确"
  echo "   Token 需要勾选 'repo' 权限"
fi