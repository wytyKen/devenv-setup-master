# Go 开发环境配置指南

## 版本管理：官方二进制 + 手动路径

### 为什么不用版本管理器？

Go 没有像 pyenv / nvm / SDKMAN 那样广泛认可的版本管理器。社区方案（gvm、goenv）不够成熟，且 Go 官方推荐直接下载预编译二进制。由于 Go 项目通常固定一个版本数月不换，手动管理路径的负担极低。

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `go version` | 查看当前 Go 版本 |
| `go env GOROOT` | 查看 Go 安装路径 |
| `go env GOPATH` | 查看 Go 工作区路径 |
| `go mod init <module>` | 初始化新模块 |
| `go mod tidy` | 整理依赖 |
| `go build ./...` | 编译当前项目 |
| `go test ./...` | 运行所有测试 |
| `go fmt ./...` | 格式化所有代码 |
| `go vet ./...` | 静态检查 |
| `go install xxx@latest` | 安装 Go 工具 |

### 版本选择建议

| 场景 | 推荐版本 | 原因 |
|------|---------|------|
| 新项目 ⭐ | 1.23.x | 最新稳定版，语言特性最全 |
| 企业项目 | 1.22.x | 前一个稳定版，生态已验证 |
| 接手老项目 | 看 `go.mod` 第一行 | `go 1.xx` 即为项目所需最低版本 |

**版本查看方法：** 项目根目录 `go.mod` 文件第一行如 `go 1.22`。

### GOROOT vs GOPATH

| 概念 | 说明 | 建议值 |
|------|------|--------|
| `GOROOT` | Go 安装目录（编译器 + 标准库） | `~/.devtools/go/current` |
| `GOPATH` | 用户工作区（下载的包 + 编译的二进制） | `~/.devtools/go/gopath` |

**无需手动设置** `GO111MODULE=on`——Go 1.16+ 已默认开启 Module 模式，Go 1.21+ 已移除该环境变量。

### 国内镜像加速

```bash
# Go 模块代理（必配，否则 go mod tidy 极慢）
go env -w GOPROXY=https://goproxy.cn,direct

# 验证
go env GOPROXY  # 应显示 https://goproxy.cn,direct
```

海外用户不需要配置——官方 `proxy.golang.org` 速度正常。

### 常用 Go 工具

```bash
# 代码格式化（自动调整 import 顺序）
go install golang.org/x/tools/cmd/goimports@latest

# 调试器
go install github.com/go-delve/delve/cmd/dlv@latest

# 热重载（开发用）
go install github.com/air-verse/air@latest
```

⚠️ Go 1.21+ **必须**用 `go install xxx@latest` 安装工具，不要用已弃用的 `go get -u`。

### IDE 配置建议

**VS Code:**
- 安装 Extension: "Go" (golang.go)
- `Ctrl+Shift+P` → `Go: Choose Go Environment` → 指向 `~/.devtools/go/current/bin/go`
- 自动启用 `gopls`（Go LSP）

**GoLand / IntelliJ:**
- `Settings → Go → GOROOT` → 选择 `~/.devtools/go/current`
- `Settings → Go → GOPATH` → 设为 `~/.devtools/go/gopath`

### 常见问题

**Q: `go version` 显示的版本不是我想要的那个？**
A: 检查 `which go`——如果指向 `/usr/local/go/bin/go` 或 `/usr/bin/go`，说明系统有另一个 Go 覆盖了 PATH。将 `~/.devtools/go/current/bin` 放到 PATH 靠前位置。

**Q: `go mod tidy` 非常慢？**
A: 检查 `go env GOPROXY` 是否已配为国内镜像。首次 `go mod tidy` 需要下载所有依赖，后续增量很快。

**Q: 想切换 Go 版本？**
A:
```bash
# 下载新版本
# 安装到 ~/.devtools/go/go-<version>/
# 更新软链接
ln -sfn ~/.devtools/go/go-1.22.5 ~/.devtools/go/current
# 验证
go version
```
