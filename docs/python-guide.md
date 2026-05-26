# Python 开发环境配置指南

## 版本管理：pyenv

### 为什么用 pyenv？

- ✅ 每个项目可以有不同的 Python 版本（通过 `.python-version` 文件）
- ✅ 不污染系统 Python（macOS/Linux 系统自带 Python 是给系统工具用的）
- ✅ 版本切换一条命令：`pyenv global 3.11.9`
- ✅ 不依赖系统包管理器，各 OS 行为一致

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `pyenv versions` | 列出已安装的 Python 版本 |
| `pyenv install --list \| grep 3.12` | 查看可安装的 3.12.x 版本 |
| `pyenv install 3.12.3` | 安装指定版本 |
| `pyenv global 3.12.3` | 设为全局默认版本 |
| `pyenv local 3.11.9` | 在当前目录创建 `.python-version`，自动切换 |
| `pyenv uninstall 3.10.14` | 卸载某个版本 |
| `pyenv which python` | 显示当前 python 的实际路径 |

### 版本选择建议

| 场景 | 推荐版本 | 原因 |
|------|---------|------|
| 日常新项目 | 3.12.x | 最新稳定版，性能最好 |
| 企业 / 长期项目 | 3.11.x | 长期支持，库兼容性最广 |
| AI / ML 项目 | 3.11+ | better asyncio, typing, faster CPython |
| 接手老项目 | 看 `.python-version` | 尊重项目配置 |
| 数据科学 / 科研 | 3.11 LTS | 大多数科学计算库都完美支持 |

## 包管理：选 uv 还是 pip？

| 特性 | pip | uv |
|------|-----|-----|
| 速度 | 慢 | 10-100x 更快 |
| 依赖解析 | 有时卡住 | Rust 实现，秒解 |
| 兼容性 | pip 原生 | 兼容 pip 命令 |
| 推荐 | 传统项目 | 新项目首选 |

建议：两个都装。`pip` 用于兼容 `requirements.txt`，`uv` 用于日常 `pip install` 加速。

```bash
pip install uv
uv pip install numpy pandas  # 比 pip install 快得多
```

## 虚拟环境：选哪个？

- **venv**（Python 内置）：简单轻量，够用
- **virtualenv**：venv 的增强版，更快，支持更多 Python 版本
- **poetry**：现代依赖管理 + 打包工具，类似 npm/cargo
- **pipenv**：曾经流行，现在维护较少，不推荐新项目

推荐：小项目用 `venv`，正经项目用 `poetry`。

## 国内镜像加速

如果 `pip install` 很慢（<100KB/s），配置清华镜像：

```bash
mkdir -p ~/.config/pip
cat > ~/.config/pip/pip.conf << 'EOF'
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
EOF
```

## 常见问题

### Q: `pyenv install` 下载很慢？
A: 设置镜像：
```bash
export PYTHON_BUILD_MIRROR_URL="https://registry.npmmirror.com/-/binary/python/"
pyenv install 3.12.3
```

### Q: 编译 Python 时报错缺少依赖？
A: 参考 SKILL.md 第四节 Step 2 中对应 OS 的编译依赖安装命令。

### Q: `python` 命令仍然指向系统 Python？
A: 检查 `~/.zshrc` 中 pyenv 初始化是否在 PATH 设置之后。运行 `pyenv init -` 查看输出。

### Q: pip 安装包时权限错误？
A: **永远不要 `sudo pip install`**。确保你用的是 pyenv 管理的 Python（`which python` 应在 `~/.devtools/python/pyenv/` 下）。
