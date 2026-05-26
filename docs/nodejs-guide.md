# Node.js 开发环境配置指南

## 版本管理：nvm

### 为什么用 nvm？

- ✅ 每个项目可以有不同 Node.js 版本（通过 `.nvmrc` 文件）
- ✅ 不污染系统 Node（macOS/Linux 系统不建议全局装 Node）
- ✅ 版本切换一条命令：`nvm use 22`
- ✅ 自动切换：在项目目录下自动读取 `.nvmrc` 并切换

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `nvm ls` | 列出已安装的 Node 版本 |
| `nvm ls-remote --lts` | 列出所有 LTS 版本 |
| `nvm install 22` | 安装 Node.js 22.x 最新版 |
| `nvm use 22` | 切换到 22.x |
| `nvm alias default 22` | 设为默认版本 |
| `nvm current` | 显示当前版本 |
| `nvm uninstall 18` | 卸载 18.x |

### 版本选择建议

| 场景 | 推荐版本 | 原因 |
|------|---------|------|
| 日常新项目 | 22 LTS ⭐ | 最新长期支持，V8 引擎性能最好 |
| 企业项目 | 20 LTS | 生态最稳定，大多数 CI/CD 已验证 |
| 接手老项目 | 看 `.nvmrc` | 尊重项目配置 |
| Next.js / Nuxt | 20+ | 这些框架需要较新 Node |

## 包管理器：npm / yarn / pnpm？

| 特性 | npm | yarn | pnpm |
|------|-----|------|------|
| 速度 | 中等 | 快 | **最快** |
| 磁盘效率 | 低（每个项目独立复制） | 中等 | **极高**（全局 store + 硬链接） |
| 严格模式 | 可选 | 默认 | **默认**（幽灵依赖无法访问） |
| 生态兼容 | 原生 | 高 | 高 |
| 推荐 | 小型项目 | 大型 monorepo | **首选推荐** |

建议：三个都全局装。新项目用 pnpm（快 + 省空间），碰到用 yarn 的老项目用 yarn。

```bash
npm install -g yarn pnpm
```

### npm 国内镜像

```bash
npm config set registry https://registry.npmmirror.com
```

或者使用 `nrm` 来管理镜像：
```bash
npm install -g nrm
nrm use npmmirror  # 或 taobao
nrm test           # 测速
```

## 全局工具推荐

| 工具 | 用途 | 安装 |
|------|------|------|
| `typescript` + `ts-node` | TypeScript 开发 | `npm i -g typescript ts-node` |
| `pnpm` | 快速包管理器 | `npm i -g pnpm` |
| `vite` | 前端构建工具 | `npm i -g vite` |
| `eslint` | 代码检查 | `npm i -g eslint` |
| `prettier` | 代码格式化 | `npm i -g prettier` |
| `nodemon` | 自动重启 Node 服务 | `npm i -g nodemon` |

## `.nvmrc` 项目配置

在项目根目录创建 `.nvmrc`：
```
22
```

然后团队成员只需：
```bash
nvm use   # 自动读取 .nvmrc 并切换到对应版本
```

配合 shell 自动切换（在 `.zshrc` 中）：
```bash
# 进入目录时自动 nvm use
autoload -U add-zsh-hook
load-nvmrc() {
  if [[ -f .nvmrc && -r .nvmrc ]]; then
    nvm use
  fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc
```

## 常见问题

### Q: `nvm install` 下载很慢？
A: 设置镜像后重试：
```bash
export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node
nvm install 22
```

### Q: 每次开终端都要 `nvm use`？
A: 设置默认版本：`nvm alias default 22`

### Q: nvm 和 fnm 有什么区别？
A: fnm 是 Rust 实现的 nvm 替代品，更快但生态稍小。如果已经在用 nvm 并且工作正常，不需要换。

### Q: 全局装的包去哪了？
A: `npm root -g` 查看路径。nvm 管理的全局包在 `~/.devtools/nodejs/nvm/versions/node/<version>/lib/node_modules/`。
