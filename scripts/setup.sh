#!/bin/bash
set -euo pipefail

die() { printf '错误：%s\n' "$*" >&2; exit 1; }
[[ "$(uname -s)" == Darwin ]] || die "此安装脚本需要 macOS。"
[[ $# -le 1 ]] || die "用法：setup.sh [--check | /绝对/工作区路径]"
workspace="${1:-$HOME/Documents/Academic-Workspace}"
skill="$(cd "$(dirname "$0")/.." && pwd)"
scratch=
staging=
trap '[[ -z "$scratch" ]] || rm -rf -- "$scratch"; [[ -z "$staging" ]] || rm -rf -- "$staging"' EXIT

find_tex() {
  local from_path
  from_path="$(command -v kpsewhich || true)"
  if [[ -x /Library/TeX/texbin/kpsewhich ]]; then
    texbin=/Library/TeX/texbin
  elif [[ -n "$from_path" && -x "$from_path" ]]; then
    texbin="$(cd "$(dirname "$from_path")" && pwd)"
  else
    texbin=
  fi
}

find_tex
code_cli="$(command -v code || true)"
if [[ -z "$code_cli" ]]; then
  for app in "/Applications/Visual Studio Code.app" "$HOME/Applications/Visual Studio Code.app"; do
    candidate="$app/Contents/Resources/app/bin/code"
    if [[ -x "$candidate" ]]; then code_cli="$candidate"; break; fi
  done
fi
printf 'TeX 路径：%s\nVS Code CLI：%s\n' "${texbin:-未找到}" "${code_cli:-未找到}"
for app in /Applications/TeX/TeXShop.app /Applications/Texifier.app; do
  if [[ -d "$app" ]]; then printf '已安装：%s\n' "$app"; fi
done
if command -v gh >/dev/null; then gh --version | sed -n '1p'; fi

packages=()
check_packages() {
  packages=()
  local pair
  for pair in ctexart.cls:collection-langchinese FandolSong-Regular.otf:fandol \
    booktabs.sty:booktabs siunitx.sty:siunitx graphicx.sty:graphics \
    mathtools.sty:mathtools amssymb.sty:amsfonts hyperref.sty:hyperref \
    geometry.sty:geometry biblatex.sty:biblatex fontspec.sty:fontspec \
    tikz.sty:pgf standalone.cls:standalone; do
    if ! "$texbin/kpsewhich" "${pair%%:*}" >/dev/null; then packages+=("${pair#*:}"); fi
  done
  [[ -x "$texbin/latexmk" ]] || packages+=(latexmk)
  [[ -x "$texbin/biber" ]] || packages+=(biber)
  [[ -x "$texbin/xelatex" ]] || packages+=(collection-xetex)
  [[ -x "$texbin/pdflatex" ]] || packages+=(collection-latex)
  if [[ ${#packages[@]} -gt 0 ]]; then printf '缺少组件：%s\n' "${packages[*]}"; fi
  return 0
}

if [[ "$workspace" == --check ]]; then
  if [[ -n "$texbin" ]]; then check_packages; fi
  if [[ -n "$code_cli" ]]; then
    extensions="$("$code_cli" --list-extensions)"
    if printf '%s\n' "$extensions" | grep -Fxiq james-yu.latex-workshop; then
      printf 'LaTeX Workshop 已安装。\n'
    else
      printf 'LaTeX Workshop 未安装。\n'
    fi
  fi
  exit 0
fi
[[ "$workspace" == /* && "$workspace" != / && "$workspace" != */ ]] || die "请提供不带末尾斜线的绝对工作区路径。"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/mac-latex-setup.XXXXXXXX")"
if [[ -z "$texbin" ]]; then
  [[ -t 0 ]] || die "全新安装需要管理员授权，请在 Mac 的终端运行此脚本。"
  printf '正在下载完整 MacTeX 安装包，可能需要几分钟。\n'
  /usr/bin/curl --fail --location --proto '=https' --proto-redir '=https' --retry 2 \
    --output "$scratch/MacTeX.pkg" 'https://mirror.ctan.org/systems/mac/mactex/MacTeX.pkg'
  /usr/sbin/pkgutil --check-signature "$scratch/MacTeX.pkg"
  /usr/sbin/spctl --assess --type install --verbose "$scratch/MacTeX.pkg"
  sudo /usr/sbin/installer -pkg "$scratch/MacTeX.pkg" -target /
  find_tex
  [[ -n "$texbin" ]] || die "安装后仍未找到 TeX。"
fi

export PATH="$texbin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
check_packages
if [[ ${#packages[@]} -gt 0 ]]; then
  [[ -x "$texbin/tlmgr" ]] || die "当前 TeX 缺少 tlmgr，无法补齐组件。"
  texroot="$("$texbin/kpsewhich" -var-value=TEXMFROOT)"
  if [[ -w "$texroot/tlpkg" && -w "$texroot/texmf-dist" ]]; then
    "$texbin/tlmgr" install "${packages[@]}"
  else
    [[ -t 0 ]] || die "补装 TeX 组件需要管理员授权，请在终端运行。"
    sudo "$texbin/tlmgr" install "${packages[@]}"
  fi
  check_packages
  [[ ${#packages[@]} -eq 0 ]] || die "组件仍有缺失，请检查 tlmgr 的输出。"
fi

if [[ -z "$code_cli" ]]; then
  printf '正在从 Microsoft 下载 VS Code。\n'
  /usr/bin/curl --fail --location --proto '=https' --proto-redir '=https' --retry 2 \
    --output "$scratch/vscode.zip" 'https://update.code.visualstudio.com/latest/darwin-universal/stable'
  /usr/bin/ditto -x -k "$scratch/vscode.zip" "$scratch/vscode"
  downloaded_app="$scratch/vscode/Visual Studio Code.app"
  /usr/bin/codesign --verify --deep --strict -R='anchor apple generic and certificate leaf[subject.OU] = "UBF8T346G9" and identifier "com.microsoft.VSCode"' "$downloaded_app"
  /usr/sbin/spctl --assess --type execute "$downloaded_app"
  app="$HOME/Applications/Visual Studio Code.app"
  if [[ ! -e "$app" && ! -L "$app" ]]; then
    mkdir -p "$HOME/Applications"
    /bin/mv -n "$downloaded_app" "$app"
  fi
  code_cli="$app/Contents/Resources/app/bin/code"
  [[ -x "$code_cli" ]] || die "无法使用新安装的 VS Code。"
fi

extensions="$("$code_cli" --list-extensions)"
if ! printf '%s\n' "$extensions" | grep -Fxiq james-yu.latex-workshop; then
  "$code_cli" --install-extension James-Yu.latex-workshop
fi

verify_and_build() (
  cd "$1"
  mkdir -p build
  "$texbin/pdflatex" -halt-on-error -output-directory=build figures/group-means.tex >build/figure-build.txt
  cmp -s build/group-means.pdf figures/group-means.pdf || cp build/group-means.pdf figures/group-means.pdf
  "$texbin/latexmk" -xelatex -synctex=1 -interaction=nonstopmode -halt-on-error \
    -file-line-error -outdir=build main.tex
  [[ -s build/main.pdf && -s build/main.bbl ]] || die "PDF 或 Biber 输出缺失。"
  if grep -Eq 'Missing character:|undefined references|undefined citations' build/main.log; then
    die "编译日志记录了缺字或未解析的引用。"
  fi
)

if [[ -e "$workspace" || -L "$workspace" ]]; then
  printf '工作区已存在，保留原文件。用临时副本验证编译。\n'
  mkdir "$scratch/test"
  cp -R "$skill/assets/template/." "$scratch/test/"
  verify_and_build "$scratch/test/examples/zh"
  verify_and_build "$scratch/test/examples/en"
else
  parent="$(dirname "$workspace")"
  mkdir -p "$parent"
  staging="$(mktemp -d "$parent/.mac-latex-setup.XXXXXXXX")"
  cp -R "$skill/assets/template/." "$staging/"
  TEX_SETUP_BIN="$texbin" /usr/bin/perl -MJSON::PP -0777 -i -pe \
    'my $path = encode_json($ENV{TEX_SETUP_BIN}); $path = substr($path, 1, -1); s/__TEXBIN__/$path/g' \
    "$staging/.vscode/settings.json"
  # Build in place after publishing so SyncTeX records the final source paths.
  [[ ! -e "$workspace" && ! -L "$workspace" ]] || die "目标目录已出现，保留其内容。"
  /usr/bin/perl -e 'rename($ARGV[0], $ARGV[1]) or die "rename: $!"' "$staging" "$workspace"
  staging=
  verify_and_build "$workspace/examples/zh"
  verify_and_build "$workspace/examples/en"
  printf '中文示例：%s/examples/zh/build/main.pdf\n英文示例：%s/examples/en/build/main.pdf\n' "$workspace" "$workspace"
fi
printf '验证完成。请在 VS Code 打开 %s 并使用 LaTeX Workshop 右侧预览。\n' "$workspace"
