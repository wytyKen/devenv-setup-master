# Java 开发环境配置指南

## 版本管理：SDKMAN

### 为什么用 SDKMAN？

- ✅ 一条命令安装/切换 JDK 版本：`sdk use java 21.0.2-tem`
- ✅ 自动管理 `JAVA_HOME`，无需手动配置
- ✅ 不仅仅是 JDK：Maven、Gradle、Kotlin、Scala、Spring Boot CLI 全都能用 SDKMAN 装
- ✅ 多 JDK 共存，随时切换

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `sdk list java` | 列出所有可安装的 JDK |
| `sdk install java 21.0.2-tem` | 安装 Eclipse Temurin 21 |
| `sdk use java 21.0.2-tem` | 临时切换到该版本（当前 shell） |
| `sdk default java 21.0.2-tem` | 设为默认版本 |
| `sdk current java` | 查看当前使用的版本 |
| `sdk list maven` | 查看 Maven 可用版本 |
| `sdk install maven` | 安装 Maven |
| `sdk install gradle` | 安装 Gradle |
| `sdk upgrade` | 升级 SDKMAN 自身 |

## JDK 发行版怎么选？

| 发行版 | 推荐场景 | 特点 |
|--------|---------|------|
| **Eclipse Temurin** ⭐ | 通用首选 | 开源，Adoptium 维护，社区最广 |
| Amazon Corretto | AWS 云开发 | AWS 官方维护，长期免费支持 |
| Oracle GraalVM | 高性能计算 | 含 Native Image（AOT 编译），性能极致 |
| Zulu | 企业合规 | Azul 发行版，有商业支持选项 |
| Oracle JDK | 不推荐 | 商业许可限制，Temurin 完全替代 |

## JDK 版本怎么选？

| 版本 | 类型 | 推荐场景 |
|------|------|---------|
| **21** ⭐ | LTS | 最新长期支持，建议所有新项目使用 |
| 17 | LTS | 企业主流，大多数框架完全支持 |
| 11 | LTS | 遗留系统维护 |
| 22 | 非 LTS | 尝鲜，不建议生产使用 |

## 构建工具

### Maven vs Gradle

| 特性 | Maven | Gradle |
|------|-------|--------|
| 构建脚本 | XML (`pom.xml`) | Groovy / Kotlin DSL |
| 速度 | 中等 | 快（增量构建 + 缓存） |
| 学习曲线 | 平缓 | 稍陡 |
| 生态 | 极其成熟 | 快速增长 |
| Android | 不推荐 | **官方推荐** |
| Spring Boot | 二选一均可 | 二选一均可 |

建议：新项目优先 Gradle，接手老 Maven 项目就继续用 Maven。

## 环境变量

SDKMAN 自动管理以下变量，**无需手动设置**：
- `JAVA_HOME` → `~/.devtools/java/sdkman/candidates/java/current`
- `PATH` → 自动包含 JDK bin 目录

验证：
```bash
echo $JAVA_HOME
java -version
javac -version
mvn --version
```

## IDE 配置建议

安装 JDK 后，在 IDE 中配置：

**IntelliJ IDEA:**
- `File → Project Structure → SDK` → 选择 `~/.devtools/java/sdkman/candidates/java/current`

**VS Code:**
- 安装 Extension: "Extension Pack for Java"
- `Cmd+Shift+P` → `Java: Configure Java Runtime` → 指向 SDKMAN 路径

**Eclipse:**
- `Eclipse → Preferences → Java → Installed JREs` → Add → 指向 SDKMAN 路径

## 常见问题

### Q: SDKMAN 安装很慢？
A: SDKMAN 默认从 GitHub 下载。国内可以配置代理，或者离线安装候选版本。

### Q: `mvn` 命令找不到？
A: 先确认 SDKMAN 已加载：`source "$HOME/.devtools/java/sdkman/bin/sdkman-init.sh"`，然后 `sdk install maven`。

### Q: 多个 JDK 版本共存的 PATH 问题？
A: SDKMAN 通过符号链接管理，`sdk use java <version>` 后立即生效，无需手动改 PATH。
