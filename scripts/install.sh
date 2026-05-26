#!/usr/bin/env bash
# ==============================================================================
# DevEnv Setup Master — 一键部署脚本
# 用途：初始化 ~/.devtools/ 目录结构，安装系统依赖，配置基础环境
# 适用：macOS / Linux (Debian/Ubuntu, Fedora, Arch)
# ==============================================================================

set -euo pipefail

# --- 彩色输出 ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }
step()  { echo -e "\n${CYAN}============================================================${NC}"; }

# --- 系统检测 ---
detect_os() {
    case "$(uname -s)" in
        Darwin)  OS="macos" ;;
        Linux)   OS="linux" ;;
        MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
        *)       error "不支持的操作系统: $(uname -s)"; exit 1 ;;
    esac
    ARCH=$(uname -m)
    info "检测到系统: ${OS} / ${ARCH}"
}

detect_shell() {
    SHELL_NAME=$(basename "$SHELL")
    case "$SHELL_NAME" in
        zsh)  SHELL_RC="$HOME/.zshrc" ;;
        bash)
            if [[ "$OS" == "macos" ]]; then
                SHELL_RC="$HOME/.bash_profile"
            else
                SHELL_RC="$HOME/.bashrc"
            fi
            ;;
        *)    SHELL_RC="$HOME/.profile" ;;
    esac
    info "Shell: ${SHELL_NAME}, 配置文件: ${SHELL_RC}"
}

detect_pkg_manager() {
    if [[ "$OS" == "macos" ]]; then
        if command -v brew &>/dev/null; then
            PKG_MANAGER="brew"
        else
            warn "Homebrew 未安装，将尝试安装"
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            PKG_MANAGER="brew"
        fi
    elif [[ "$OS" == "linux" ]]; then
        if command -v apt &>/dev/null; then
            PKG_MANAGER="apt"
        elif command -v dnf &>/dev/null; then
            PKG_MANAGER="dnf"
        elif command -v pacman &>/dev/null; then
            PKG_MANAGER="pacman"
        elif command -v yum &>/dev/null; then
            PKG_MANAGER="yum"
        else
            error "未检测到支持的包管理器"
            exit 1
        fi
    fi
    info "包管理器: ${PKG_MANAGER}"
}

# --- 目录结构 ---
create_directory_structure() {
    info "创建 ~/.devtools/ 目录结构..."
    mkdir -p "$HOME/.devtools"/{python,java,nodejs,cpp,rust,go,ruby,php}
    ok "目录结构创建完成"
}

# --- 系统依赖 ---
install_system_deps() {
    step "安装系统级依赖"
    info "安装 curl, git, build-essential ..."

    case "$PKG_MANAGER" in
        brew)
            brew install curl git || true
            ;;
        apt)
            sudo apt update -qq
            sudo apt install -y -qq curl git build-essential libssl-dev \
                zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev \
                libncursesw5-dev xz-utils tk-dev libffi-dev liblzma-dev
            ;;
        dnf)
            sudo dnf install -y curl git make gcc zlib-devel bzip2-devel \
                readline-devel sqlite-devel openssl-devel tk-devel libffi-devel xz-devel
            ;;
        pacman)
            sudo pacman -S --needed --noconfirm curl git base-devel openssl zlib xz tk
            ;;
        *)
            warn "未知包管理器，跳过系统依赖安装"
            ;;
    esac
    ok "系统依赖安装完成"
}

# --- 环境变量骨架 ---
setup_env_skeleton() {
    step "配置环境变量骨架"

    local MARKER="# >>> DevEnv Setup Master: base >>>"

    if grep -qF "$MARKER" "$SHELL_RC" 2>/dev/null; then
        info "环境变量骨架已存在，跳过"
        return
    fi

    cat >> "$SHELL_RC" << 'ENVEOF'

# >>> DevEnv Setup Master: base >>>
export DEVTOOLS_ROOT="$HOME/.devtools"
export PATH="$DEVTOOLS_ROOT/bin:$PATH"
# <<< DevEnv Setup Master: base <<<
ENVEOF

    ok "环境变量骨架已写入 ${SHELL_RC}"
}

# --- 国内镜像检测 ---
detect_region() {
    step "检测网络环境"
    # 简单启发式：检查时区
    if [[ "$(date +%Z)" == "CST" ]] || [[ -f /etc/localtime ]] && grep -q "Asia/Shanghai" /etc/localtime 2>/dev/null; then
        USE_MIRRORS=true
        info "检测到中国大陆网络环境，将默认启用国内镜像"
    else
        USE_MIRRORS=false
        info "未检测到中国大陆网络特征，镜像默认关闭（可手动开启）"
    fi
}

# --- 快捷命令创建 ---
create_aliases() {
    step "创建快捷命令"

    local MARKER="# >>> DevEnv Setup Master: aliases >>>"

    if grep -qF "$MARKER" "$SHELL_RC" 2>/dev/null; then
        info "快捷命令已存在，跳过"
        return
    fi

    cat >> "$SHELL_RC" << 'ALIASEOF'

# >>> DevEnv Setup Master: aliases >>>
alias devenv-diagnose='echo "请在你的 AI 助手中说：devenv diagnose"'
alias devenv-export='echo "请在你的 AI 助手中说：devenv export"'
# <<< DevEnv Setup Master: aliases <<<
ALIASEOF

    ok "快捷命令已创建"
}

# --- 主流程 ---
main() {
    echo ""
    echo "  ╔══════════════════════════════════════════════╗"
    echo "  ║     🛠  DevEnv Setup Master — 一键部署       ║"
    echo "  ║       让 AI 帮你按最佳实践配置开发环境       ║"
    echo "  ╚══════════════════════════════════════════════╝"
    echo ""

    detect_os
    detect_shell
    detect_pkg_manager
    create_directory_structure
    install_system_deps
    setup_env_skeleton
    detect_region
    create_aliases

    echo ""
    ok "========================================="
    ok "  部署完成！"
    ok "  请运行:  source ${SHELL_RC}"
    ok "  然后在 AI 助手中说: setup python / setup java / ..."
    ok "========================================="
    echo ""
}

main "$@"
