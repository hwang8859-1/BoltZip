# BoltZip 兼容版与高版本差异及移植报告

## 一、核对基线与结论

2026-12-01 已读取项目运维指引并执行 `git fetch origin`。兼容版基线为 `legacy/macos-12` 的 `3bab0c3`（0.9.3）；高版本基线为 `dev-1.0.7` 的 `6149e48`。后者的正式功能版本为 1.0.6，1.0.7 分支目前增加的是展示文档。

兼容版原先仅回补了早期启动、HUD 布局和冷启动 URL 修复，未包含 1.0.2—1.0.6 的大部分新增能力。本轮以高版本当前代码为准同步核心、CLI、桌面交互、Finder 与配套测试，形成 0.9.4（build 13）候选版；macOS 12.0+、ARM/Intel 双架构及旧系统原生界面继续保留。

本地开发分支为 `codex/legacy-feature-parity-20261201`，基于兼容版创建独立工作树。高版本功能代码和历史发布分支保持原样；发布阶段仅在活跃开发分支同步兼容版版本说明和下载入口。2026-12-02 根据用户授权进入正式发布流程。

## 二、功能差异与移植范围

| 功能 | 兼容版 0.9.3 | 高版本当前能力与本轮移植结果 |
| --- | --- | --- |
| 大文件处理 | 多种流程整文件缓冲 | ZIP、加密 ZIP、TAR 及压缩流采用分块 I/O；保留多核调度、实际字节进度、暂停和取消 |
| 符号链接 | 未形成统一创建和恢复选项 | 创建时保留、解压时恢复，并拦截越界目标与中间目录链接穿越 |
| ZIP 容器与内容识别 | 主要按扩展名识别常见归档 | 按文件内容识别；支持 JAR/APK/IPA/EPUB/WHL 等 ZIP 容器与改名归档 |
| ZIP/JAR/APK 编辑 | ZIP 原地增删、重命名、建目录 | 新增 UTF-8/UTF-16 文本编辑、文件替换和注释；保留后缀、位置、Store 状态和未修改载荷，按原压缩/加密策略保存 |
| 7z 创建 | 普通 7z，能力与进度有限 | 流式创建、级别和线程控制；AES-256 数据加密与文件名加密 |
| 7z 分卷 | 未支持完整读写流程 | 创建、任意卷打开、预览、解压和校验；自动找卷、缺卷提示与源卷保护 |
| 7z 编辑 | 只读 | 支持非分卷普通、固实和加密 7z 的增删、重命名、替换、建目录及文本编辑；分卷保持只读 |
| RAR | 静态 libarchive 基础读取 | 内置 7-Zip 补足加密 RAR4/5、旧式固实归档、硬链接与缺卷处理 |
| 损坏 ZIP 恢复 | 完整性检查，缺少恢复工作流 | 中央目录损坏时回退扫描本地文件头；恢复可验证条目到新 ZIP，覆盖 Data Descriptor、加密和残存分卷；独立菜单和受损包跳转提示 |
| 单文件压缩流 | 以读取及 TAR 包装为主 | 在桌面端和 CLI 创建独立 Gzip/XZ；Gzip 保存安全的原始文件名 |
| 输入筛选与逐项压缩 | Mac 垃圾文件过滤 | 增加 glob 排除与按输入逐项压缩 |
| 包内预览与嵌套归档 | 基础 Quick Look | 流式临时文件、预览大小上限、选中项预览刷新、嵌套归档进入/返回和临时文件清理 |
| 拖出和导出 | 缺少完整 Finder 文件承诺流程 | 单项及批量拖出；目录在目标卷暂存后发布；导出选中项为新 ZIP，并支持密码重试 |
| Finder 与批量操作 | 基础快捷动作 | 多包解压、完整性校验、逐项 ZIP、指定解压位置及四语菜单 |
| 应用内更新 | 无 | 定时检查、ETag、跳过版本、校验和下载与已有文件保护；兼容版限定 0.9.x Universal DMG |
| 界面与 Dock | 早期布局与图标 | 欢迎页紧凑布局、模块开关、默认解压偏好、图标风格/动画和退出后 Dock 图标保留 |
| CLI | `a/x/l/t/bench/engines` 等基础命令 | 增加平铺解压、包内编辑、注释、符号链接选项、JSON、TTY 进度、安全密码输入、`recover` 与 `mcp` |
| MCP | 无 | stdio JSON-RPC 服务提供压缩、解压、批量压缩、批量解压、列表、校验、ZIP 恢复 7 项工具；桌面菜单提供配置复制入口 |

高版本曾开发后又移除的钥匙串密码存储、保存压缩预设和批量格式转换不在本轮恢复范围，沿用其当前精简工作流。密码仅按现有会话流程保留在内存。

## 三、高版本近期修复及兼容版覆盖

| 问题 | 高版本证据 | 本轮结果与回归依据 |
| --- | --- | --- |
| 解压失败、密码错误或取消时覆盖已有文件 | `10e5f2c`、`2cdab74` | 同步暂存发布、文件/目录冲突处理及回滚；ArchiveReliabilityTests |
| 同名输入丢失、重复 ZIP 条目解错、解码长度异常 | `2cdab74`、1.0.2—1.0.4 核心 | 按条目载荷读取、聚合容量及实际解码大小校验；BoltZipCoreTests |
| 解压或 Finder 替换目录误删源包/源分卷 | `29de035`、`df6dcae` | 保护源路径及其祖先目录，拖出先暂存再发布；ArchiveReliabilityTests、AppReliabilityTests |
| “保留两份”编号与归档原有目录名相撞 | `df6dcae` | 先预留归档顶层名称再分配编号；ArchiveReliabilityTests |
| 选中项导出覆盖源归档且无法重试密码 | `df6dcae` | 导出事务、源卷保护与统一密码目的对象；核心和 App 回归 |
| 7z 进度虚假、级别/线程未生效、取消残留 | `00d2112`、`590c7f6` | 同步流式和字节进度、控制钩子及提交保护；SevenZipVolumeTests、ArchiveReliabilityTests |
| 加密条目替换未验证原密码，带前后缀 ZIP 编辑丢附加数据 | `826599f` | 密码校验与只读保护；ApplicationPackageEditingTests |
| RAR 缺卷、加密/固实读取和硬链接问题 | `c4acad9`、`29de035` | 使用同版本双架构 7-Zip 补足读取能力；RARCompatibilityTests、RARVolumeReliabilityTests |
| 非普通文件误探测，改名归档和外层流格式误判 | `57e802c`、`00e787f`、`b69deb6` | 内容探测、普通文件检查和包装流保留；ArchiveReliabilityTests |
| 超大 CLI 分卷参数导致整数溢出崩溃 | `df6dcae` | 带溢出检查的大小解析，并用包内 CLI 回归 |
| JSON/重定向输出仍弹阻塞 TTY 密码提示 | `86583d8` | 同步非交互保护和 `--password-stdin`；包内 CLI 回归 |
| ZIP 修复扫描误识别嵌套载荷、缺中间卷或越界路径 | 1.0.5 当前恢复实现 | 同步验证和跳过规则；ZipRecoveryTests |
| 7z 编辑产生文件祖先冲突，Gzip 文件名越界 | 1.0.5 当前编辑和单流实现 | 同步路径检查及 basename 规范化；SevenZipEditingTests、StandaloneStreamAndExclusionTests |
| 自动更新计时、版本解析和下载覆盖问题 | `78eecd5` | 同步原修复，并增加兼容轨和 Universal 包筛选；AppReliabilityTests、LegacyCompatibilityTests |
| 预览临时文件、状态栏开关、多包 Finder 操作与窗口激活 | 1.0.1—1.0.3 App 修复 | 同步当前工作流，同时保留兼容分支既有 HUD 递归防护 |

## 四、兼容性专门适配

1. 维持 `swift-tools-version: 6.0`、`.macOS(.v12)` 和原有 Universal 静态压缩库；继续静态链接 libarchive 与 libiconv。
2. 将 macOS 13 才可用的锁改为兼容分支的 `BoltLockedBox`；以 ObservableObject/Published 实现状态通知，并将内嵌 HUD 变化传递给工作区。
3. 复用 macOS 12 的 WindowGroup 与 AppKit 设置/关于窗口；工具栏条件放入普通 View，避免旧系统不支持的 ToolbarContent 条件构建。
4. 对玻璃、滚动栏、背景、菜单、键盘、图标动效和 HUD 尺寸 API 作可用性分流；26+ 保留原生玻璃，旧系统使用原生控件和纯色表面。
5. 保留旧系统 libarchive 的 UTF-8 locale 与路径处理，避免中文名称回归。
6. 高版本内置 7-Zip 只有 ARM64。本轮校验同版本官方二进制和源码 SHA-256，使用原始源码构建 macOS 12 Intel 版本，再组合成 Universal。提供 `Scripts/build_universal_sevenzip.sh` 复现，并保留完整许可与来源说明。
7. 应用、CLI、7-Zip、FinderSync 和 Dock 插件均输出双架构；始终生成经典 ICNS 以供旧系统使用。签名继续由内到外，保留 Finder 扩展沙盒权限。
8. 新增 `Scripts/verify_compatibility.sh` 和兼容分支 CI，检查实际二进制的双架构、最低系统要求和动态依赖。

## 五、验证与交付

| 验证 | 结果 |
| --- | --- |
| ARM 原生完整回归 | 109 项通过：核心 93、App 16，0 失败 |
| Intel XCTest（Rosetta 显式执行） | 109 项通过：核心 93、App 16，0 失败 |
| 包内 ARM/Intel CLI | 两种架构均通过版本、引擎、AES ZIP、文件名加密 7z 分卷、Gzip/XZ、ZIP 恢复、大小溢出与无交互密码验证 |
| 包内 ARM/Intel MCP | 两种架构均通过 stdio 初始化和 7 项工具发现 |
| Universal 与最低系统要求 | App、CLI、7-Zip、FinderSync、Dock 插件均包含双架构；均满足 macOS 12.0 或更早最低版本 |
| 签名及资源 | 严格深度签名、Finder 扩展沙盒权限、三份 Plist 和旧系统 ICNS 检查通过 |
| Finder URL 回归 | 压缩、解压、加密密码提示、冷/热启动和 ZIP 修复入口通过；崩溃日志 0 → 0 |
| 实际候选 DMG | 完整性与 SHA-256 通过；从只读挂载包运行回归，得到 `VERIFY_RELEASE_ALL_OK (v0.9.4)` |
| 静态检查 | `git diff --check`、脚本语法、四语展示键位和个人路径泄漏检查通过 |

Intel 测试通过 `arch -x86_64 xcrun xctest <bundle>` 显式运行，避免宿主架构测试助手加载跨架构包。

发布前候选制品已另存：`dist/BoltZip-0.9.4-candidate-20261201-macOS-universal.dmg`（13,070,130 字节）。SHA-256：`9b0f87738edbd66e426ff96f9002adf7f176933eab4aef7573a7a606a8bf761d`，同目录 `BoltZip-0.9.4-candidate-20261201-SHA256SUMS.txt` 可直接校验。代码已经按核心、7z/RAR、恢复、MCP、CLI、App、构建及文档主题本地提交。正式制品以 [GitHub v0.9.4 Release](https://github.com/hwang8859-1/BoltZip/releases/tag/v0.9.4) 及其 `BoltZip-0.9.4-SHA256SUMS.txt` 为准，重新从干净提交构建和验收。

本机运行环境为 Apple Silicon 上的当前 macOS。编译可用性检查、Mach-O 最低系统版本检查及 Rosetta 验证不能替代 macOS 12/13 和真实 Intel 机器验收；该设备覆盖作为发布前验证事项保留。APK 签名/安装验证、分卷 7z 原地编辑和 ZIP 附加封装数据的可写支持沿用高版本既有边界。
