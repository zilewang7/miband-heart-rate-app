<p align="center"><img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="112" alt="icon"></p>

# 心率转发（MiBand Heart Rate App）

读取小米手环「心率广播」，在手机上把实时心率同时转发给多个目标（OSC / HTTP / WebSocket / HTTP 推送 / MQTT），并用 Profile 一键切换场景配置。界面支持简体中文与英文（跟随系统语言）。

> An Android app that reads the standard BLE heart rate broadcast from a Mi Band (or any BLE heart rate device) and forwards live bpm to OSC / HTTP / WebSocket / MQTT targets — for VRChat, Beat Saber (HeartBeatQuest) and OBS overlays. UI in English and Simplified Chinese.

是 [miband-heart-rate-osc](https://github.com/zilewang7/miband-heart-rate-osc)（Rust 桌面版）的移动端替代品：不用开电脑，手机挂后台即可给 Quest、VRChat、OBS 供数。

## 连接与转发

两者独立控制：

- **连接**：默认开启，打开 App 自动连手环显示心率；主页开关可随时关闭/重连。
- **转发**：需要供数时再启动，开关转发不影响手环连接。

## 心率记录

每次连接会话自动记录心率到本地（无需任何操作）：

- 主页右上「历史」查看记录列表与详情折线图（平均/最高/最低）。
- 记录期间开过转发的，详情页会标注每段转发区间及区间心率。
- 相邻记录间隔 ≤10 分钟时可手动合并，合并后图中保留无记录空洞。
- 逐样本落盘（每 5 秒刷写）：App 被杀或异常退出最多丢几秒数据，重启自动修复未封口的记录。
- 数据只存本机，可单条删除或清空。

## 使用前提

在手环上手动开启**心率广播**（小米手环：设置 → 运动设置 → 心率广播，运动期间不会自动开启）。开启后手环即以标准 BLE 心率设备（服务 `0x180D`）广播，无需 auth key。

也兼容任何标准 BLE 心率设备（胸带、运动手表等）。

## 输出通道

同一 Profile 里可同时启用多个通道，互不影响：

| 通道 | 默认配置 | 典型用途 |
|------|----------|----------|
| OSC (UDP) | 9000，`/avatar/parameters/HR` | VRChat avatar 参数、[HeartBeatQuest](https://github.com/frto027/HeartBeatQuest)（Quest 上的 Beat Saber 心率模组，支持 mDNS 一键发现）|
| HTTP 服务 | 3030 | `/` OBS 心跳挂件页；`/heartrate` 长轮询（兼容 miband-heart-rate-osc）；`/json` 返回 `{"bpm":72,"measured_at":"…"}`（兼容 HRCounter 的 WebRequest 数据源）|
| WebSocket 服务 | 3031 | 向所有连接的客户端推送模板消息 |
| HTTP 推送 | — | 把心率 POST/PUT/GET 到任意 URL（webhook）|
| MQTT | 1883 | 发布到 Broker（Home Assistant 等）|

OSC 支持一次心率映射为多个参数（int / float / 0..1 归一化 / -1..1 VRChat 惯例 / bool 阈值）。消息类通道支持 `{{bpm}}`、`{{ts}}`、`{{iso}}` 模板占位符。

## Profile

Profile = 一组输出通道配置。内置模板：VRChat、HeartBeatQuest、OBS 直播挂件。支持复制、剪贴板导入导出 JSON、运行中热切换（不断开手环）。

## 场景示例

- **Quest Beat Saber**：新建 HeartBeatQuest 模板 → 在 OSC 通道点「发现」自动找到 Quest（模组内开启 mDNS）→ 开始转发。
- **VRChat（PC）**：VRChat 模板 → 目标地址填运行 VRChat 的电脑 IP → avatar 使用 `HR` / `FloatHR` 参数。
- **OBS**：OBS 模板 → 浏览器源填 `http://手机IP:3030`。

## 运行与构建

```bash
flutter pub get
flutter run                # 调试（Android 真机）
flutter build apk --release
flutter test               # 单测（OSC 编码、心率解析、HTTP/WS/UDP 端到端）
```

仅支持 Android（前台服务保活，锁屏持续转发）。首次启动转发会申请蓝牙与通知权限；若被系统杀后台，请在系统设置中关闭本应用的电池优化。

## 说明

- 手机与接收端（Quest/PC/Broker）需在同一局域网。
- App 不上传任何数据；HTTP 推送 / MQTT 的目标由你自行配置。
- 依赖 `flutter_blue_plus` 固定在 1.36.8（最后一个 BSD-3 许可版本；2.x 起改为自定义商业许可）。

## 致谢

- [Tnze/miband-heart-rate](https://github.com/Tnze/miband-heart-rate) — 原始桌面实现（miband-heart-rate-osc 的上游）
- [StudyLeaks/heartbeat](https://github.com/StudyLeaks/heartbeat) — 挂件页样式来源
- [frto027/HeartBeatQuest](https://github.com/frto027/HeartBeatQuest) — Quest 端心率显示模组
