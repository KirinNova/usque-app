# 连接稳定性修复（基于 usque-diagnostics.zip）

分析数据：2026-12-13 07:26–12:06，51 次连接请求、26 次重连、22 次失败；在线时间仅占 39%，
35 次有效会话存活中位数 65s。

## 一、传输层（crates/usque-transport）

### 1. Auto 模式下一条传输的拒绝会终止整次连接
`src/recovery_policy.rs` 新增 `RecoveryDecision::is_attempt_terminal`；`src/netstack.rs` 的 h3/h2
竞速与 IPv6/IPv4 竞速改用该判定。

原来 h3 返回 `AUTHENTICATION_FAILED`（401/403）或 `ADDRESS_ASSIGNMENT_INVALID` 时，整次连接判死，
还在握手的 h2 被丢弃。诊断日志里 5 次认证失败、1 次地址分配失败都是这个形态，且紧接着用同一身份重连
h2 就成功——说明这是单条载波被拒，不是账号问题。

现在只有身份/配置/平台类失败（`IDENTITY_INVALID`、`CONFIGURATION_INVALID`、`SOCKET_PROTECTION_FAILED`、
`PHYSICAL_NETWORK_CHANGED`、PIN 系列、`INTERNAL`）终止整次尝试；其余降级为"这条载波输了"。
两条都失败时仍按原聚合规则上报，认证失败依旧是终点。

### 2. 重连不再从 HTTP/3 重新竞速
`src/netstack.rs` 新增 `sticky_reconnect_profile`。

第一次重连固定在刚才承载流量的那条传输上，失败后才回到配置的策略。省掉每次 250ms 抢跑和一次
注定失败的 QUIC 握手；日志里 3 次 h3 重连全部以 401/地址分配失败告终。

### 3. 关闭阶段硬超时
`src/netstack.rs` `ManagedTunnelRuntime::shutdown` 每个被 abort 的任务最多等 2s
（`SHUTDOWN_TASK_BUDGET`），卡在阻塞平台调用里的任务不再拖住工作线程。

## 二、Android（crates/usque-android / Kotlin）

### 4. 原生停止把锁竞争当成失败
`crates/usque-android/src/android_runtime.rs`：`stop()` 重写，新增 `lock_within`。

原来的 `try_lock` 一旦撞上另一个 stop/snapshot 就返回 false（"停止未确认"），5s 等不到线程退出也算失败。
下一次 start 随即拿到 `ERROR_ALREADY_RUNNING`，被 Kotlin 映射为 `ANDROID_RUNTIME_FAILED`——这就是日志里
00:15–00:17、03:43 两次 1–3 分钟"怎么都连不上"的重试风暴。

现在：拿锁有界等待 2s，等线程退出 15s（Java 侧预算 35s），竞争不再等于失败。

### 5. 停止路径上的三个无界等待
- `stop_engine_confirmed` 的订阅下载 join 改为 2s 上限（新增 `join_in_flight_downloads_within`）。
- VPN Gate 目录刷新等待 45s → 5s。
- 顺序调整：即使目录刷新没确认取消，**也一定执行 `android_runtime::stop()`**，
  不再让一个刷新任务把整个 VPN 运行时留在后台。

### 6. Kotlin 侧未确认停止的重试
`UsqueVpnService.awaitNativeStop`：第一次停止未确认时再停一次（15s），而不是直接把整次连接判失败并
留下已退役的运行时。

## 三、未修改 / 已确认为设计如此

- **端点批量竞速里 401 终止整批**：`endpoint_race.rs` 有测试 `automatic_identity_and_client_authentication_failures_remain_global`
  明确要求如此（端点池共享账号，认证失败视为全局）。本次只在"同一身份、不同载波"的竞速里放宽。
- **诊断里 66 次 `NETWORK_CHANGED`**：全部紧跟 `SERVICE_CREATED`，是服务启动时的首次回调，不是网络抖动；
  数量等于服务被重建的次数，属于重试风暴的症状而非独立 bug。

## 四、验证

本仓库改动**未编译验证**（提交环境没有 Rust/Android 工具链），只做了语法解析检查。请在开发机执行：

```sh
cargo test -p usque-transport recovery_policy
cargo test -p usque-transport reconnect_tests
cargo clippy -p usque-transport -p usque-android --all-targets
pwsh -File tool/build_android_rust.ps1 -CargoAction clippy   # android cfg 代码
./gradlew :app:testDebugUnitTest                              # Kotlin
```

回归关注：
- h3 返回 401 后是否仍能由 h2 连上（原来直接失败）；
- 弱网重连是否更快；
- `NATIVE_STOP_UNCONFIRMED` 是否显著减少。

## 五、改名、包名与签名

- 应用名：AetherLink（清单、通知、磁贴、21 种语言、桌面端、商店标题）
- Android 包名：`io.github.kirinnova.aetherlink`（JNI 符号、Kotlin 包路径、macOS bundle id 同步）
- 更新源：指向 `KirinNova/usque-app`，避免下载到上游签名、无法覆盖安装的包
- 签名证书：自签名，`CN=AetherLink, O=KirinNova`，有效期 2026-12-13 → 2526-12-17（500 年），
  RSA-2048，PKCS#12；密钥与密码在仓库 Actions secrets 中，本机副本在 `/root/aetherlink-signing/`

## 六、CI 修复

- `usque-transport`：`sticky_reconnect_profile` 少了一个借用（E0308），补 `&profile`
- rustfmt：两处行宽不合规，按 rustfmt 输出调整
- `tool/release_contract.py`：`app_version` 正则写死了 `Usque`，改为品牌无关
- `dart format`：用 Flutter 3.44.7 配套的 Dart 3.12.2 重新格式化 48 个文件
- Archived Go oracle：fork 缺少上游历史，CI 先 `git fetch` 上游固定的 `UPSTREAM_COMMIT`
- CodeQL：私有仓库未启用代码扫描（需要 GHAS），无 GHAS 时跳过该工作流
