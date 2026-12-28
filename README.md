# DoorMgr · iOS 原生门禁

> **项目公告 / V1.1 原生液态玻璃改版**
>
> 一个只做“开锁”的原生 iOS 门禁小工具。**纯黑背景 + iOS 26 系统原生 Liquid Glass + 白色文字与最小状态点**；首页是门禁列表，点进某个门禁后才出现开锁和辅助操作。
>
> - 仓库（Public）：<https://github.com/Qi777i/doormgr-ios>
> - 液态玻璃实现参考：本地拆包分析 `Awe_1.1.1.ipa`（`com.huami.awe`）
> - 平台：iPhone / **iOS 26.0+** / 原生 SwiftUI
> - Bundle ID：`com.q7.doormgr`，桌面显示名：`DoorMgr`
> - 当前版本：`V1.1 (1)`，后续按 `V1.2 / V1.3 …` 小数点递增迭代
> - 产物：GitHub Actions 在 **macOS 26 Intel + Xcode 26.6** 自动构建的**未签名 IPA**，需要用自己的 Apple ID 重签安装

---

## 一、V1.1 改版重点

1. **不再伪造液态玻璃**
   - 删除上一版的 `ultraThinMaterial`、自绘渐变、彩色玻璃、发光阴影和假高光；
   - 删除蓝紫/青/粉渐变背景与彩色卡片；
   - 所有玻璃控件改用 iOS 26 SwiftUI 原生 `.glassEffect(.regular.interactive(), in: ...)`；
   - 背景改为纯黑 `Color.black`，文字只用白色与灰白，控制按钮只用系统中性玻璃。

2. **按 Awe 的写法实现**
   - 拆包 `Awe_1.1.1.ipa` 后确认其二进制调用 `SwiftUI.glassEffect(_:in:)`、`Glass.regular.interactive()`、`GlassEffectContainer(spacing:content:)`、`GlassButtonStyle` / `GlassProminentButtonStyle`；
   - 它最低系统为 iOS 26.0，不是 WebGL、不是 React、不是自绘 Material；
   - 本项目直接使用同一套系统 API，并把最低系统提高到 **iOS 26.0**，由 Xcode 26 编译。

3. **界面形态改成 Awe 式极简**
   - 首页：左上圆形玻璃设置按钮，右上玻璃胶囊（刷新全部 + 日志），下面是巨大的白色 `Doors` 标题；
   - 每个门禁是纯黑背景上的一行：左侧玻璃圆形锁图标、门禁名、绿色小圆点 + `Online` 状态、右侧灰色箭头；不再用彩色卡片包整行；
   - 详情页：左上返回圆形玻璃，右上胶囊（刷新 + 编辑），大标题 + 状态，玻璃胶囊主按钮，2×2 玻璃操作块，连接信息为纯文本行；
   - 设置/编辑/日志同样改为纯黑 + 系统玻璃 + 白色文字，删除了全部彩色色调选择器。

4. **保留多门禁与只开锁**
   - 每个 `DoorProfile` 仍然独立保存 `name / baseURL / token / doorID`；
   - 可添加、编辑、删除任意多个门禁；旧的 `tint` 字段会被解码器忽略，不影响旧配置；
   - 首页没有开锁按钮，点门禁行进入详情后才出现 `Open Door`、`Refresh Status`、`Copy Address`、`Door Logs`、`Edit Config`；
   - 仍然没有上锁按钮。

5. **状态、通知、日志能力保留**
   - 只读 `GET /api/doors/{id}` 状态读取与自动复锁后刷新；
   - 开锁只发一次 `POST /api/doors/{id}/unlock`；
   - 本地通知、触觉反馈、日志按门禁过滤/导出/清空、最多 500 条全部保留；
   - 新增顶部 `arrow.up.arrow.down` 一键刷新所有已配置门禁状态。

6. **构建链路升级**
   - GitHub Actions 使用 `macos-26-intel` 与 `/Applications/Xcode_26.6.app`；
   - XcodeGen 改为直接下载 2.49.1 官方 release 二进制，不再在 Intel 机器上用 Homebrew 从源码编译十几分钟；
   - 源码镜像仍由 `Publish source tree` 自动从 bundle 展开到 `doormgr_ios/`。

7. **模拟桥接保留**
   - `bridge/mock_bridge.py` 仍为零依赖 Python 演示后端，支持 `door-1 / door-2 / door-3`、自动复锁、401/404/429。

---

## 二、这个 App 可以用来干什么

### 2.1 一个入口管理多个门禁

| 场景 | 怎么配置 |
| --- | --- |
| 同一台电脑上的多个门禁 ID | 多行门禁填**同一个地址、同一个令牌**，门禁 ID 分别填 `door-1`、`door-2`、`door-3` |
| 宿舍门 + 实验室门，各有一套桥接 | 每个门禁填各自小主机的地址和令牌 |
| 家里不同房间 / 楼层的门禁控制器 | 每个控制器一张卡片，独立地址、令牌、ID |
| 演示 / 测试 | 启动仓库里的 `mock_bridge.py`，填电脑局域网 IP 和 `demo-token-change-me` |
| 以后接入真实门禁 | 把 Bridge 接到有授权的门禁控制器 API，或用 ESP32/继电器给原控制器一个开门干接点脉冲 |

### 2.2 具体功能清单

- **多门禁列表**：纯黑背景，每行显示玻璃圆形锁图标、名称、状态点与状态文字。
- **新增门禁**：名称（留空自动命名 `Door N`）、地址、令牌、门禁 ID；不再选择卡片色调。
- **编辑/删除门禁**：管理页点一行编辑，右侧垃圾桶删除；删除只删配置，保留日志。
- **开锁**：只发送一次 `POST /api/doors/{id}/unlock`，请求体 `{"source":"ios"}`。
- **刷新状态**：只读 `GET /api/doors/{id}`，显示在线/离线、已上锁/已消磁。
- **复制地址**：把当前门禁的桥接地址复制到剪贴板（不包含令牌）。
- **门禁日志**：只看这个门禁的历史；全局日志页看全部。
- **本地通知**：每次开锁成功/失败都会发一条本地系统通知；失败通知带原因。
- **触觉反馈**：成功/失败/保存/复制用不同触觉反馈。
- **导出日志**：系统分享面板导出纯文本，不含令牌。
- **演示桥接**：仓库带了 `mock_bridge.py`，可模拟自动复锁、限速、404、401。

### 2.3 状态标签含义

| 标签 | 含义 |
| --- | --- |
| `Opening…` | 本门禁的开锁请求正在发送（橙点） |
| `Checking…` | 正在读取状态（灰点） |
| `Failed` | 该门禁最近一次开锁失败，详情页有原因（红点） |
| `Offline` | 桥接返回 `online: false` 或状态读取失败（红点） |
| `Unlocked` | 桥接返回 `locked: false`（磁力锁已释放，绿点） |
| `Online` | 桥接返回 `locked: true` 或在线（绿点） |
| `Not configured` | 地址、令牌或门禁 ID 没填完整，开锁按钮会被禁用（橙点） |
| `Ready` | 配置完整、尚未读取过状态（灰点） |

> “已上锁 / 已消磁”只来自桥接/控制器返回的状态，App 不会凭空猜硬件状态。模拟后端默认 5 秒后自动恢复 `locked: true`。

---

## 三、它不能用来干什么（重要边界）

- **不能直接控制磁力锁**。App 只是发 HTTP 请求；真正断电消磁、恢复磁吸必须由门禁控制器、继电器、ESP32 等硬件完成。App → Bridge 的链路是完整的；Bridge → 真实门禁硬件不在这个仓库里。
- **没有“上锁”按钮**。你的磁力锁是断电消磁 + 液压闭门器自动回弹，开锁只是一次短脉冲；上锁由控制器/硬件延时恢复供电完成。App 不提供上锁、常开、定时开门。
- **不是门禁破解工具**。它不会绕过认证、刷卡、密码、生物识别或控制器权限；只会调用你自己配置的兼容 API，并且每次都要带 Bearer 令牌。请只用于自己拥有或明确授权的门禁设备。
- **不是云端远程门禁系统**。没有账号、服务器、推送后台、iCloud 同步。手机不在桥接局域网时，需自己用 Tailscale/WireGuard 等 VPN 接入，并且 App 里填的地址要能实际访问到；不要把桥接端口直接暴露公网。
- **不提供后台自动开锁、离线队列、定时任务**。开锁只在用户点按钮时发生一次；离开 App 后不会主动发开锁请求。
- **没有 NFC、RFID、二维码、人脸、Apple Wallet、Widget、Live Activity、Apple Watch、Siri 快捷指令**。
- **不是 Android / Web / 桌面 App**。这是 iPhone（`TARGETED_DEVICE_FAMILY=1`）竖屏原生 SwiftUI 工程，最低 **iOS 26.0**；原生玻璃 API 在旧系统上不存在。
- **未签名 IPA 不能直接安装**。仓库没有你的 Apple 签名证书，Actions 只能产出未签名包；需要 Sideloadly、AltStore 等工具用你自己的 Apple ID 重签。
- **令牌不是存进 Keychain**。当前存在 App 沙盒的 `UserDefaults` 偏好设置里（JSON 编码），没有加密/钥匙串保护。不要在共享、越狱或被他人控制的高风险设备上保存生产级密钥；个人演示 / 可信局域网够用，正式安全场景应改成 Keychain + HTTPS + 更强的密钥管理。
- **不是经过安全审计的商业产品**。README 里的限制是真实限制，不构成任何安全保证。

---

## 四、原生液态玻璃实现（以 Awe 1.1.1 为准）

### 4.1 Awe 拆包结论

对 `Awe_1.1.1.ipa`（Bundle ID `com.huami.awe`，版本 1.1.1）的解包结果：

- 原生 SwiftUI App，最低系统 `MinimumOSVersion = 26.0`；
- 编译信息：`DTPlatformVersion = 27.2`、`DTXcode = 2720`、`DTSDKName = iphoneos27.2`；
- 二进制包含 `SwiftUI.glassEffect(_:in:)`、`Glass.regular`、`Glass.interactive()`、`GlassEffectContainer(spacing:content:)`、`GlassButtonStyle`、`GlassProminentButtonStyle`；
- 玻璃形状主要是 `Capsule`、`Circle` 与 `RoundedRectangle`；
- 未发现自绘 WebGL、fake `Material` 或渐变玻璃组件；
- 视觉语言：纯黑背景、白色文字、系统中性玻璃、极少的绿色/红色状态色。

**以后做这个项目，UI 只能按这条路线：**

```swift
// 圆形图标按钮
Image(systemName: "slider.horizontal.3")
    .frame(width: 48, height: 48)
    .glassEffect(.regular.interactive(), in: Circle())

// 胶囊分组按钮
HStack(spacing: 0) { /* icon buttons */ }
    .glassEffect(.regular.interactive(), in: Capsule())

// 自定义大按钮（原生交互玻璃）
Button { ... } label: { /* content */ }
    .buttonStyle(.plain)
    .glassEffect(.regular.interactive(), in: Capsule())
```

### 4.2 V1.1 的落地方式

| 区域 | 实现 |
| --- | --- |
| 背景 | `Color.black.ignoresSafeArea()`，没有任何渐变、光晕或流动色块 |
| 顶部左按钮 | 48×48 圆形原生玻璃 + 白色 SF Symbol |
| 顶部右操作 | 两个无填充按钮放在同一个胶囊玻璃里，`.glassEffect(.regular.interactive(), in: Capsule())` |
| 门禁图标 | 48×48 圆形玻璃，内部白色 `lock.fill`；整行不包卡片 |
| 主操作按钮 | 全宽胶囊原生交互玻璃；开锁中显示白色 `ProgressView` |
| 次操作按钮 | 2×2 布局，每块为 `RoundedRectangle(cornerRadius: 24)` 原生玻璃 |
| 输入框 | 原生玻璃圆角容器 + 透明 `TextField` / `SecureField` |
| 结果/错误 | 原生玻璃圆角容器，仅图标使用绿色/红色，文字保持白色/灰白 |
| 管理/日志 | 纯黑列表、玻璃圆形图标、白色标题、灰白次要信息、细分隔线 |
| 状态色 | 只保留 7px 小圆点和少量图标颜色：绿=在线/已开锁，红=失败/离线，橙=进行中/未配置 |

### 4.3 明确禁止再出现的旧实现

- 不再使用 `ultraThinMaterial`、`thinMaterial`、`regularMaterial` 冒充系统玻璃；
- 不再自绘多层渐变、白色描边、径向高光、彩色外发光或彩色阴影；
- 不再使用蓝紫/青/粉渐变背景；
- 不再提供“卡片色调 / 5 种玻璃颜色”选择器；
- 不再使用 `.design(.rounded)` 的圆体标题；标题使用系统 SF Pro 粗体；
- 不再使用整张着色卡片包住门禁行/日志行。

### 4.4 版本与系统要求

- `project.yml`：`deploymentTarget.iOS = 26.0`，`IPHONEOS_DEPLOYMENT_TARGET = 26.0`；
- 构建 runner：`macos-26-intel`；
- Xcode：`/Applications/Xcode_26.6.app`；
- XcodeGen：官方 release `2.49.1` 预编译包。

---

## 五、界面结构与操作流程

```text
首页（纯黑）
├─ 顶部左：圆形玻璃设置按钮（slider.horizontal.3）
├─ 顶部右：胶囊玻璃（arrow.up.arrow.down + 日志时钟）
├─ 大标题：Doors（系统 SF Pro 粗体，白色）
├─ 门禁行 1：玻璃圆形锁图标 / 名称 / 状态点+状态文字 / 灰色箭头
├─ 门禁行 2 …
└─ Add Door 行：玻璃圆形加号 / 名称 / 副标题
        │
        ▼ 点任意一行
门禁详情页（纯黑）
├─ 顶部左：圆形玻璃返回；顶部右：胶囊玻璃（刷新 + 编辑）
├─ 大标题 + 状态点/状态文字 + 状态详情
├─ 结果横幅（原生玻璃圆角，仅图标带状态色）
├─ 主按钮：Open Door（原生交互玻璃胶囊）
├─ 2×2 辅助操作块（原生玻璃圆角）：
│   ├─ Refresh Status
│   ├─ Copy Address
│   ├─ Door Logs
│   └─ Edit Config
├─ CONNECTION 纯文本信息（地址 / 门禁 ID / 令牌掩码 / 最近检测 / 错误）
└─ 底部说明
```

**为什么首页不放开锁按钮？** 因为现在门禁多了：首页负责“选哪扇门”，详情页负责“对这扇门做什么”。避免误触，也避免首页被很多开锁按钮挤满。

详情页只有“开锁”和只读/辅助操作，**没有上锁按钮**。

---

## 六、多门禁配置

### 6.1 数据模型

```swift
struct DoorProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String       // 显示名称，例如“宿舍门”
    var baseURL: String    // 独立桥接地址，例如 http://192.168.1.20:8787
    var token: String      // 独立 Bearer 令牌
    var doorID: String     // 独立门禁 ID，例如 door-1
}
```

持久化位置：`UserDefaults.standard` 的 `doormgr.doors`（JSON 编码数组），日志在 `doormgr.logs`。旧版单门禁键 `doormgr.baseURL`、`doormgr.token`、`doormgr.doorID`、`doormgr.doorName` 会在首次启动时迁移成第一张卡片。

### 6.2 新安装的默认卡片

全新安装会自带一张“1号门禁”示例卡片：

- 名称：`1号门禁`
- 桥接地址：空（需要你填）
- 访问令牌：`demo-token-change-me`
- 门禁 ID：`door-1`
- 状态：尚未检测时为 `Ready`，刷新成功后显示 `Online`

在地址没填之前，卡片显示“待配置”，详情页会给出提示并禁用开锁按钮。

### 6.3 添加多个门禁

1. 首页点 **添加门禁**；或 门禁管理 → **添加门禁**。
2. 填显示名称（可留空自动命名）。
3. 填桥接地址，例如 `http://192.168.31.88:8787`。
4. 填访问令牌，例如演示令牌 `demo-token-change-me`。
5. 填门禁 ID，例如 `door-1` / `door-2` / `door-3`。
6. 点 **Add Door / Save Changes**。
7. 回首页就能看到新的一行；点进去再开锁。

### 6.4 同一个地址下多个门禁 vs 多个地址

- **同一个桥接、不同门禁 ID**：地址/令牌相同，门禁 ID 不同。例如 `door-1`、`door-2` 都指向 `http://192.168.31.88:8787`。
- **不同桥接/不同电脑**：每个门禁填各自的地址与令牌；手机需能访问到那个地址。
- **改某个门禁的配置不会影响其它门禁**；编辑保存后会清空该门禁旧的快照/错误/结果，避免旧地址的状态误显示。

### 6.5 删除

门禁管理页每行右侧有垃圾桶。某个门禁正在开锁时禁止删除该行。删除只删除该门禁配置和内存状态，**不会删除历史日志**；历史日志仍可在“全部日志”看到，但不再出现在该门禁过滤里（因为门禁已不存在）。

---

## 七、API 契约

App 期望桥接服务实现以下接口。基础地址由每个门禁的 `baseURL` 决定，末尾 `/` 会被忽略。

### 7.1 认证

除 `/api/health` 外，所有 `/api/*` 请求都要带：

```http
Authorization: Bearer <该门禁的 token>
Accept: application/json
```

令牌错误或缺失返回 `401`。令牌不会写进日志或导出文本。

### 7.2 读取门禁状态（只读）

```http
GET {baseURL}/api/doors/{doorID}
Authorization: Bearer {token}
```

200 响应：

```json
{
  "ok": true,
  "door": {
    "id": "door-1",
    "name": "1号门禁",
    "online": true,
    "locked": true,
    "state": "locked",
    "relock_in_ms": 0
  }
}
```

### 7.3 开锁（写操作，只发一次）

```http
POST {baseURL}/api/doors/{doorID}/unlock
Authorization: Bearer {token}
Content-Type: application/json

{"source":"ios"}
```

200 响应示例：

```json
{
  "ok": true,
  "action": "unlock",
  "door": {
    "id": "door-1",
    "name": "1号门禁",
    "online": true,
    "locked": false,
    "state": "unlocked",
    "relock_in_ms": 5000
  }
}
```

App 判定成功的条件：HTTP 2xx 且 JSON 的 `ok == true`。成功后详情页显示“xxx已消磁，约 N 秒后恢复磁吸”，并发本地通知、写日志、触觉成功。

### 7.4 错误状态码映射

| HTTP | App 文案前缀 | 说明 |
| --- | --- | --- |
| 无响应/超时 | 请求超时 | 8 秒请求超时（状态读取 5 秒） |
| 连接失败 | 无法连接桥接服务 | 地址、端口、防火墙、Wi‑Fi |
| 401 | 鉴权失败（401） | 令牌错误 |
| 404 | 门禁不存在（404） | 门禁 ID / 路径错误 |
| 429 | 操作太频繁（429） | 不自动重试，用户稍后再点 |
| 503 | 门禁离线（503） | 控制器/门禁离线 |
| 其它非 2xx | 桥接服务错误（HTTP N） | 显示桥接返回的错误信息 |
| 2xx 但 `ok != true` | 桥接服务错误 | 按失败处理 |
| 非 JSON / 缺字段 | 响应格式错误 | 不会误判成功 |

### 7.5 没有调用的接口

- App **不会**调用 `POST /api/doors/{id}/lock`；
- App 不会调用删除、添加门禁、改配置等写接口；
- App 不会自动解锁、定时解锁；
- 模拟后端也只实现了 App 需要的 `health / doors / door / unlock`。

### 7.6 自动状态刷新

开锁成功且 `relock_in_ms > 0` 时，App 会等待 `relock_in_ms + 450ms` 后调用一次只读状态接口，更新“已消磁 → 已上锁”的显示。读取状态时如果发现 `locked: false` 且 `relock_in_ms > 0`，也会在计时结束后再读一次。没有无限轮询。

---

## 八、使用模拟桥接服务（无需真实门锁）

仓库自带 `bridge/mock_bridge.py`，只用 Python 标准库，无第三方依赖。

### 8.1 启动

在电脑/树莓派/小主机上，进入仓库根目录或 `doormgr_ios/` 后运行：

```bash
python bridge/mock_bridge.py --host 0.0.0.0 --port 8787
```

参数：

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `--host` | `0.0.0.0` | 监听地址；手机要访问电脑就用 `0.0.0.0` |
| `--port` | `8787` | 端口 |
| `--token` | `demo-token-change-me` | Bearer 令牌 |
| `--relock-ms` | `5000` | 模拟自动复锁延时（毫秒） |
| `--rate-limit-ms` | `1000` | 同一门禁两次开锁的最小间隔（毫秒） |

启动后终端会打印：

- 本机健康检查地址 `http://127.0.0.1:8787/api/health`
- 手机应填写的地址 `http://<电脑局域网IP>:8787`
- 令牌
- 演示门禁：`door-1`（1号门禁）、`door-2`（2号门禁）、`door-3`（实验室门）

### 8.2 防火墙与网络

- iPhone 和电脑要在同一个 Wi‑Fi / 局域网（或 VPN 互通）。
- Windows 首次运行可能弹“Windows 安全中心警报”，允许“专用网络”即可；或在防火墙放行 8787/TCP 入站。
- 如果手机访问不了，先在手机浏览器打开 `http://<电脑IP>:8787/api/health`，看到 JSON 才说明网络可达。
- 不要把 8787 直接映射到公网。

### 8.3 App 里填什么

| 字段 | 示例 |
| --- | --- |
| 显示名称 | `1号门禁` |
| 桥接地址 | `http://192.168.31.88:8787`（换成你电脑的局域网 IP） |
| 访问令牌 | `demo-token-change-me` |
| 门禁 ID | `door-1`（也可以 `door-2`、`door-3`） |

### 8.4 模拟后端行为

- 默认三个门禁都在线、初始 `locked: true`；
- 开锁后 `locked: false`，`relock_in_ms` 从 5000 递减；
- 5 秒后自动变回 `locked: true`；
- 同一门禁 1 秒内连续开锁返回 `429` + `retry_after_ms`；
- 错误令牌返回 `401`；
- 不存在的门禁 ID 返回 `404`；
- `GET /api/health` 无需令牌，返回 `{"ok": true, "mode": "mock", ...}`。

> `mock_bridge.py` 只是软件模拟，不会操作任何 GPIO、继电器或真实磁力锁。

### 8.5 手工测试 API（可选）

健康检查：

```bash
curl -i http://127.0.0.1:8787/api/health
```

读状态：

```bash
curl -i \
  -H "Authorization: Bearer demo-token-change-me" \
  http://127.0.0.1:8787/api/doors/door-1
```

开锁（只发一次）：

```bash
curl -i -X POST \
  -H "Authorization: Bearer demo-token-change-me" \
  -H "Content-Type: application/json" \
  -d '{"source":"ios"}' \
  http://127.0.0.1:8787/api/doors/door-1/unlock
```

---

## 九、安装未签名 IPA（Windows + iPhone）

GitHub Actions 的 `Build Doors IPA` 运动会产出未签名包。下载并解压 artifact `DoorMgr-unsigned-ipa` 后得到：

- `DoorMgr-unsigned.ipa`
- `DoorMgr-unsigned.ipa.sha256`

### 9.1 用 Sideloadly 重签（推荐流程）

1. 在 Windows 安装 Sideloadly，以及它需要的 Apple Mobile Device 支持 / iTunes 组件。
2. 用数据线连接 iPhone，解锁并在手机上点“信任此电脑”。
3. 打开 Sideloadly，把 `DoorMgr-unsigned.ipa` 拖进去。
4. 填写你自己的 Apple ID（免费账号即可，不需要付费开发者账号）。
5. 点 Start，输入 Apple ID 密码 / 双重认证验证码，等待签名安装完成。
6. 在 iPhone `设置 → 通用 → VPN 与设备管理` 里信任你的开发者证书。
7. iOS 26 及以上如提示开发者模式，到 `设置 → 隐私与安全性 → 开发者模式` 打开并按提示重启。
8. 免费 Apple ID 签名通常 **7 天过期**，到期后需要重新签名安装；可用 AltStore / SideStore 续签。

### 9.2 安装后第一次打开

1. App 首次启动会请求本地通知权限，允许后前台也能弹横幅。
2. 首次连接局域网服务时 iOS 会弹“本地网络”权限，选择允许。
3. 进入首页 → 点“1号门禁”卡片 → 右上角编辑 / “编辑配置”。
4. 填桥接地址、令牌、门禁 ID，保存。
5. 回详情页：会先自动读取状态；点“开锁”发送一次请求。
6. 在 `开锁日志` 里查看成功/失败、HTTP 状态、耗时。

### 9.3 为什么不是已签名 IPA？

- 签名需要你的 Apple Developer 证书 / 描述文件 / 私钥；
- 仓库和 Actions 没有、也不应该包含这些敏感凭据；
- 所以工作流只做无签名 Release 构建，把 `Payload/DoorMgr.app` 打成 IPA。

---

## 十、构建与仓库结构

### 10.1 仓库里有什么

```text
doormgr-ios/
├── README.md                         # 本公告
├── doormgr-ios-bundle.zip            # 完整原生工程源码包（Actions 的构建输入）
├── .github/workflows/
│   ├── build-ipa.yml                 # 解压 bundle → XcodeGen → 无签名构建 → IPA artifact
│   └── publish-source.yml            # 把 bundle 解压成仓库里的 doormgr_ios/ 源码镜像，方便浏览器查看
└── doormgr_ios/                      # 由 publish-source 自动生成的源码镜像（可读）
    ├── project.yml                   # XcodeGen 工程描述
    ├── README.md                     # 同一份公告
    ├── DoorMgr/
    │   ├── DoorMgrApp.swift          # App 入口 + 本地通知代理
    │   ├── Models/
    │   │   ├── DoorProfile.swift     # 多门禁配置模型
    │   │   └── DoorLog.swift         # 日志/结果模型
    │   ├── Services/
    │   │   ├── DoorService.swift     # unlock + 只读状态请求 + 错误映射
    │   │   └── AppStore.swift        # 多门禁、状态、日志、通知、迁移
    │   ├── Views/
    │   │   ├── Theme.swift           # 纯黑/白色主题 + 原生玻璃实现说明 + 按压反馈
    │   │   ├── ContentView.swift     # 首页：纯黑列表 + 系统玻璃图标/顶部胶囊
    │   │   ├── DoorDetailView.swift  # 详情：原生玻璃胶囊主按钮 + 2×2 操作块
    │   │   ├── DoorEditorView.swift  # 添加/编辑：原生玻璃输入槽 + 胶囊保存
    │   │   ├── DoorStatusPresentation.swift # 状态文字/状态点映射
    │   │   ├── SettingsView.swift    # 门禁管理：黑底行 + 玻璃圆形图标
    │   │   └── LogsView.swift        # 日志：黑底行 + 玻璃圆形状态图标
    │   └── Resources/Assets.xcassets # App 图标
    └── bridge/mock_bridge.py         # 零依赖模拟桥接服务
```

> 说明：因为最初是通过 GitHub 网页上传完整 zip 的方式建立仓库，`doormgr-ios-bundle.zip` 是 Canonical（权威）输入；`publish-source.yml` 会在每次 bundle 更新后自动把它解压到 `doormgr_ios/` 供浏览器直接阅读源码。构建工作流读取的也是 bundle。若你要改代码，请改本地 `doormgr_ios/` 后重新打 zip 上传，而不是只改镜像里的文件（只改镜像不会自动回写 bundle）。
>
> 本地开发目录和 bundle 内根目录相同，因此本地 `doormgr_ios/README.md` 与仓库根 `README.md` 内容一致。

### 10.2 本地构建（需要 macOS 26 + Xcode 26）

```bash
cd doormgr_ios
brew install xcodegen
xcodegen generate --spec project.yml
open DoorMgr.xcodeproj
```

命令行无签名构建：

```bash
set -o pipefail
xcodebuild \
  -project DoorMgr.xcodeproj \
  -scheme DoorMgr \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  DEVELOPMENT_TEAM="" \
  build
```

### 10.3 GitHub Actions 自动构建

`Build Doors IPA` 工作流：

1. `actions/checkout@v4` 取仓库；
2. 解压 `doormgr-ios-bundle.zip` 到 `project/`；
3. 校验 `project/project.yml` 与 `project/DoorMgr/DoorMgrApp.swift` 存在；
4. 在 `macos-26-intel` 上选择 `/Applications/Xcode_26.6.app`；
5. 下载 XcodeGen 2.49.1 官方预编译 release zip 并安装到 `/usr/local`；
6. `xcodegen generate --spec project.yml`；
7. `xcodebuild` 使用 iOS 26 SDK 对 `iphoneos` 做 Release 无签名构建；
8. 找 `Release-iphoneos/*.app`，放进 `Payload/`，`zip` 成 `DoorMgr-unsigned.ipa`，生成 `.sha256`；
9. 上传 artifact `DoorMgr-unsigned-ipa`（保留 30 天）；
10. 失败时上传 `DoorMgr-build-log`。

触发方式：

- push 到 `main` 且改动包含 `doormgr-ios-bundle.zip` 或构建工作流；
- 或到仓库 Actions 页面手动 `Run workflow`。

### 10.4 更新 bundle 的流程

1. 本地修改 `doormgr_ios/` 源码；
2. 把 `doormgr_ios/` 里的 `project.yml`、`DoorMgr/`、`bridge/`、`README.md` 等打包成 zip（不要把 `.github`、`liquid_glass_*` 参考文件打进去；zip 根目录要能直接看到 `project.yml`）；
3. 覆盖上传为仓库根目录的 `doormgr-ios-bundle.zip`；
4. 等 `Build Doors IPA` 和 `Publish source tree` 两个 Actions 完成；
5. 下载新的 `DoorMgr-unsigned-ipa` artifact。

---

## 十一、通知、日志与结果细节

### 11.1 本地通知

- 使用 `UNUserNotificationCenter`，启动时请求 `.alert / .sound / .badge`；
- 每次开锁成功/失败后立即发一条本地通知（`trigger: nil`）；
- 前台也显示：`willPresent` 返回 `[.banner, .list, .sound]`；
- 成功内容：标题“开锁成功”，正文“xxx已消磁，约 N 秒后恢复磁吸”或“xxx已收到开锁指令”；
- 失败内容：标题“开锁失败”，正文“原因：<具体原因>”；
- 如果用户拒绝通知权限，App 内结果横幅、日志、触觉仍然正常工作。

### 11.2 日志字段

```swift
struct DoorLog: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let doorID: String
    let doorName: String
    let success: Bool
    let title: String
    let detail: String
    let httpStatus: Int?
    let durationMs: Int?
    let profileID: UUID?    // 对应哪张门禁卡片，旧日志可为 nil
    let endpointHost: String? // 只记录主机[:端口]，不记录令牌/完整 URL
}
```

- 最多 500 条，超出删最旧；
- 导出格式：`ISO8601 时间 | 门禁名称 (ID) | 成功/失败 | 标题 | 详情 | bridge 主机 | HTTP 状态 | 耗时ms`；
- 不记录请求头、令牌、请求体以外敏感信息；
- 只读状态刷新**不写开锁日志**，只有“开锁”尝试会写；
- 清空操作不可恢复。

### 11.3 结果横幅

详情页在最近一次开锁后显示玻璃横幅：

- 成功：绿色调 + 对勾图标 + “开锁成功” + 消磁/复锁说明；
- 失败：红色调 + 叉号图标 + “开锁失败” + 完整原因；
- 从顶部滑入淡入，按门禁独立保存（切到别的门禁不会串结果）。

---

## 十二、安全与隐私

- **无第三方 SDK、无统计、无广告、无账号、无云同步**。
- App 只主动访问你在门禁配置里填写的地址。
- **明文 HTTP**：本地演示桥接是 HTTP；`Info.plist` 允许本地网络访问（`NSAllowsLocalNetworking = true`）。局域网内令牌以明文 Bearer 传输；不可信 Wi‑Fi 下可能被嗅探。正式部署请用 HTTPS 反向代理或可信 VPN。
- **不把端口暴露到公网**。远程访问请用 Tailscale / WireGuard 等组网；App 没有内置 VPN。
- **令牌存 `UserDefaults`**：在 App 沙盒内，未使用 Keychain。设备未越狱且无他人共享时是常见本地做法，但不是强安全存储；不要保存你生产环境的超级密钥。
- **界面不完整显示令牌**：管理页/详情页只显示“令牌已保存”或掩码 `••••••••••••`。
- **复制地址**只复制 `baseURL`，不带令牌。
- **日志导出**不含令牌，桥接只记录 host[:port]。
- **通知**是本地通知，不走 APNs，不上传服务器。
- **本地网络权限**只在首次访问 LAN 地址时由系统询问；拒绝后无法访问局域网服务。
- **门禁安全边界**：只用于自有或明确授权的设备；不要用于绕过任何门禁系统或非法进入。

---

## 十三、真实磁力锁还需要什么？

当前 App → Bridge(mock) 的完整链路已通，但 **Bridge → 真实门禁/磁力锁仍未接**。现实有两种方案：

1. **门禁控制器/管理平台有官方授权的 HTTP API**：写一个真正的 Bridge 服务（替换 mock），把 `/api/doors/{id}/unlock` 转成上游 API 调用，并保留令牌认证、限速、日志和失败码映射。
2. **门禁没有可用网络 API**：使用 ESP32 或合规继电器模块，给原门禁控制器的“出门按钮”输入端一个干接点脉冲（或按电气规范控制磁力锁电源），由控制器/硬件定时恢复。门禁控制器和继电器侧必须实现失效安全（fail-safe）的自动复锁。

App 点一次“开锁”只发一次 HTTP 请求；**延时和自动复锁必须在控制器/硬件侧完成**，不能依赖手机保持在线。

> 接线、电源、继电器容量、干接点隔离等请按你的门禁控制器说明书和电气规范操作；本仓库只提供软件接口，不对硬件接线安全负责。

---

## 十四、常见问题（FAQ）

**Q1：为什么首页没有开锁按钮？**
A：这是刻意设计。首页负责选门禁，门禁行只是入口；点进去才出现该门禁的操作按钮。这样可管理很多门禁，也减少误触。

**Q2：怎么添加第二个门禁地址？**
A：首页或门禁管理页点 `Add Door`，在编辑页填另一个地址、令牌、门禁 ID 和名称，保存即可。每个门禁互相独立。

**Q3：同一个电脑后端有 `door-1`、`door-2`、`door-3`，要建三个门禁吗？**
A：对。三个门禁填相同地址和令牌、不同门禁 ID；也可以只建你用得到的门禁。

**Q4：为什么没有上锁按钮？**
A：你的磁力锁是断电消磁、由门禁控制器/继电器定时恢复供电重新磁吸，液压闭门器负责关门；App 只负责发起一次消磁脉冲。没有上锁按钮是产品边界，不是遗漏。

**Q5：点开锁后通知收到了，但 App 显示 `Offline`？**
A：开锁 POST 成功、随后的自动 GET 状态可能失败（桥接临时断开/令牌失效/超时）。看详情页 `CONNECTION` 里的错误原因，点 `Refresh Status` 重试。

**Q6：为什么显示 `Unlocked` 过几秒又变 `Online`？**
A：正常。自动复锁后 App 在 `relock_in_ms + 450ms` 后读取状态并刷新。也可以手动点 `Refresh Status` 立刻看最新状态。

**Q7：提示“无法连接桥接服务”怎么办？**
A：确认电脑/小主机开着、mock_bridge 正在运行、手机和电脑同 Wi‑Fi、地址 IP 和端口正确、Windows 防火墙允许专用网络入站、手机浏览器能打开 `/api/health`。

**Q8：提示 401 / 404 / 429 / 503？**
A：401=令牌不一致；404=门禁 ID 不存在；429=同一门禁 1 秒内点太快，稍等再点；503=桥接报告门禁离线。错误原因会显示在结果横幅和日志里。

**Q9：App 能在外网远程开锁吗？**
A：它只访问你在门禁配置里填的地址。若该地址经 VPN/Tailscale 可达，就能；直接填公网端口也可以但**非常不推荐**，因为没有内置 HTTPS/防重放，明文令牌会暴露。本 App 不是云服务。

**Q10：IPA 安装时提示未签名 / 无法验证？**
A：Actions 产物是 unsigned。用 Sideloadly/AltStore 以你的 Apple ID 重签；免费账号 7 天过期。

**Q11：上架 App Store 吗？**
A：不。这是自用/演示/授权的原生壳工程，没有上架。App Store 也需要付费开发者账号、签名、隐私清单与审核。

**Q12：支持 iPad / 横屏 / Android 吗？**
A：当前工程只面向 iPhone 竖屏（`TARGETED_DEVICE_FAMILY=1`、仅 Portrait）。想支持其它平台需自己改 `project.yml` 和布局。

**Q13：为什么现在没有卡片颜色和渐变背景？**
A：V1.1 按 Awe 的原生系统玻璃重做，只保留纯黑背景、白色文字、中性系统玻璃和极小的状态点颜色。旧的 `tint` 字段已从模型删除，但旧 JSON 中多余的 `tint` 会被自动忽略。

**Q14：现在的液态玻璃是什么实现？**
A：iOS 26 SwiftUI 原生 `.glassEffect(.regular.interactive(), in: ...)`，不是 `ultraThinMaterial`，不是 WebGL，也不是自绘渐变。参考对象是本地 `Awe_1.1.1.ipa`；拆包确认它使用 `glassEffect`、`Glass.regular.interactive()`、`GlassEffectContainer`，最低 iOS 26。

---

## 十五、已知限制 / 下一步方向

- 真实 Bridge 到门禁控制器/ESP32 继电器还需按你的硬件补；
- 令牌改存 Keychain、支持 HTTPS 证书固定、支持多设备同步/加密备份尚未做；
- 还没有 Widget、锁屏实时活动、快捷指令、Apple Watch；
- 状态自动刷新只针对 `relock_in_ms` 窗口一次，不做后台常驻轮询；
- 日志最多 500 条，无分页；导出是纯文本，不是 CSV/JSON；
- 没有图标选择器，门禁图标统一为锁形；
- 没有团队权限、多用户、审计服务器；
- 公开仓库目前以 `doormgr-ios-bundle.zip` 为构建真相，源码镜像 `doormgr_ios/` 由 Actions 自动生成，贡献者请按第 10.4 节改 bundle。

---

## 十六、致谢与许可

- 液态玻璃实现参考：用户提供的本地 `Awe_1.1.1.ipa`（`com.huami.awe`）拆包分析；确认使用 iOS 26 SwiftUI 原生 Liquid Glass API。
- 早期版本曾参考 [bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass) 的 WebGL 设计概念，但 V1.1 已完全移除相关自绘方案，不再使用其代码或视觉配色。
- 本项目为原生 SwiftUI 实现；本仓库自身暂未额外附加 LICENSE 文件，若需再分发/商用请先与仓库所有者确认。
- 图标使用 SF Symbols；模拟桥接只用 Python 标准库。

---

**一句话：纯黑背景、系统原生液态玻璃、首页选门禁 → 点进去 → 点 Open Door；多个门禁多个地址，只开锁不上锁。**
