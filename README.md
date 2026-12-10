# MobaLockStep

Unity **2022.3.62f3c1** 帧同步（lockstep）MOBA 联机 Demo。

- 客户端：本仓库（Unity 工程）
- 服务端：[GameServer-Kcp](https://github.com/HappyCode001/GameServer-Kcp)（.NET 10 控制台，UDP + KCP）

## 目录

| 路径 | 内容 |
|---|---|
| `Assets/Script/Core` | 主循环与全局状态（`GameManeger`）、定时器、同步对象、帧计时、彩色日志标记（`LogTags`） |
| `Assets/Script/Logic` | Q16.16 定点数（`FP`、`FPVector2`）、形状与碰撞（`PhysicsWorld`、`Box`、`Circle`）——纯确定性逻辑 |
| `Assets/Script/Entity` | 英雄、小兵 AI、血条、相机跟随、动画控制、攻击范围 |
| `Assets/Script/Net` | KCP 客户端（`KcpClient`）、回包解析（`ResolvingPakege`） |
| `Assets/Script/Input` | 输入采样、虚拟摇杆/按钮、手动连接面板（`ConnectManage`） |
| `Assets/Scenes/Game.unity` | 主场景 |
| `Assets/Protobuf` | protobuf 生成代码（`HeroPosition.cs`） |
| `Assets/Plugin/ParrelSync-master` | 本地多 Editor 克隆工具 |

## 运行

1. **服务端**：到 [GameServer-Kcp](https://github.com/HappyCode001/GameServer-Kcp) 双击 `start-server.bat`，UDP `9000` 监听。
2. **客户端**：Unity 打开本工程，加载 `Assets/Scenes/Game.unity`，Play。
3. **连服务器**：场景里的 `NetObeject` 保持关闭状态；Play 后点「连接」按钮输入服务端 IP，这一步才会激活网络对象、写入 `KcpClient.IP` 并生成随机 conv（1000–99999）。
4. **两人对局**：本地可先用 ParrelSync 克隆出第二份 Editor，两边各连一次；两名玩家握手完成后服务端开房、开始广播逻辑帧，双方英雄出现。

> ParrelSync 克隆与原工程共用 `Assets`（junction 链接），**在编辑器外改动脚本后需回 Unity 按 `Ctrl+R`** 重新导入，否则跑的是旧编译结果。

## 同步模型

- 输入采样 **15Hz**（`SampleInterval ≈ 0.0666s`）；服务端按 **15Hz** 逻辑帧步进，广播全部输入，两端各自复算。
- 包格式：4 字节小端 `mesType` + protobuf。
  - 上行：`0 Hello` / `1 HeroPosition` / `2 ReplayRequest` / `5 SyncCheck` / `6 StateSnapshot`
  - 下行：`0 PlayerList` / `1 Herolist` / `3 FrameBatch` / `4 心跳`
- 逻辑层只用 Q16.16 定点数，不碰 `float`，保证两台机器逐帧一致。
- 服务端以客户端首个数据报的前 4 字节作为会话 conv，`PlayerID` 即 conv 字符串；客户端**按排序后的 PlayerID 决定角色归属**，不依赖固定 conv。

## 状态标记

两端日志统一走 `LogTags`，按流程阶段上色：**连接 / 握手 / 房间 / 开局 / 追帧 / 断线 / 配置 / 错误**。Unity 控制台需开启 Rich Text 才显示颜色。

## 不入库

`Library/`、`Temp/`、`Logs/`、`UserSettings/`、`.vs/`、`*.csproj`、`*.sln`、构建产物 `*.apk`、`MobaLockStep_BurstDebugInformation_DoNotShip/`。
