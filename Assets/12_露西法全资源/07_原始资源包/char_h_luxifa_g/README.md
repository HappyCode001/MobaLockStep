# char_h_luxifa_g

全民超神 v1.21.1 解包还原的角色资产包。**直接把这个文件夹拖进任意 Unity 工程的 Assets/ 即可用**。

| 内容 | 数量 | 说明 |
|---|---|---|
| Meshes/ | 11 | 网格（含 BoneWeight 与 BindPose） |
| Materials/ | 5 | 材质（Standard + 主贴图） |
| Textures/ | 66 | 该角色用到的贴图 |
| Animations/ | 6 | 动作片段（legacy clip） |
| Audio/ | 3 | 语音 / 音效（原始 mp3） |
| Shaders/ | 9 | 原工程的 shader 文本（仅供参考，材质用的是 Standard） |
| `char_h_luxifa_g_rig.prefab` | 1 | 成品预制体：模型 + 骨骼 + 蒙皮 + 动画 |

## 用法

1. 把整个 `char_h_luxifa_g` 文件夹拖到目标工程的 `Assets/` 下
2. 把 `char_h_luxifa_g_rig.prefab` 拖进场景
3. 按 Play —— Animation 组件已挂好，默认播第一个动作，13 个片段在下拉框里换

## 注意

- 模型是 **Z 轴向上**，预制体根节点已加 `Euler(90,0,0)` 对齐；相机用 `LookRotation(+Y, up=+Z)`
- 一个资源包含多个 LOD 变体，预制体里只保留顶点最多的那个，其余 SetActive(false)
- `Shaders/` 里的文件是从编译后 GPU 程序还原的文本，不一定能编译，材质统一用 Unity 标准着色器
- 语音按角色名 `luxifa` 匹配
- 生成时间 2026-11-29 15:07
