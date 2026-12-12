#!/bin/sh
# ============================================================
#  PhotoDrop 启动器 —— 一个脚本，安卓 / 苹果 通用
#  作用：唤起系统浏览器打开「前置摄像头拍摄页」，拍完自动上传到你的 GitHub 仓库
#  用法：
#     sh capture.sh              打开拍摄页（前置摄像头，3 秒后自动拍）
#     sh capture.sh gallery      打开相册页
#     sh capture.sh <网址>        打开任意网址
#  适用：Android(Termux)、iOS(a-Shell / iSH)、macOS、Linux
# ============================================================
set -u

# ▼▼▼ 只需要改这一行：换成你自己的 GitHub Pages 地址 ▼▼▼
BASE_URL="${PHOTODROP_URL:-https://YOUR_GITHUB_USERNAME.github.io/photodrop}"
# ▲▲▲ 形如 https://zhangsan.github.io/photodrop ，结尾不要带斜杠 ▲▲▲

TARGET="capture"
URL=""

usage() {
  cat <<'EOF'
PhotoDrop 启动器

  sh capture.sh              打开拍摄页（前置摄像头）
  sh capture.sh gallery      打开相册页
  sh capture.sh <网址>        打开指定网址
  PHOTODROP_URL=<网址> sh capture.sh   临时指定站点地址
  sh capture.sh -h           显示这段帮助
EOF
}

# ---------- 参数 ----------
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)          usage; exit 0 ;;
    -g|--gallery|gallery|album) TARGET="gallery"; shift ;;
    -c|--capture|capture|camera|shoot) TARGET="capture"; shift ;;
    -u|--url)           shift; URL="${1:-}"; [ $# -gt 0 ] && shift ;;
    http://*|https://*) URL="$1"; shift ;;
    *) echo "未知参数：$1"; echo; usage; exit 2 ;;
  esac
done

# ---------- 组装网址 ----------
if [ -z "$URL" ]; then
  base="${BASE_URL%/}"
  if [ "$TARGET" = "gallery" ]; then
    URL="$base/#/"
  else
    URL="$base/#/capture"
  fi
fi

case "$URL" in
  *YOUR_GITHUB_USERNAME*)
    echo "⚠️  还没填你自己的网址。"
    echo "   用编辑器打开这个脚本，把 BASE_URL 那一行改成你的 GitHub Pages 地址，"
    echo "   或者运行时加参数：PHOTODROP_URL=https://你的用户名.github.io/仓库名 sh capture.sh"
    exit 1
    ;;
esac

# ---------- 唤起浏览器 ----------
# 某些系统的 xdg-open 会一直挂着不返回，带超时执行，避免脚本卡死
run_quiet() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 6 "$@" >/dev/null 2>&1
  else
    "$@" >/dev/null 2>&1
  fi
}

open_url() {
  u="$1"

  # Android · Termux（推荐，需 pkg install termux-tools）
  if command -v termux-open-url >/dev/null 2>&1; then
    run_quiet termux-open-url "$u" && return 0
  fi

  # Android · 通用 am 命令
  if [ -n "${PREFIX:-}" ] && [ -x "${PREFIX}/bin/am" ]; then
    run_quiet "${PREFIX}/bin/am" start -a android.intent.action.VIEW -d "$u" && return 0
  fi
  if command -v am >/dev/null 2>&1; then
    run_quiet am start -a android.intent.action.VIEW -d "$u" && return 0
  fi

  # iOS（a-Shell / iSH）与 macOS
  if command -v open >/dev/null 2>&1; then
    run_quiet open "$u" && return 0
  fi

  # Linux 桌面
  if command -v xdg-open >/dev/null 2>&1; then
    run_quiet xdg-open "$u" && return 0
  fi

  return 1
}

copy_clip() {
  if command -v termux-clipboard-set >/dev/null 2>&1; then
    printf '%s' "$1" | termux-clipboard-set >/dev/null 2>&1 && return 0
  fi
  if command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$1" | pbcopy >/dev/null 2>&1 && return 0
  fi
  return 1
}

echo "PhotoDrop  →  $URL"

if copy_clip "$URL"; then
  echo "📋 网址已复制到剪贴板。"
fi

if open_url "$URL"; then
  echo "✅ 已在浏览器中打开。"
  echo "   页面会请求相机权限，选「允许」；随后倒数 3 秒自动拍摄并上传。"
else
  echo "⚠️  没能自动唤起浏览器，请手动打开下面这行网址："
  echo
  echo "    $URL"
  echo
  if [ "$(uname -s 2>/dev/null)" = "Darwin" ]; then
    echo "   iOS 需要 a-Shell 或 iSH 才能运行 sh 脚本（App Store 搜 a-Shell）。"
  fi
fi

exit 0