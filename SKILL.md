# DevEnv Setup 开发环境配置技能

---

## 一、技能概述（引导）

### 这个 Skill 是什么？

DevEnv Setup 是一个面向 AI 助手的开发环境配置技能。当用户说出以下任意一句话时，AI 自动进入对应语言的**交互式环境配置流程**：

| 触发词 | 执行内容 |
|--------|----------|
| `setup python` / `配置 python` / `帮我装 python` | Python 全流程配置 |
| `setup java` / `配置 java` / `装 jdk` | Java / JDK 全流程配置 |
| `setup nodejs` / `setup node` / `配置 node` / `装 node` | Node.js 全流程配置 |
| `setup devenv` / `配置开发环境`（无具体指定） | 进入语言选择向导 |
| `devenv diagnose` / `检查环境` / `诊断环境` | 仅诊断已安装环境，不安装 |
| `devenv export` / `devenv import` | 导出 / 导入环境配置快照 |

### 原则

1. **版本管理器优先** — 永远不用系统包管理器（`apt`、`brew`）直接装语言运行时。`pyenv` / `SDKMAN` / `nvm` 是唯一合法路径。
2. **统一目录** — 所有开发工具安装在 `~/.devtools/<语言>/<工具>/` 下，不污染 `/usr/local`、`/opt` 或 `~/Downloads`。
3. **先诊断，再操作** — 不假设用户系统有任何东西。每一步都先检查当前状态，再决定下一步。
4. **Shell 配置幂等写入** — 追加到 `.zshrc` / `.bashrc` 前必须用 `grep -q` 检查是否已存在。
5. **国内镜像按需启用** — 检测到中国大陆网络环境时自动启用镜像。
6. **版本选择让用户决策** — 展示推荐版本列表，给用户选择，不替用户决定。

### 执行前必须做

- [ ] 检测 OS 类型（`uname -s`）：macOS / Linux / Windows WSL
- [ ] 检测 CPU 架构（`uname -m`）：x86_64 / arm64 / aarch64
- [ ] 检测 Shell 及配置文件：zsh → `~/.zshrc`，bash → `~/.bashrc`（Linux）或 `~/.bash_profile`（macOS）
- [ ] 检测包管理器：brew（macOS）/ apt（Debian）/ dnf（Fedora）/ pacman（Arch）
- [ ] 检测网络环境：是否可访问 github.com / 时区是否为 Asia/Shanghai → 确定是否启用国内镜像
- [ ] 检测磁盘可用空间：目标分区应 ≥ 5GB
- [ ] 检测是否已有同语言版本管理工具（pyenv / SDKMAN / nvm 等）—— 有则跳过安装

---

## 二、Python 环境配置

### 版本管理策略

默认走 **pyenv**（最广泛、Unix 哲学轻量）。用户明确要求时可选 **uv** 或 **Miniconda**。

```
用户偏好 → pyenv（默认）| uv | conda
```

---

### 2.1 pyenv 分支（默认）

#### Step 1：检测是否已安装

```bash
command -v pyenv && pyenv --version
```

已安装 → 跳 Step 3。未安装 → Step 2。

#### Step 2：安装 pyenv

**macOS：**
```bash
brew install pyenv
```

**Linux（Debian/Ubuntu）：**
```bash
sudo apt update && sudo apt install -y build-essential libssl-dev zlib1g-dev \
  libbz2-dev libreadline-dev libsqlite3-dev curl git \
  libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev

curl https://pyenv.run | bash
```

**Linux（Fedora/CentOS）：**
```bash
sudo dnf install -y make gcc zlib-devel bzip2 bzip2-devel readline-devel \
  sqlite sqlite-devel openssl-devel tk-devel libffi-devel xz-devel

curl https://pyenv.run | bash
```

**注意事项：**
- ⚠️ `curl https://pyenv.run | bash` 安装脚本需要 `git` 已安装（否则静默失败）
- ⚠️ Linux 上必须先装 `build-essential` 等编译依赖，否则之后 `pyenv install` 会编译失败（错误信息为 `ERROR: The Python ssl extension was not compiled`）
- ⚠️ macOS 上如果 Xcode Command Line Tools 未安装，`brew install pyenv` 会失败。按如下方式提前安装：
  ```bash
  xcode-select --install
  ```

#### Step 3：配置 Shell 环境

```bash
# 幂等写入：先检查是否已存在
grep -q 'pyenv init' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup: pyenv >>>
export PYENV_ROOT="$HOME/.devtools/python/pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"
# <<< DevEnv Setup: pyenv <<<
EOF
```

**注意事项：**
- ⚠️ `PYENV_ROOT` 必须指向 `~/.devtools/python/pyenv`，而非默认的 `~/.pyenv`（保证统一目录原则）
- ⚠️ shell 版本差异：zsh 用 `~/.zshrc`，bash Linux 用 `~/.bashrc`，bash macOS 用 `~/.bash_profile`
- ⚠️ `eval "$(pyenv init -)"` 只在交互式 shell 中生效——如果用脚本调用 pyenv，需要手动 `export PATH="$PYENV_ROOT/shims:$PATH"`

#### Step 4：选择 Python 版本

```bash
# 列出可安装版本
pyenv install --list | grep -E '^\s*3\.(9|10|11|12|13)\.' | tail -20
```

向用户展示：

```
📌 推荐 Python 版本（越大越新）：
  1. 3.13.x — 最新尝鲜版（2025 新特性，部分库可能未兼容）
  2. 3.12.x — 最新稳定版 ⭐（日常开发首选）
  3. 3.11.x — 长期支持，AI/ML 生态兼容最佳
  4. 3.10.x — 旧项目兼容
  0. 取消
```

**注意事项：**
- ⚠️ 如果项目根目录有 `.python-version` 文件，优先读取该文件中的版本，直接安装（无需让用户选择）
- ⚠️ 各场景详细版本建议 → 见 [`docs/python-guide.md`](docs/python-guide.md#版本选择建议)

#### Step 5：安装 Python

```bash
# 启用国内镜像加速（中国大陆用户）
export PYTHON_BUILD_MIRROR_URL="https://registry.npmmirror.com/-/binary/python/"

# 安装
pyenv install <version>

# 设为全局默认
pyenv global <version>
```

**注意事项：**
- ⏱ **首次编译需要 3–10 分钟**，这是正常的（pyenv 从源码编译 CPython），提前告知用户
- ⚠️ `pyenv install` 如果出现 `ERROR: The Python ssl extension was not compiled`，说明缺少 `libssl-dev`（Linux）或 OpenSSL（macOS），按 Step 2 装依赖后重试
- ⚠️ 如果 `pyenv install` 卡在 0% 超过 5 分钟，大概率是网络问题（源码包下载慢），启用 `PYTHON_BUILD_MIRROR_URL` 后重试
- ⚠️ ARM Mac（M1/M2/M3）编译 Python 3.10 以下版本可能需要额外 patch，建议直接从 3.11 开始
- ⚠️ 安装完成后必须 `pyenv global <version>` 激活，否则系统仍使用预装 Python

#### Step 6：安装生态工具

```bash
pip install --upgrade pip

# 国内配置 pip 镜像
mkdir -p ~/.config/pip
cat > ~/.config/pip/pip.conf << 'EOF'
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
EOF

# 推荐工具
pip install uv          # 更快的 pip 替代
pip install virtualenv  # 虚拟环境管理
```

**注意事项：**
- ⚠️ `pip config` 写入的是全局配置（`~/.config/pip/pip.conf`），不影响项目的 `--index-url` 参数
- ⚠️ 如果用户使用 uv，无需单独 pip 配置，uv 有自己的镜像设置：`uv config set index-url https://pypi.tuna.tsinghua.edu.cn/simple`
- ⚠️ pip 与 uv、virtualenv 与 poetry 的详细对比 → 见 [`docs/python-guide.md`](docs/python-guide.md#包管理选-uv-还是-pip)

#### Step 7：验证

```bash
python --version      # 应显示 pyenv 安装的版本（非系统预装）
pip --version
pyenv versions        # 列出所有已安装版本
which python          # 路径应在 ~/.devtools/python/pyenv/shims/ 下
```

**验证指标（越大越好）：**
- Python 版本号 ≥ 3.11 ✓
- `python --version` 路径指向 `~/.devtools/` 下 ✓
- pip 镜像源已配置为国内源 ✓（中国用户）

---

### 2.2 uv 分支（用户明确选择时）

```bash
# 安装 uv（macOS/Linux）
curl -LsSf https://astral.sh/uv/install.sh | sh

# uv 自带 Python 版本管理
uv python install 3.12
uv python list

# 创建项目并设置 Python
uv init my-project
uv python pin 3.12
```

**注意事项：**
- ⚠️ uv 安装脚本会自动写入 PATH，无需手动配置 Shell
- ⚠️ uv 的 Python 安装在 uv 的缓存目录（`~/.local/share/uv/`），不是 `~/.devtools/` 下——这违反了统一目录原则，但如果用户已明确选 uv，接受这个差异
- ⚠️ uv 不管理系统的 `python` 命令，需要通过 `uv run python` 或 `uv shell` 进入环境
- ✅ uv 速度比 pip 快 10–100 倍

---

### 2.3 Miniconda 分支（用户明确选择时）

```bash
# 下载 Miniconda（不是 700+ 包的 Anaconda 完整版）
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh

# 安装到统一目录
bash Miniconda3-latest-Linux-x86_64.sh -b -p ~/.devtools/python/miniconda3

# 配置：禁用 base 环境自动激活
~/.devtools/python/miniconda3/bin/conda config --set auto_activate_base false
```

**注意事项：**
- ⚠️ **必须删除下载的 `.sh` 安装脚本**，避免污染工作目录
- ⚠️ 区分 x86_64 和 arm64 架构：`Miniconda3-latest-Linux-x86_64.sh` vs `Miniconda3-latest-Linux-aarch64.sh`
- ⚠️ conda 的 Python 和 pip 镜像配置与 pyenv 不同，需要单独设置：
  ```bash
  conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main/
  conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free/
  ```

---

## 三、Java 环境配置

### 版本管理策略

**唯一选择：SDKMAN**。不推荐 `apt install openjdk`、`brew install java` 或手动下载 tar.gz，因为 SDKMAN 可以：
- 同时管理多个 JDK 发行版
- 一键切换版本
- 自动管理 `JAVA_HOME`
- 同时管理 Maven / Gradle 等构建工具

---

### Step 1：检测是否已安装

```bash
command -v sdk && sdk version
# 同时检测是否已有系统 JDK（apt/brew 安装的）
java -version 2>/dev/null || echo "JAVA NOT FOUND"
which java
```

**注意事项：**
- ⚠️ 如果 `java -version` 有输出但 `which java` 指向 `/usr/bin/java`，说明是系统包管理器安装的——需要告知用户这种安装方式的问题（难以切换版本、JAVA_HOME 可能未设置），并询问是否保留
- ⚠️ 如果已有其他 Java 版本管理器（如 jabba、jEnv），询问用户是否保留

### Step 2：安装 SDKMAN

```bash
# 安装到 ~/.devtools/java/sdkman/
export SDKMAN_DIR="$HOME/.devtools/java/sdkman"
curl -s "https://get.sdkman.io" | bash

# 使配置立即生效
source "$SDKMAN_DIR/bin/sdkman-init.sh"
```

**注意事项：**
- ⚠️ 如果 `curl https://get.sdkman.io` 卡死（国内网络问题），使用 Gitee 镜像：
  ```bash
  export SDKMAN_DIR="$HOME/.devtools/java/sdkman"
  # 通过代理或手动下载 sdkman 安装脚本
  curl -s "https://gitee.com/mirrors/sdkman-cli/raw/master/bin/sdkman-installer.sh" | bash
  ```
- ⚠️ SDKMAN 安装脚本需要 `unzip`、`zip` 和 `curl`，缺少会报错。Linux 上先确认：`sudo apt install -y unzip zip curl`
- ⚠️ `source` 命令只在当前 shell 会话生效——需要让用户运行 `source ~/.zshrc` 或重开终端后 SDKMAN 才永久可用

### Step 3：选择 JDK 发行版和版本

```bash
# 查看所有可用的 Java 发行版
sdk list java
```

向用户展示：

```
📌 推荐 JDK（越大越新）：
  发行版：Temurin ⭐ / Corretto / GraalVM / Zulu
  版本：21 LTS ⭐ / 17 LTS / 11 LTS / 22（尝鲜）
```

**注意事项：**
- ⚠️ 各发行版和版本的详细对比 → 见 [`docs/java-guide.md`](docs/java-guide.md#jdk-发行版怎么选)

### Step 4：安装 JDK

```bash
# 以 Java 21 Temurin 为例
sdk install java 21.0.2-tem

# 设为默认
sdk default java 21.0.2-tem
```

**注意事项：**
- ⚠️ 版本号中的 `-tem` 后缀指发行版——必须输入完整标识符（`sdk list java` 列出的 `Identifier` 列）
- ⚠️ SDKMAN 默认安装路径是 `~/.devtools/java/sdkman/candidates/java/<version>/`，符合统一目录原则
- ⚠️ 不同发行版的版本号格式不同：`21.0.2-tem` vs `21.0.2-amzn` vs `21.0.2-graal`，不能混用

### Step 5：安装构建工具（可选）

```bash
sdk install maven    # Java 项目构建
sdk install gradle   # Android / Kotlin 构建
```

**注意事项：**
- ⚠️ Maven 和 Gradle 都依赖 JAVA_HOME——必须确认 Step 4 的 JDK 已设为 default
- ⚠️ Maven vs Gradle 对比 → 见 [`docs/java-guide.md`](docs/java-guide.md#构建工具)

### Step 6：验证

```bash
echo $JAVA_HOME      # 应指向 SDKMAN 管理的路径
java -version        # 显示所选版本
javac -version
mvn --version        # 如果有安装 Maven
```

**验证指标（越大越好）：**
- JDK 版本 ≥ 17 ✓，≥ 21 更佳
- `JAVA_HOME` 已设置且指向 `~/.devtools/java/sdkman/` ✓
- 可通过 `sdk use java <version>` 切换版本 ✓

---

## 四、Node.js 环境配置

### 版本管理策略

默认走 **nvm**（最广泛，社区生态最大）。用户速度快需求时可选 **fnm**（Rust 实现，更快）。

```
用户偏好 / 需求 → nvm（默认）| fnm
```

---

### 4.1 nvm 分支（默认）

#### Step 1：检测是否已安装

```bash
command -v nvm && nvm --version
# 或者检查 NVM_DIR 是否存在
echo $NVM_DIR
```

**注意事项：**
- ⚠️ `command -v nvm` 可能返回空即使 nvm 已安装——因为 nvm 是一个 shell 函数而非二进制文件。更可靠的方式：检查 `~/.zshrc` 中是否包含 `nvm.sh` 的 source，或检查 `$NVM_DIR` 是否存在

#### Step 2：安装 nvm

```bash
export NVM_DIR="$HOME/.devtools/nodejs/nvm"
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
```

**注意事项：**
- ⚠️ 安装脚本默认使用 `$HOME/.nvm`，必须预先设置 `NVM_DIR` 覆盖为 `~/.devtools/nodejs/nvm`
- ⚠️ nvm 版本号（v0.40.1）会更新——使用前最好 web_search 最新版本
- ⚠️ 如果 GitHub raw 不可达，使用 Gitee 镜像：
  ```bash
  curl -o- https://gitee.com/mirrors/nvm/raw/master/install.sh | bash
  ```

#### Step 3：配置 Shell 环境

nvm 的安装脚本会自动向 Shell 配置文件写入加载命令，但需要确认 `NVM_DIR` 路径正确：

```bash
# 验证写入是否正确
grep 'NVM_DIR' ~/.zshrc
# 如果 NVM_DIR 指向 $HOME/.nvm 而非 ~/.devtools/nodejs/nvm，手动修正
sed -i '' 's|export NVM_DIR="$HOME/.nvm"|export NVM_DIR="$HOME/.devtools/nodejs/nvm"|' ~/.zshrc
```

**注意事项：**
- ⚠️ nvm 安装脚本自动写入的内容中 NVM_DIR 默认是 `~/.nvm` ——需要手动改成 `~/.devtools/nodejs/nvm`
- ⚠️ `sed -i ''` 是 macOS 语法；Linux 用 `sed -i`（不带 `''`）

#### Step 4：选择版本

```bash
# 查看可安装版本
nvm ls-remote | tail -20
```

向用户展示：

```
📌 推荐 Node.js 版本：
  1. 22 LTS  ⭐ — 最新 LTS（日常开发首选）
  2. 20 LTS  — 当前主流 LTS（生态最兼容）
  3. 18 LTS  — 企业遗留系统
  4. 23      — 当前尝鲜版
```

**注意事项：**
- ⚠️ LTS（长期支持）是偶数版本号（18、20、22），奇数版本号（19、21、23）是非 LTS 尝鲜版——日常开发一律选 LTS
- ⚠️ Node 18 将于 2025 年 4 月停止维护——新项目不宜再选

#### Step 5：安装 Node.js

```bash
# 启用国内镜像加速
export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node

nvm install <version>
nvm use <version>
nvm alias default <version>
```

**注意事项：**
- ⚠️ nvm 默认从官方源（`nodejs.org`）下载，中国大陆下载极慢（经常 < 100KB/s）——**必须**设置 `NVM_NODEJS_ORG_MIRROR`
- ⚠️ `nvm alias default <version>` 很重要——否则新 terminal 打开后 node 不生效
- ⚠️ 安装时间通常 10–30 秒（从预编译二进制解压，不编译源码），比 Python 快很多
- ⚠️ ARM Mac（M 系列）：nvm 自动下载对应架构的二进制，无需额外配置

#### Step 6：配置 npm 镜像

```bash
# 国内镜像源
npm config set registry https://registry.npmmirror.com

# 验证
npm config get registry
```

**注意事项：**
- ⚠️ npm 镜像只影响 `npm install` 时包的下载速度，不影响已安装包的运行
- ⚠️ 如果用户后续要发布 npm 包，需要将 registry 改回官方源：`npm config set registry https://registry.npmjs.org/`

#### Step 7：安装全局工具

```bash
npm install -g yarn        # 可选，Yarn 包管理器
npm install -g pnpm        # 推荐，更快的包管理器
npm install -g typescript  # TypeScript 编译器
npm install -g ts-node     # TypeScript 运行器（可选）
```

**注意事项：**
- ⚠️ **不要**全局安装前端 CLI（`@angular/cli`、`create-react-app`、`vue-cli`）——这些工具应该按项目局部安装，避免版本冲突
- ⚠️ 全局工具数量控制在 5 个以内——过多全局包可能引发版本冲突，且 nvm 切换 Node 版本时需要重新安装全局包
- ⚠️ npm / yarn / pnpm 详细对比 → 见 [`docs/nodejs-guide.md`](docs/nodejs-guide.md#包管理器npm--yarn--pnpm)

#### Step 8：验证

```bash
node --version     # 显示 nvm 安装的版本
npm --version
pnpm --version     # 如果有安装
which node         # 路径应在 ~/.devtools/nodejs/nvm/versions/ 下
nvm ls             # 列出所有已安装版本
nvm current        # 当前使用的版本
```

**验证指标（越大越好）：**
- Node 版本 ≥ 20 LTS ✓（22 LTS 更佳）
- `which node` 指向 `~/.devtools/nodejs/nvm/` 下 ✓
- npm registry 已配置为国内源 ✓（中国用户）

---

### 4.2 fnm 分支（用户速度快需求时）

```bash
# macOS
brew install fnm

# Linux（Debian/Ubuntu）
# 方案 A：使用安装脚本
curl -fsSL https://fnm.vercel.app/install | bash

# 方案 B：手动安装
wget -qO- https://fnm.vercel.app/install | bash

# Shell 配置（安装脚本自动写入，检查确认）
# fnm 的配置行在 ~/.zshrc 中：
#   export PATH="$HOME/.local/share/fnm/aliases/default/bin:$PATH"
#   eval "$(fnm env --use-on-cd)"
```

**注意事项：**
- ✅ fnm 比 nvm 快（Rust 实现），适合对终端启动速度敏感的用户
- ⚠️ fnm 的 Node 安装路径在 `~/.local/share/fnm/`，不符合 `~/.devtools/` 统一目录原则——除非用户明确偏好 fnm，否则选 nvm
- ⌛ nvm vs fnm 详细对比 → 见 [`docs/nodejs-guide.md`](docs/nodejs-guide.md#nvm-和-fnm-怎么选)

---

## 五、Go 环境配置

### 版本管理策略

**官方二进制 + 手动路径管理。** Go 语言没有广泛认可的版本管理器（gvm、goenv 等社区工具不够成熟且不被 Go 核心团队推荐）。官方提供预编译二进制，直接下载解压到统一目录。

> Go 的版本切换频率远低于 Python/Node——通常一个项目固定一个 Go 版本几个月不换，因此手动路径管理比版本管理器更简单可靠。

---

### Step 1：检测是否已安装

```bash
command -v go && go version
# 检查是否已有其他方式安装的 Go
which go
```

**注意事项：**
- ⚠️ 如果 `which go` 指向 `/usr/local/go/bin/go`（Homebrew 或 apt 安装的），路径在系统目录下，不符合统一目录原则
- ⚠️ 如果已有系统 Go（`apt install golang-go` 或 `brew install go`），询问用户是否保留。系统 Go 通常版本较旧（Debian 稳定版可能落后 2–3 个大版本）

### Step 2：选择版本

```bash
# 查看 Go 官网获取最新版本信息（或 web_search "golang latest version"）
```

向用户展示：

```
📌 推荐 Go 版本（越大越新）：
  1. 1.23.x — 最新稳定版 ⭐（日常首选）
  2. 1.22.x — 前一个稳定版（企业兼容）
  3. 1.21.x — 遗留项目兼容
```

**注意事项：**
- ⚠️ Go 的版本策略是「每半年一个大版本」，偶数为小更新、奇数为大更新。Go 1.21 增加了工具链自动管理功能（`go.mod` 中的 `toolchain` 指令）——新项目建议 1.22+
- ⚠️ 查看项目根目录 `go.mod` 的第一行（`go 1.xx`），优先安装该版本

### Step 3：下载并安装

```bash
GO_VERSION="1.23.0"

# 根据系统架构选择正确的下载 URL
ARCH=$(uname -m)
OS=$(uname -s | tr '[:upper:]' '[:lower:]')

case "$ARCH" in
    x86_64)  GO_ARCH="amd64" ;;
    aarch64|arm64) GO_ARCH="arm64" ;;
    *) echo "不支持的架构: $ARCH"; exit 1 ;;
esac

# 国内镜像（golang.google.cn）/ 海外用 go.dev
DOWNLOAD_URL="https://golang.google.cn/dl/go${GO_VERSION}.${OS}-${GO_ARCH}.tar.gz"

# 安装到统一目录
mkdir -p ~/.devtools/go
wget -q "$DOWNLOAD_URL" -O /tmp/go.tar.gz
tar -C ~/.devtools/go -xzf /tmp/go.tar.gz
# 移动版本文件夹（避免解压后是 go/ 覆盖）
mv ~/.devtools/go/go ~/.devtools/go/go-${GO_VERSION}
rm /tmp/go.tar.gz

# 创建软链接便于版本切换
ln -sfn ~/.devtools/go/go-${GO_VERSION} ~/.devtools/go/current
```

**注意事项：**
- ⚠️ Go 的 tar.gz 解压后目录名为 `go/` 而不是 `go-1.23.0/` —— 如果你直接解压到 `~/.devtools/go/`，下一次解压会覆盖上一次的。正确做法是解压后立即 mv 加版本号，或解压到临时目录
- ⚠️ 镜像选择：中国大陆用 `golang.google.cn`（Google 中国 CDN），海外用 `go.dev/dl/`
- ⚠️ ARM Mac（M 系列）：必须下载 `darwin-arm64` 版本，`darwin-amd64` 会通过 Rosetta 2 运行，性能损失 20–30%
- ⚠️ macOS 上 tar 解压后还需要签名验证（macOS Gatekeeper），如果出现 `"go" cannot be opened because the developer cannot be verified`，需手动 `xattr -d com.apple.quarantine ~/.devtools/go/current/go`

### Step 4：配置环境变量

```bash
# 幂等写入
grep -q 'GOROOT.*devtools/go' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup: go >>>
export GOROOT="$HOME/.devtools/go/current"
export GOPATH="$HOME/.devtools/go/gopath"
export PATH="$GOROOT/bin:$GOPATH/bin:$PATH"
# <<< DevEnv Setup: go <<<
EOF
```

**注意事项：**
- ⚠️ `GOPATH` 默认是 `$HOME/go`，这里明确改为 `~/.devtools/go/gopath`（符合统一目录原则）
- ⚠️ Go 1.11+ 支持 Module（`GO111MODULE=on`），Go 1.16+ 默认开启——无需单独设置环境变量。**不要**再手动设 `GO111MODULE=on`，因为 Go 1.21+ 已移除该变量
- ⚠️ `GOROOT` 指向软链接 `current` 而非具体版本目录——这样切换版本只需改软链接，`PATH` 不用动

### Step 5：配置国内模块代理（中国大陆用户）

```bash
# go env -w 会写入 $GOPATH/go/env
go env -w GOPROXY=https://goproxy.cn,direct

# 验证
go env GOPROXY
```

**注意事项：**
- ⚠️ `go env -w` 写入的是 Go 环境配置文件（`$GOPATH/env`），不是 Shell 配置文件——**不用**写到 `.zshrc` 中
- ⚠️ `GOPROXY` 值 `https://goproxy.cn,direct` 中 `,direct` 部分的意思是：镜像找不到的包直接去源站拉——不要漏掉
- ⚠️ 海外用户不需要设置 GOPROXY，Go 官方代理 `proxy.golang.org` 速度正常

### Step 6：安装常用工具（可选）

```bash
# 常用 Go 工具
go install golang.org/x/tools/cmd/goimports@latest  # 自动格式化导入
go install github.com/go-delve/delve/cmd/dlv@latest # 调试器
```

**注意事项：**
- ⚠️ Go 1.21+ 安装工具推荐用 `@latest` 后缀（Go Module 模式），不要用 `go get -u`（已弃用）
- ⚠️ 安装路径为 `$GOPATH/bin/`——确保 `$GOPATH/bin` 在 PATH 中

### Step 7：验证

```bash
go version           # 显示安装版本
go env GOROOT        # 确认指向 ~/.devtools/go/current
go env GOPATH        # 确认指向 ~/.devtools/go/gopath
go env GOPROXY       # 国内用户应显示 goproxy.cn
```

**验证指标（越大越好）：**
- Go 版本 ≥ 1.22 ✓
- `GOROOT` 指向 `~/.devtools/go/current` ✓
- 国内用户 `GOPROXY` 已配置为 `goproxy.cn` ✓

---

## 六、Rust 环境配置

### 版本管理策略

**唯一选择：rustup**。Rust 官方工具链，行业无争议。rustup 同时管理 rustc、cargo、rustfmt、clippy 等所有 Rust 工具。

> 不存在「用 apt 装 Rust」这个选项——Debian/Ubuntu 软件源中的 rustc 版本落后官方 6–12 个月，且不支持 rustup 的多工具链切换。

---

### Step 1：检测是否已安装

```bash
command -v rustup && rustup --version
command -v rustc && rustc --version
```

**注意事项：**
- ⚠️ 如果 `rustc --version` 有输出但 `command -v rustup` 为空，说明是用系统包管理器装的——必须卸载系统版本改用 rustup
- ⚠️ 卸载系统 Rust（Debian/Ubuntu）：
  ```bash
  sudo apt remove rustc cargo
  sudo apt autoremove
  ```

### Step 2：安装 rustup

```bash
# 安装到 ~/.devtools/rust/rustup/
export RUSTUP_HOME="$HOME/.devtools/rust/rustup"
export CARGO_HOME="$HOME/.devtools/rust/cargo"

# 中国大陆用户（使用中科大镜像加速）
export RUSTUP_DIST_SERVER=https://mirrors.ustc.edu.cn/rust-static
export RUSTUP_UPDATE_ROOT=https://mirrors.ustc.edu.cn/rust-static/rustup

# 安装（不提示交互，默认 y）
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
```

**注意事项：**
- ⚠️ rustup 安装脚本需要 `curl` 和 `sh`——这两个在大多数系统上都有，但如果是在极简 Docker 镜像中，需要先 `apt install curl`
- ⚠️ **中国大陆必读**：不设 `RUSTUP_DIST_SERVER` 的话，rustup-init 从 Amazon S3 下载，速度极慢（< 50KB/s）。中科大镜像国内速度可达 5MB/s+
- ⚠️ rustup 默认安装路径是 `$HOME/.rustup` 和 `$HOME/.cargo`——**必须**预先设置 `RUSTUP_HOME` 和 `CARGO_HOME` 才能改为 `~/.devtools/`
- ⚠️ macOS 上如果提示 `"rustup-init" cannot be opened because the developer cannot be verified`，在「系统设置→隐私与安全性」中允许运行

### Step 3：配置 Shell 环境

rustup 安装脚本自动写入 `~/.cargo/env`（如果 `CARGO_HOME` 已设置则为 `~/.devtools/rust/cargo/env`），内容如下：

```bash
# 验证 cargo env 是否已 source
grep -q 'cargo/env' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup: rust >>>
. "$HOME/.devtools/rust/cargo/env"
# <<< DevEnv Setup: rust <<<
EOF
```

**注意事项：**
- ⚠️ 如果 `CARGO_HOME` 设置为 `~/.devtools/rust/cargo`，安装脚本不会自动写入 `.zshrc`——因为安装脚本写的是默认 `$HOME/.cargo/env` 的路径，不是自定义路径。**需要手动确认** `.zshrc` 中的 source 路径是否正确
- ⚠️ 验证命令：
  ```bash
  source ~/.zshrc
  echo $CARGO_HOME  # 应为 ~/.devtools/rust/cargo
  which cargo       # 应为 ~/.devtools/rust/cargo/bin/cargo
  ```

### Step 4：选择工具链版本

```bash
# 查看已安装的工具链
rustup show

# 查看可用的工具链
rustup toolchain list
```

向用户展示：

```
📌 Rust 工具链选择：
  1. stable  ⭐ — 稳定版（日常开发首选，每 6 周更新一次）
  2. beta      — 预发布版（提前体验下个版本的特性）
  3. nightly   — 每日构建（使用不稳定特性，如 #[feature]）
```

**注意事项：**
- ⚠️ 99% 的项目用 **stable** 即可。`nightly` 用于实验性特性且可能第二天就 break——不要让用户新建项目时选 nightly
- ⚠️ 如果用户是做嵌入式 Rust（`no_std`），可能需要 `nightly` 中的 `asm!`、`cfg` 等不稳定性——根据具体芯片决定

### Step 5：安装附加组件

```bash
rustup component add rustfmt           # 代码格式化（必备）
rustup component add clippy            # Lint 检查（必备）
rustup component add rust-analyzer     # LSP 语言服务器
```

**注意事项：**
- ⚠️ rustfmt 和 clippy 是 Rust 社区的事实标准，**建议都装**——CI 中通常强制检查 fmt 和 clippy
- ⚠️ rust-analyzer 用于 IDE 支持（VS Code、JetBrains、Neovim 等）——如果用户不用 IDE 可以不装
- ⚠️ 如果磁盘空间紧张，可以先不装 rust-analyzer（约 200MB）

### Step 6：配置国内 crates.io 镜像（中国大陆用户）

```bash
# 编辑 ~/.devtools/rust/cargo/config.toml
mkdir -p ~/.devtools/rust/cargo
cat > ~/.devtools/rust/cargo/config.toml << 'EOF'

# >>> DevEnv Setup: rust cargo镜像 >>>
[source.crates-io]
replace-with = "ustc"

[source.ustc]
registry = "sparse+https://mirrors.ustc.edu.cn/crates.io-index/"
# <<< DevEnv Setup: rust cargo镜像 <<<
EOF
```

**注意事项：**
- ⚠️ crates.io 的稀疏协议（sparse protocol）从 Rust 1.68 开始稳定——用 `sparse+https://` 前缀（HTTP/2 协议，比 git 协议快很多）。不要用旧的 `git://` 方式
- ⚠️ 海外用户不需要配置——crates.io 官方源速度正常
- ⚠️ 如果 `cargo build` 时提示 `blocked by Cargo.lock` 或 SSL 错误，检查 config.toml 语法是否正确（`[source.ustc]` 不能少空格）

### Step 7：验证

```bash
rustc --version               # rustc 1.xx.x
cargo --version               # cargo 1.xx.x
rustup show                   # 工具链列表
rustfmt --version             # 代码格式化
cargo clippy --version        # Lint 检查

# 创建一个测试项目
cargo new hello_rust
cd hello_rust
cargo build                   # 确认编译成功
```

**验证指标（越大越好）：**
- rustc 版本 ≥ 1.80 ✓（当前 stable 通道版本）
- rustup 已正确配置 `RUSTUP_HOME` 和 `CARGO_HOME` 指向 `~/.devtools/` ✓
- 国内用户 cargo 镜像已配置 ✓
- `cargo build` 成功 ✓

---

## 七、C/C++ 环境配置

### 版本管理策略

C/C++ 不像 Python/Java/Node 那样有单独的版本管理器，因为 C/C++ 编译器（gcc/clang）通常是系统级组件，与平台深度绑定。策略是按平台走**最佳实践路径**：

| 平台 | 编译器方案 | 构建系统 | 包管理器 |
|------|-----------|---------|----------|
| macOS | Xcode Command Line Tools（clang） | CMake | Homebrew + vcpkg |
| Linux（Debian/Ubuntu） | gcc/g++（apt） | CMake | apt + vcpkg |
| Linux（Fedora） | gcc/g++（dnf） | CMake | dnf + vcpkg |
| Linux（Arch） | gcc/g++（pacman） | CMake | pacman + vcpkg |

> 与 Python/Java/Node 不同，C/C++ **不要求**编译器必须装在 `~/.devtools/` 下——编译器和系统库与操作系统高度耦合，使用系统包管理器安装是合理的。但 CMake、vcpkg 等工具应装在 `~/.devtools/` 下。

---

### Step 1：检测当前状态

```bash
# 检测编译器
gcc --version 2>/dev/null || echo "gcc NOT FOUND"
g++ --version 2>/dev/null || echo "g++ NOT FOUND"
clang --version 2>/dev/null || echo "clang NOT FOUND"

# 检测构建工具
cmake --version 2>/dev/null || echo "cmake NOT FOUND"
make --version 2>/dev/null || echo "make NOT FOUND"

# 检测调试器
gdb --version 2>/dev/null || echo "gdb NOT FOUND"
lldb --version 2>/dev/null || echo "lldb NOT FOUND"
```

**注意事项：**
- ⚠️ macOS 上即使 Xcode CLT 已安装，`gcc` 也是 clang 的符号链接——输出会显示 `Apple clang` 而非 `gcc`。这是正常的
- ⚠️ Linux 上如果 `gcc` 和 `g++` 都未安装，说明 build-essential 未装——这是最常见的缺失情况

### Step 2：安装编译器

**macOS（Xcode Command Line Tools）：**
```bash
# 检测是否已安装
xcode-select -p 2>/dev/null || echo "Xcode CLT NOT FOUND"

# 安装（会弹出 GUI 安装对话框）
xcode-select --install
```

**注意事项：**
- ⚠️ `xcode-select --install` 会弹出 macOS 系统对话框让用户点「安装」，AI 无法自动确认——需要提示用户手动点击
- ⚠️ 如果之前取消过安装，下次运行会提示 `command line tools are already installed`——这是假象，需要用 `rm -rf /Library/Developer/CommandLineTools` 清理后再重试
- ⚠️ Xcode CLT 约 1.5GB——确保磁盘空间充足

**Linux（Debian/Ubuntu）：**
```bash
sudo apt update && sudo apt install -y build-essential gdb
```

**注意事项：**
- ⚠️ `build-essential` 是一组编译工具包的元包（含 gcc、g++、make、dpkg-dev 等）——不要一个一个装，装这一个即可
- ⚠️ 如果编译 C++20 项目，gcc 版本需要 ≥ 10（Debian stable 的 gcc 版本可能较旧，Ubuntu 22.04 默认 gcc 11，Ubuntu 24.04 默认 gcc 13）

**Linux（Fedora）：**
```bash
sudo dnf groupinstall -y "Development Tools"
sudo dnf install -y gcc gcc-c++ gdb
```

**Linux（Arch）：**
```bash
sudo pacman -S --needed --noconfirm base-devel gcc gdb
```

### Step 3：安装 CMake

CMake 是 C/C++ 最主流的构建系统生成器，建议统一安装到 `~/.devtools/`。

```bash
# 检测是否已安装
cmake --version 2>/dev/null

# macOS
brew install cmake

# Linux（Debian/Ubuntu）
sudo apt install -y cmake

# 也可手动安装最新版（如果系统源中版本太旧）
# 从 https://cmake.org/download/ 获取最新版本
CMAKE_VERSION="3.30.0"
ARCH=$(uname -m)
case "$ARCH" in
    x86_64)  CMAKE_ARCH="x86_64" ;;
    aarch64|arm64) CMAKE_ARCH="aarch64" ;;
esac

wget -q "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-${CMAKE_ARCH}.tar.gz" -O /tmp/cmake.tar.gz
mkdir -p ~/.devtools/cpp/cmake
tar -C ~/.devtools/cpp/cmake -xzf /tmp/cmake.tar.gz
mv ~/.devtools/cpp/cmake/cmake-${CMAKE_VERSION}-linux-${CMAKE_ARCH} ~/.devtools/cpp/cmake/${CMAKE_VERSION}
rm /tmp/cmake.tar.gz

# 配置 PATH（幂等写入）
grep -q 'devtools/cpp/cmake' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup: cmake >>>
export PATH="$HOME/.devtools/cpp/cmake/current/bin:$PATH"
# <<< DevEnv Setup: cmake <<<
EOF
```

**注意事项：**
- ⚠️ 系统包管理器装的 CMake 通常版本较旧（Ubuntu 22.04 自带 CMake 3.22）。如果需要 CMake 3.28+（CUDA / C++20 module 等特性支持），建议手动装最新版
- ⚠️ macOS 上 `brew install cmake` 安装的是预编译二进制，不需要手动下载
- ⚠️ CMake 的 `--install` 前缀（`cmake --install .`）需要 CMake 3.15+

### Step 4：安装 vcpkg（C/C++ 包管理器，可选）

vcpkg 是微软维护的跨平台 C/C++ 包管理器，用于安装第三方 C/C++ 库（fmt、boost、opencv、nlohmann-json 等）。

```bash
# 安装到统一目录
git clone https://github.com/Microsoft/vcpkg.git ~/.devtools/cpp/vcpkg

# 运行 bootstrap（编译 vcpkg 自身）
~/.devtools/cpp/vcpkg/bootstrap-vcpkg.sh

# 配置 PATH（幂等写入）
grep -q 'vcpkg' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup: vcpkg >>>
export PATH="$HOME/.devtools/cpp/vcpkg:$PATH"
# <<< DevEnv Setup: vcpkg <<<
EOF
```

**注意事项：**
- ⚠️ bootstrap 编译 vcpkg 自身需要 CMake 和 C++ 编译器——必须在 Step 2 和 Step 3 之后执行
- ⚠️ 首次 `bootstrap-vcpkg.sh` 需要下载 vcpkg 的依赖（约 200MB），国内可能慢——可以设置代理或耐心等待
- ⚠️ vcpkg 安装库时会**自动编译**（不是二进制包）——第一次 `vcpkg install fmt` 可能要 5–10 分钟，这是正常的
- ⚠️ vcpkg 配合 CMake 使用需要指定工具链文件：
  ```bash
  cmake -B build -S . -DCMAKE_TOOLCHAIN_FILE=~/.devtools/cpp/vcpkg/scripts/buildsystems/vcpkg.cmake
  ```
- ⚠️ Linux 上 vcpkg 需要 `pkg-config`——`sudo apt install -y pkg-config`

### Step 5：验证

```bash
gcc --version       # gcc (Ubuntu xx) xx.x.x 或 Apple clang version xx
g++ --version       # g++ 版本
cmake --version     # cmake version xx.x.x
make --version      # GNU Make xx.x

# 编译一个简单程序验证
echo '#include <iostream>
int main() { std::cout << "Hello C++" << std::endl; return 0; }' > /tmp/test.cpp
g++ -std=c++20 -o /tmp/test_cpp /tmp/test.cpp && /tmp/test_cpp && rm /tmp/test_cpp /tmp/test.cpp
echo "✅ C++ 编译测试通过"
```

**验证指标（越大越好）：**
- gcc/clang 版本 ≥ 11 ✓（支持 C++17），≥ 13 更佳（支持 C++20）
- CMake 版本 ≥ 3.22 ✓
- 能成功编译并运行一个 C++20 程序 ✓

---

## 八、Shell 配置管理

### 写入原则

1. **幂等** — 每次写入前用 `grep -qF "<特征字符串>" "$SHELL_RC"` 检查是否已存在
2. **带标记** — 每段配置用 `# >>> DevEnv Setup: <tool> >>>` 和 `# <<< DevEnv Setup: <tool> <<<` 包裹。方便用户搜索删除
3. **末尾追加** — 不修改文件中已有的其他配置，只在文件末尾追加

### 生效提示

安装完成后提示用户两种方式：

```
方式 A：source ~/.zshrc
方式 B：重新打开终端窗口
```

---

## 九、语言选择向导（setup devenv 未指定语言时）

```
📌 你想配置哪种语言的开发环境？

  A) Python    — 数据科学 / AI / 后端
  B) Java      — 企业应用 / Android / 大数据
  C) Node.js   — Web 前端 / 全栈 / 脚本工具
  D) Go        — 云原生 / 微服务 / CLI 工具
  E) Rust      — 系统编程 / WebAssembly / 性能敏感服务
  F) C/C++     — 系统编程 / 算法竞赛 / 嵌入式 / 游戏

  Q) 取消
```

---

## 十、错误处理速查

| 错误现象 | 最可能的原因 | 解决方法 |
|----------|-------------|----------|
| `pyenv install` 编译失败，报 ssl 扩展未编译 | 缺少 `libssl-dev`（Linux）或 OpenSSL（macOS） | 安装编译依赖后重试 |
| `pyenv install` 卡在 0% 超过 5 分钟 | 源码包下载慢 | 设置 `PYTHON_BUILD_MIRROR_URL` 镜像 |
| `pip install` 速度 < 100KB/s | 未配置 pip 镜像 | `pip config set global.index-url` |
| SDKMAN 安装脚本报 `unzip: command not found` | 缺少 unzip | `sudo apt install unzip` |
| `sdk install` 提示版本不存在 | 版本标识符格式不对 | 先 `sdk list java` 查看正确 Identifier |
| `command -v nvm` 返回空但 nvm 已装 | nvm 是 shell 函数 | 检查 `$NVM_DIR` 或 `source ~/.zshrc` |
| `npm install` 极慢 | 未配置 registry 镜像 | `npm config set registry` |
| `node` 报 `command not found` | nvm default alias 未设置 | `nvm alias default <version>` |
| `go install` 超时 / 极慢 | GOPROXY 未配置镜像 | `go env -w GOPROXY=https://goproxy.cn,direct` |
| `go` 版本不是预期的 | GOROOT 指向系统 Go 而非 devtools | 检查 `which go` → 应在 `~/.devtools/go/current/bin/go` |
| `rustup-init` 下载卡死 | 未设置国内镜像 | 先设 `RUSTUP_DIST_SERVER` 再重试 |
| `cargo build` 编译依赖极慢 | crates.io 镜像未配置 | 配置 `~/.devtools/rust/cargo/config.toml` USTC 镜像 |
| `rustc` / `cargo` 找不到 | CARGO_HOME 未加载到 PATH | `source ~/.devtools/rust/cargo/env` |
| macOS `xcode-select --install` 点了取消 | CLT 未安装完全 | `rm -rf /Library/Developer/CommandLineTools` 后重试 |
| `gcc` 报 `stdio.h: No such file or directory` | build-essential 未装 | Linux: `sudo apt install build-essential` |
| `cmake --version` 版本过旧（< 3.22） | 系统源中版本靠后 | 从 cmake.org 手动下载最新版到 `~/.devtools/cpp/cmake/` |
| vcpkg bootstrap 失败 | 缺 cmake 或编译器 | 确认 Step 2（编译器）+ Step 3（CMake）已执行 |
| 任何 `权限不足` 错误 | 路径写入了系统目录 | 统一写到 `~/.devtools/`，不需要 sudo |

---

## 十一、红线清单

以下操作绝不允许出现在执行过程中：

- ❌ `apt install python3` / `brew install python` — 系统包管理器直接装语言运行时
- ❌ `sudo apt install openjdk-*-jdk` — 用 apt 装 JDK
- ❌ `brew install node` — 用 Homebrew 装 Node.js
- ❌ 去官网手动下载 `.pkg` / `.exe` / `.msi` 让用户点着安装
- ❌ 不加检查直接 `cat >> ~/.zshrc`
- ❌ 在未检测系统状态的情况下直接执行安装命令
- ❌ 安装 Anaconda 完整版（700+ 包）——用 Miniconda
- ❌ 忽略用户现有环境（已有 nvm 还强装 fnm）
- ❌ `apt install golang` / `brew install go` — 用系统包管理器装 Go（应手动下载二进制到 `~/.devtools/go/`）
- ❌ `apt install rustc` / `brew install rust` — 用系统包管理器装 Rust（必须用 rustup）
- ❌ `apt install gcc g++` 后不检查版本——C++20 需要 gcc ≥ 10
- ❌ `go get` 安装 Go 工具（Go 1.21+ 必须用 `go install xxx@latest`）
- ❌ 在 Windows 原生 cmd/PowerShell 中操作——引导用户使用 WSL2

---

## 十二、诊断模式（devenv diagnose）

输出结构化环境报告：

```
🔍 开发环境诊断报告 — <timestamp>

📌 系统信息
  OS: <os> <version> | 架构: <arch>
  Shell: <shell> | 配置文件: <path>

📌 语言运行时
  ✅ Python: <version> (via pyenv)
  ❌ Java: 未安装
  ✅ Node.js: <version> (via nvm)
  ✅ Go: <version> (via <path>)
  ✅ Rust: <version> (via rustup)
  ✅ C/C++: gcc <version> / clang <version>

📌 版本管理工具
  ✅ pyenv <version>
  ❌ SDKMAN: 未安装
  ✅ nvm <version>
  ✅ rustup <version>
  ❌ Go: 无版本管理器（官方二进制）

📌 关键环境变量
  JAVA_HOME: <path> ✅ / ⚠️ 未设置
  PYENV_ROOT: <path> ✅ 指向 ~/.devtools/
  GOROOT: <path> ✅ / ⚠️ 未设置
  GOPROXY: <url> ✅ / ⚠️ 未配置
  CARGO_HOME: <path> ✅ / ⚠️ 未设置

📌 PATH 分析
  ⚠️ /usr/bin/python3 优先级高于 pyenv shims → 可能冲突
  ✅ Node.js 路径正确指向 nvm
  ✅ cargo 路径正确指向 ~/.devtools/rust/cargo/bin
```

---

## 十三、更新日志

| 日期 | 版本 | 变更 |
|------|------|------|
| 2025-05-15 | 2.0.0 | 首版：覆盖 Python/Java/NodeJS/Go/Rust/C++ 六种语言，Step-by-Step 安装 + 每步注意事项 |
| 2025-05-15 | 2.0.1 | 折叠 docs 分工：SKILL.md 做 AI 执行指南，docs/ 做人参考手册；补全 Go/Rust/C++ 三篇文档 |
