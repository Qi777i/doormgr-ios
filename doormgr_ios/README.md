# Doors · DoorMgr iOS

> **项目公告 / v2.0.0 改版**
>
> 一个只做“开锁”的原生 iOS 门禁小工具：**首页是长方形液态玻璃门禁卡片列表，点进某一张卡片后，才出现开锁和辅助操作按钮。** 每个门禁都有自己独立的桥接地址、访问令牌、门禁 ID、名称与卡片色调。
>
> - 仓库（Public）：<https://github.com/Qi777i/doormgr-ios>
> - 液态玻璃设计参考：[bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)（React 19 + WebGL2，MIT）
> - 平台：iPhone / iOS 16.0+ / 原生 SwiftUI
> - Bundle ID：`com.doormgr.shell`，桌面显示名：`Doors`
> - 当前版本：`2.0.0 (2)`
> - 产物：GitHub Actions 自动构建的**未签名 IPA**，需要用自己的 Apple ID 重签安装

---

## 一、这次改版改了什么

1. **整个界面换成液态玻璃风格**
   - 深色流动光晕背景；
   - 所有卡片、按钮、输入框、日志行都使用半透明材质、有色玻璃染色、透镜式径向高光、亮边描边、顶部细高光、彩色外发光和阴影；
   - 按钮和门禁卡片按压缩放带弹簧动画；
   - 不再使用旧版“暗色实心大卡片 + 大圆开锁键”。

2. **首页不再是开锁页**
   - 首页只显示品牌标题、门禁数量摘要、**长方形门禁卡片列表**、添加门禁按钮、日志入口；
   - 首页卡片上**没有开锁按钮**，点卡片进入门禁详情；
   - 门禁卡片可以有很多张，向下滚动列表。

3. **点进卡片后才出现操作按钮**
   - 详情页主按钮：**开锁**（长方形玻璃按钮）；
   - 辅助按钮组：**刷新状态、复制地址、门禁日志、编辑配置**；
   - 顶部还有返回、编辑；
   - 依然**没有“上锁”按钮**。

4. **真正的多门禁**
   - 每个门禁都是独立的 `DoorProfile`：`name / baseURL / token / doorID / tint`；
   - 可添加、编辑、删除任意多个门禁；
   - 不同门禁可以指向不同电脑/小主机/网关，也可以指向同一桥接下的不同门禁 ID；
   - 开锁中、状态检测中、上次结果、状态快照、错误信息都按门禁独立保存。

5. **旧配置自动迁移**
   - 如果你装过旧版并保存过全局 `bridgeURL / token / doorID / doorName`，新版首次启动会把它们迁移成第一张门禁卡片；
   - 旧版日志没有 `profileID` 也能正常解码，会显示在“全部日志”里。

6. **状态检测与自动刷新**
   - 新增只读的 `GET /api/doors/{id}` 状态读取；
   - 进入详情页时会自动读一次状态；
   - 开锁成功后，如果桥接返回 `relock_in_ms > 0`，会在预计复锁时间后自动再读一次状态（只读，不会下发起锁指令）；
   - 失败或连接异常会明确显示原因。

7. **日志升级**
   - 每条日志记录时间、门禁名称、门禁 ID、成功/失败、详情、HTTP 状态、耗时、桥接主机（不含令牌）；
   - 支持按门禁过滤、导出文本、清空全部或只清空某个门禁；
   - 最多保留最近 500 条。

8. **公告与文档重写**
   - 就是你正在看的这份 README；
   - 新增零依赖 Python 模拟桥接服务 `bridge/mock_bridge.py`，方便没有真实门锁的人直接体验 App。

---

## 二、这个 App 可以用来干什么

### 2.1 一个入口管理多个门禁

| 场景 | 怎么配置 |
| --- | --- |
| 同一台电脑上的多个门禁 ID | 多张卡片填**同一个地址、同一个令牌**，门禁 ID 分别填 `door-1`、`door-2`、`door-3` |
| 宿舍门 + 实验室门，各有一套桥接 | 每张卡片填各自小主机的地址和令牌 |
| 家里不同房间 / 楼层的门禁控制器 | 每个控制器一张卡片，独立地址、令牌、ID |
| 演示 / 测试 | 启动仓库里的 `mock_bridge.py`，填电脑局域网 IP 和 `demo-token-change-me` |
| 以后接入真实门禁 | 把 Bridge 接到有授权的门禁控制器 API，或用 ESP32/继电器给原控制器一个开门干接点脉冲 |

### 2.2 具体功能清单

- **多门禁卡片列表**：名称、桥接主机、门禁 ID、当前状态、卡片色调。
- **新增门禁**：名称（留空自动命名“门禁 N”）、地址、令牌、门禁 ID、5 种玻璃色调。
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
| `正在开锁…` | 本门禁的开锁请求正在发送 |
| `检测中…` | 正在读取状态 |
| `上次失败` | 该门禁最近一次开锁失败，详情页有原因 |
| `状态未知` | 状态读取失败，详情页“连接信息”里有错误信息 |
| `离线` | 桥接返回 `online: false` |
| `已消磁` | 桥接返回 `locked: false`（磁力锁已释放） |
| `已上锁` | 桥接返回 `locked: true`（磁吸已恢复） |
| `刚刚已开锁` | 开锁成功但暂未拿到状态快照 |
| `待配置` | 地址、令牌或门禁 ID 没填完整，开锁按钮会被禁用 |
| `已配置` | 配置完整、待命，但尚未读取过状态 |

> “已上锁 / 已消磁”只来自桥接/控制器返回的状态，App 不会凭空猜硬件状态。模拟后端默认 5 秒后自动恢复 `locked: true`。

---

## 三、它不能用来干什么（重要边界）

- **不能直接控制磁力锁**。App 只是发 HTTP 请求；真正断电消磁、恢复磁吸必须由门禁控制器、继电器、ESP32 等硬件完成。App → Bridge 的链路是完整的；Bridge → 真实门禁硬件不在这个仓库里。
- **没有“上锁”按钮**。你的磁力锁是断电消磁 + 液压闭门器自动回弹，开锁只是一次短脉冲；上锁由控制器/硬件延时恢复供电完成。App 不提供上锁、常开、定时开门。
- **不是门禁破解工具**。它不会绕过认证、刷卡、密码、生物识别或控制器权限；只会调用你自己配置的兼容 API，并且每次都要带 Bearer 令牌。请只用于自己拥有或明确授权的门禁设备。
- **不是云端远程门禁系统**。没有账号、服务器、推送后台、iCloud 同步。手机不在桥接局域网时，需自己用 Tailscale/WireGuard 等 VPN 接入，并且 App 里填的地址要能实际访问到；不要把桥接端口直接暴露公网。
- **不提供后台自动开锁、离线队列、定时任务**。开锁只在用户点按钮时发生一次；离开 App 后不会主动发开锁请求。
- **没有 NFC、RFID、二维码、人脸、Apple Wallet、Widget、Live Activity、Apple Watch、Siri 快捷指令**。
- **不是 Android / Web / 桌面 App**。这是 iPhone（`TARGETED_DEVICE_FAMILY=1`）竖屏原生 SwiftUI 工程，最低 iOS 16。
- **未签名 IPA 不能直接安装**。仓库没有你的 Apple 签名证书，Actions 只能产出未签名包；需要 Sideloadly、AltStore 等工具用你自己的 Apple ID 重签。
- **令牌不是存进 Keychain**。当前存在 App 沙盒的 `UserDefaults` 偏好设置里（JSON 编码），没有加密/钥匙串保护。不要在共享、越狱或被他人控制的高风险设备上保存生产级密钥；个人演示 / 可信局域网够用，正式安全场景应改成 Keychain + HTTPS + 更强的密钥管理。
- **不是经过安全审计的商业产品**。README 里的限制是真实限制，不构成任何安全保证。

---

## 四、液态玻璃 UI 设计说明

### 4.1 参考仓库

- 仓库：[bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)
- 文档：<https://liquidglass.onemorethink.dev>
- 许可：MIT
- 技术栈：React 19、Tailwind CSS v4、WebGL2 折射透镜 + 弹簧物理
- 组件：`GlassButton`、`GlassCard`、`GlassButtonGroup`、`GlassTabs`、`GlassActionButton`、`GlassSlideToConfirm`、`GlassBadge`、`GlassToaster` 等

它是 **React + WebGL2** 的 Web 组件库，不能直接放进原生 SwiftUI 工程。本项目没有引入 WebView、React、npm 或 WebGL；而是把它“半透明玻璃体、透镜高光、亮边、按压回弹、药丸/大圆角控件、分组操作”的设计语言，用原生 SwiftUI 重新实现。参考项目为 MIT，本项目未拷贝其源代码，仅是设计参考与致谢。

### 4.2 原生 SwiftUI 的对应实现

| 参考仓库概念 | 本项目实现 | 位置 |
| --- | --- | --- |
| `GlassCard` / `GlassButton` 的玻璃体 | `.liquidGlass(radius:tint:prominence:)` 修饰器 | `Theme.swift` |
| 玻璃透明材质 | `RoundedRectangle.fill(.ultraThinMaterial)` | `LiquidGlassSurface` |
| 玻璃染色与透镜亮部 | 色调渐变 + 顶部径向白色高光 | `LiquidGlassSurface` |
| 玻璃边缘折射亮线 | 外圈渐变描边 + 内圈细描边 + 顶部胶囊高光 | `LiquidGlassRim` |
| `GlassButton` 按压缩放 | `GlassPressStyle`：按压缩放至 0.965、亮度提高、弹簧回弹 | `Theme.swift` |
| `GlassActionButton` 的异步状态 | 开锁按钮：空闲 / 发送中 `ProgressView` / 成功后结果横幅 | `DoorDetailView.swift` |
| `GlassButtonGroup` | 详情页 2×2 玻璃操作按钮组 | `DoorDetailView.swift` |
| `GlassBadge` | `GlassBadge` 胶囊状态标签 | `Theme.swift` |
| `GlassToaster` 风格反馈 | 详情页成功/失败玻璃结果横幅 + 系统通知 | `DoorDetailView.swift` |
| 会流动的背景 | `LiquidBackground`：三团缓慢漂移的模糊色光 + 顶部径向光 | `Theme.swift` |

### 4.3 视觉细节

- **背景**：深海军蓝到近黑的渐变，叠加海蓝、紫、薄荷三团模糊光斑，13 秒往返漂移；开启“减少动态效果”时不动。
- **玻璃卡片**：`ultraThinMaterial` 半透明模糊 + 5%～34% 着色渐变 + 左上角径向白高光 + 外发光 + 黑色投影。
- **边缘**：左上亮白、右下带门禁色调的渐变描边；内圈反光；顶部一条两端渐隐的细亮线，模拟液态玻璃边缘折射。
- **门禁色调**：海蓝 / 星紫 / 薄荷 / 琥珀 / 玫瑰，每张卡片可独立选择，按钮、徽章、进度和图标都跟随该门禁色调。
- **首页门禁卡片**：横向长方形大圆角卡片，左侧玻璃锁图标、名称与主机，右侧玻璃圆形箭头；右上角背景有半透圆形“透镜/气泡”装饰；底部状态徽章 + 门禁 ID。整张卡片可点，带弹簧缩放。
- **详情页**：顶部玻璃返回/编辑按钮；大玻璃 Hero 卡片；结果横幅；长方形主开锁按钮；2×2 辅助操作玻璃块；连接信息玻璃卡片。
- **管理/编辑/日志**：全部使用同一套背景、玻璃面板、胶囊按钮与状态徽章，没有遗留旧版实心深色 Form/List 风格。

---

## 五、界面结构与操作流程

```text
首页“我的门禁”（长方形玻璃门禁卡片列表）
│
├─ 右上角：日志（时钟） / 门禁管理（滑杆）
├─ 摘要：N 个门禁 · M 个已配置
├─ 门禁卡片 1（名称 / 主机 / 状态 / 门禁 ID）
├─ 门禁卡片 2
├─ 门禁卡片 3 …
├─ 添加门禁
└─ 开锁日志入口
        │
        ▼ 点任意一张门禁卡片
门禁详情页
│
├─ 顶部：返回 / 门禁详情 / 编辑
├─ Hero 玻璃卡：名称、地址主机、门禁 ID、令牌状态、当前状态
├─ 结果横幅（最近一次开锁成功/失败与原因）
├─ 主按钮：开锁（发送一次 POST …/unlock）
├─ 辅助按钮组：
│   ├─ 刷新状态（GET …/doors/{id}，只读）
│   ├─ 复制地址（只复制 baseURL，不含 token）
│   ├─ 门禁日志（带 filterDoorID 的日志页）
│   └─ 编辑配置（打开该门禁的编辑表单）
├─ 连接信息卡：地址 / 门禁 ID / 令牌掩码 / 最近检测时间 / 状态错误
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
    var tint: GlassTint?   // 卡片色调
}
```

持久化位置：`UserDefaults.standard` 的 `doormgr.doors`（JSON 编码数组），日志在 `doormgr.logs`。旧版单门禁键 `doormgr.baseURL`、`doormgr.token`、`doormgr.doorID`、`doormgr.doorName` 会在首次启动时迁移成第一张卡片。

### 6.2 新安装的默认卡片

全新安装会自带一张“1号门禁”示例卡片：

- 名称：`1号门禁`
- 桥接地址：空（需要你填）
- 访问令牌：`demo-token-change-me`
- 门禁 ID：`door-1`
- 色调：海蓝

在地址没填之前，卡片显示“待配置”，详情页会给出提示并禁用开锁按钮。

### 6.3 添加多个门禁

1. 首页点 **添加门禁**；或 门禁管理 → **添加门禁**。
2. 填显示名称（可留空自动命名）。
3. 填桥接地址，例如 `http://192.168.31.88:8787`。
4. 填访问令牌，例如演示令牌 `demo-token-change-me`。
5. 填门禁 ID，例如 `door-1` / `door-2` / `door-3`。
6. 选卡片色调。
7. 点 **添加这张门禁卡片**。
8. 回首页就能看到新卡片；点进去再开锁。

### 6.4 同一个地址下多个门禁 vs 多个地址

- **同一个桥接、不同门禁 ID**：地址/令牌相同，门禁 ID 不同。例如 `door-1`、`door-2` 都指向 `http://192.168.31.88:8787`。
- **不同桥接/不同电脑**：每张卡片填各自的地址与令牌；手机需能访问到那个地址。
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
7. iOS 16 及以上如提示开发者模式，到 `设置 → 隐私与安全性 → 开发者模式` 打开并按提示重启。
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
    │   │   ├── Theme.swift           # 色调、流动背景、玻璃材质/描边/按压、徽章
    │   │   ├── ContentView.swift     # 首页：长方形玻璃卡片列表
    │   │   ├── DoorDetailView.swift  # 详情：开锁 + 辅助按钮组
    │   │   ├── DoorEditorView.swift  # 添加/编辑门禁
    │   │   ├── DoorStatusPresentation.swift # 状态标签映射
    │   │   ├── SettingsView.swift    # 门禁管理列表
    │   │   └── LogsView.swift        # 日志页（全部/按门禁）
    │   └── Resources/Assets.xcassets # App 图标
    └── bridge/mock_bridge.py         # 零依赖模拟桥接服务
```

> 说明：因为最初是通过 GitHub 网页上传完整 zip 的方式建立仓库，`doormgr-ios-bundle.zip` 是 Canonical（权威）输入；`publish-source.yml` 会在每次 bundle 更新后自动把它解压到 `doormgr_ios/` 供浏览器直接阅读源码。构建工作流读取的也是 bundle。若你要改代码，请改本地 `doormgr_ios/` 后重新打 zip 上传，而不是只改镜像里的文件（只改镜像不会自动回写 bundle）。
>
> 本地开发目录和 bundle 内根目录相同，因此本地 `doormgr_ios/README.md` 与仓库根 `README.md` 内容一致。

### 10.2 本地构建（需要 macOS + Xcode）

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
4. `brew install xcodegen`；
5. `xcodegen generate --spec project.yml`；
6. `xcodebuild` 对 `iphoneos` 做 Release 无签名构建；
7. 找 `Release-iphoneos/*.app`，放进 `Payload/`，`zip` 成 `DoorMgr-unsigned.ipa`，生成 `.sha256`；
8. 上传 artifact `DoorMgr-unsigned-ipa`（保留 30 天）；
9. 失败时上传 `DoorMgr-build-log`。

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
A：这是 v2.0.0 的刻意设计。首页负责选门禁，卡片只是长方形玻璃入口；点进去才出现该门禁的操作按钮。这样可管理很多门禁，也减少误触。

**Q2：怎么添加第二个门禁地址？**
A：首页或门禁管理页点“添加门禁”，在编辑页填另一个地址、令牌、门禁 ID 和名称，保存即可。每张卡片互相独立。

**Q3：同一个电脑后端有 `door-1`、`door-2`、`door-3`，要建三张卡片吗？**
A：对。三张卡片填相同地址和令牌、不同门禁 ID；也可以只建你用得到的门禁。

**Q4：为什么没有上锁按钮？**
A：你的磁力锁是断电消磁、由门禁控制器/继电器定时恢复供电重新磁吸，液压闭门器负责关门；App 只负责发起一次消磁脉冲。没有上锁按钮是产品边界，不是遗漏。

**Q5：点开锁后通知收到了，但 App 显示“状态未知”？**
A：开锁 POST 成功、随后的自动 GET 状态可能失败（桥接临时断开/令牌失效/超时）。看详情页“连接信息”里的“状态读取失败”原因，点“刷新状态”重试。

**Q6：为什么显示“已消磁”过几秒又变“已上锁”？**
A：正常。自动复锁后 App 在 `relock_in_ms + 450ms` 后读取状态并刷新。也可以手动点“刷新状态”立刻看最新状态。

**Q7：提示“无法连接桥接服务”怎么办？**
A：确认电脑/小主机开着、mock_bridge 正在运行、手机和电脑同 Wi‑Fi、地址 IP 和端口正确、Windows 防火墙允许专用网络入站、手机浏览器能打开 `/api/health`。

**Q8：提示 401 / 404 / 429 / 503？**
A：401=令牌不一致；404=门禁 ID 不存在；429=同一门禁 1 秒内点太快，稍等再点；503=桥接报告门禁离线。错误原因会显示在结果横幅和日志里。

**Q9：App 能在外网远程开锁吗？**
A：它只访问你在卡片里填的地址。若该地址经 VPN/Tailscale 可达，就能；直接填公网端口也可以但**非常不推荐**，因为没有内置 HTTPS/防重放，明文令牌会暴露。本 App 不是云服务。

**Q10：IPA 安装时提示未签名 / 无法验证？**
A：Actions 产物是 unsigned。用 Sideloadly/AltStore 以你的 Apple ID 重签；免费账号 7 天过期。

**Q11：上架 App Store 吗？**
A：不。这是自用/演示/授权的原生壳工程，没有上架。App Store 也需要付费开发者账号、签名、隐私清单与审核。

**Q12：支持 iPad / 横屏 / Android 吗？**
A：当前工程只面向 iPhone 竖屏（`TARGETED_DEVICE_FAMILY=1`、仅 Portrait）。想支持其它平台需自己改 `project.yml` 和布局。

**Q13：状态颜色/按钮为什么随卡片变？**
A：每个 `DoorProfile` 可选海蓝/星紫/薄荷/琥珀/玫瑰，卡片、按钮、徽章、外发光跟随 `GlassTint`。

**Q14：液态玻璃是用了参考仓库的代码吗？**
A：没有直接引用 React/WebGL 代码。参考仓库是 Web 组件库，本项目用 SwiftUI 原生重新实现同类材质和交互；README 已注明参考与 MIT。若你愿意，也可以把参考项目的 `GlassTint` 式配色/更多组件继续移植过来。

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

- 液态玻璃设计语言参考：[bilalgursen/liquid-glass](https://github.com/bilalgursen/liquid-glass)（MIT）。
- 本项目为原生 SwiftUI 实现；本仓库自身暂未额外附加 LICENSE 文件，若需再分发/商用请先与仓库所有者确认，并遵守参考项目 MIT 条款。
- 图标使用 SF Symbols；模拟桥接只用 Python 标准库。

---

**一句话：首页选门禁卡片 → 点进去 → 点“开锁”；多个门禁多个地址，全部液态玻璃，只开锁不上锁。**
