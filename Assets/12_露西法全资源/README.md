# 12_露西法全资源（露西法 / Duoluotianshi）

> 把 `01_角色资产包`、`05_素材导出`、`08_FBX角色模型`、`09_UI按钮分类` 里
> **属于露西法的所有东西**收到一个文件夹：模型 FBX、4 个技能图标、3 段技能音效、
> 44 张技能特效贴图、28 个特效材质绑定、38 个技能流程配置、13 个动作、4 套皮肤贴图，
> 外加两个原封不动的 prefab 资源包。
>
> 一共 **7 个分类 / 481 个文件 / 44.3 MB**。

![总览](00_总览.png)

---

## 一、清单

| 目录 | 内容 | 数量 | 大小 |
|---|---|---:|---:|
| `01_模型FBX/` | 建模好的单文件 FBX（模型+骨骼+蒙皮+材质+内嵌贴图+13 个动作 take）+ `.fbm` 贴图缓存 + 预览图 | 4 | 9.65 MB |
| `02_技能图标/` | 普攻 + 3 个技能的按钮图标（各带 `_alpha` 遮罩板）+ 拼图 | 8 + 1 | 0.07 MB |
| `03_音频/` | 3 段技能施法音（mp3）+ 说明 | 3 + 1 | 0.06 MB |
| `04_技能特效/` | 特效贴图 44 张、特效材质表 28 行、技能配置 XML 38 个、特效基础网格 4 个、特效说明 | 88 | 0.61 MB |
| `05_动作/` | 13 个 `.anim` 动作片段（legacy，可直接给 Animation 组件） | 13 | 3.70 MB |
| `06_皮肤贴图/` | 基础皮肤 6 张 + 战斗版 PBR 22 张（t01/t02/t03 三套皮肤 + 默认皮） | 28 | 3.32 MB |
| `07_原始资源包/` | `char_h_luxifa` + `char_h_luxifa_g` 两个原始包（prefab + meshes + materials + shaders + textures） | 332 | 26.62 MB |

合计约 **44 MB**。

---

## 二、目录结构

```
12_露西法全资源/
├─ 00_总览.png                      一图看全（模型 / 图标 / 特效贴图 / 音频）
├─ 01_模型FBX/
│  ├─ char_h_luxifa.fbx             ← 拖进 Unity 就能用
│  ├─ char_h_luxifa.fbm/            ← 贴图缓存（零点击自动挂贴图）
│  ├─ preview.png
│  └─ README.txt
├─ 02_技能图标/
│  ├─ h_luxifa_p01.png (+_alpha)    ← 普攻
│  ├─ h_luxifa_skill01.png (+_alpha)← 技能 1
│  ├─ h_luxifa_skill02.png (+_alpha)← 技能 2
│  ├─ h_luxifa_skill03.png (+_alpha)← 技能 3
│  └─ _icons_sheet.png
├─ 03_音频/
│  ├─ luxifa_skillA__*.mp3           ← 技能 1
│  ├─ luxifa_skillB__*.mp3           ← 技能 2
│  ├─ luxifa_skillC__*.mp3           ← 技能 3
│  └─ 音频说明.txt
├─ 04_技能特效/
│  ├─ 贴图/                          44 张（caustic / flare / pattarn / trail / ring / line / mask）
│  ├─ 特效材质表.csv                 28 个特效材质 → 贴图绑定
│  ├─ 技能配置XML/                   38 个技能流程配置（含特效预制体路径 / 音效事件）
│  ├─ 特效网格/                       Sphere / Torus01 / Disc / Polygon（Unity .asset）
│  └─ 特效说明.md                    技能 → 特效 → 音效 对照表
├─ 05_动作/                          attack01/02/03, cast, death01, float, idle01,
│                                    return, run, spell01/02/03, stun（13 个）
├─ 06_皮肤贴图/
│  ├─ 基础皮肤/                      h_luxifa_body / _d_body / t01 / t02 / t03 / 翅膀
│  └─ 战斗版PBR/                     h_luxifa_*_g_d/n/s/e/a/b（漫反射/法线/高光/自发光/边缘/遮罩）
└─ 07_原始资源包/
   ├─ char_h_luxifa/                 原始包：prefab + 13 个动作 + 材质 + shader
   └─ char_h_luxifa_g/               战斗包：PBR 高模 + 全部技能特效材质 + 特效贴图
```

---

## 三、各部分怎么用

### 1. 模型（`01_模型FBX/`）
整个文件夹拖进 `Assets/` → 选中 FBX → `Rig` 选 **Generic** → 拖进场景。
初始姿态是 idle 第一帧（翅膀已经在背上），不是 T-Pose。
动作在 `Animation` 页签里：`idle01` / `run` / `attack01` / `cast` / `spell01` …
（这套 FBX 的完整说明见 `08_FBX角色模型/README.md`。）

### 2. 技能图标（`02_技能图标/`）
128×128 PNG。**图标本体不含透明**，透明度在配套的 `_alpha.png` 里：
把 `h_luxifa_skill01.png` 当 `_MainTex`、`h_luxifa_skill01_alpha.png` 当 `_MaskTex`
（或直接在 Unity 里把 alpha 图当 Sprite 的遮罩），就是游戏里那个圆角技能钮。

### 3. 音频（`03_音频/`）
3 段 mp3，拖进 `Assets/` 就是 AudioClip。
`skillA/B/C` 分别对应技能 1/2/3 的施法音（对应 FMOD 事件
`event:/Hero_Skill/Duoluotianshi_skillA/B/C`）。

### 4. 技能特效（`04_技能特效/`）
**没有粒子预制体**（原因见第五节），给的是能还原它的全部原料：

- `贴图/`：44 张粒子贴图。`caustic_*` 光束/腐蚀、`flare_*` 光斑、`pattarn_*` 图案、
  `trail_*` 拖尾、`ring_*` 地面圈、`line_*` 线、`mask_*` 遮罩、`jianbian` 渐变。
- `特效材质表.csv`：每个特效材质原来怎么绑贴图（`_MainTex` / `_MaskTex` /
  `_AlphaTex` / `_FlowTex`），照着建材质即可。
- `技能配置XML/`：技能行为树。`mEffectPath` 是特效预制体路径，
  `mAnimateName` 是对应动作，`mWaitTimeDamage` 是伤害帧，`mSoundPath` 是音效。
- `特效网格/`：Sphere / Torus01 / Disc / Polygon，技能特效里当半球/光环/地面圈用。
- `特效说明.md`：**技能 → 动画 → 特效预制体 → 音效事件** 的完整对照表。

### 5. 动作（`05_动作/`）
13 个 `.anim`（legacy AnimationClip，和 `01_角色资产包` 里一致）。
如果你用 `01_模型FBX` 的 FBX，动作已经在里面了，这个目录是给"用原始 prefab"的人准备的。

### 6. 皮肤贴图（`06_皮肤贴图/`）
- `基础皮肤/`：默认皮 + `_d_`（受击变体）+ 翅膀，共 6 张。
- `战斗版PBR/`：`_g` 战斗包的 22 张，含 `_d` 漫反射、`_n` 法线、`_s` 高光、
  `_e` 自发光、`_a` 边缘光、`_b` 骨骼遮罩。t01/t02/t03 三套皮肤各一套。

### 7. 原始资源包（`07_原始资源包/`）
两个包跟 `01_角色资产包/` 里**一模一样**，是给"不想要 FBX、就要原始 prefab"的人用的：
把 `char_h_luxifa/` 整个拖进 `Assets/`，再把 `char_h_luxifa_rig.prefab` 拖进场景，
Play 就动（legacy Animation 组件，13 个片段在下拉框里换）。
`char_h_luxifa_g/` 是战斗版（PBR 高模 + 特效材质），用法一样。

---

## 四、露西法的技能 / 特效 / 音效对照

| 技能 | 动作 | 特效预制体（原包 `prefab/DLDeffect/`） | 音效事件 |
|---|---|---|---|
| 普攻 1 | attack01 | `LuXiFa_attack01_fire`、`LuXiFa_attack01_hit` | `Hero_attack/futou`、`Hero_voice/Duoluotianshi` |
| 普攻 2 | attack02 | `LuXiFa_attack02_fire`、`LuXiFa_attack01_hit` | 同上 |
| 普攻 3 | attack03 | `LuXiFa_attack03_fire`、`LuXiFa_attack01_hit` | 同上 |
| 技能 1（落雷） | cast | `LuXiFa_skilla01_fire`、`LuXiFa_skilla01_hit`、`LuXiFa_skilla01_buff` | `Hero_Skill/Duoluotianshi_skillA` |
| 技能 2（禁锢） | spell01 | `LuXiFa_skilla02_start`、`LuXiFa_skilla02_state`、`LuXiFa_skilla02_jiansu` | `Hero_Skill/Duoluotianshi_skillB` |
| 技能 3（大招） | spell03 | `LuXiFa_skilla03_fire`、`LuXiFa_skilla03_chibang`、`LuXiFa_skilla03_jianguang`、`LuXiFa_skilla03_state` | `Hero_Skill/Duoluotianshi_skillC` |
| 死亡 | death01 | — | `Voice/duoluotianshi/death` |

> 共 **17 个特效预制体**、**11 个音效事件**，完整清单在 `04_技能特效/特效说明.md`。
> 其中 `SelectRound02_red_note` / `_green_note` 是通用选敌提示，不是露西法专属的。

---

## 五、已知限制（重要）

| 项 | 说明 |
|---|---|
| **没有粒子预制体本体** | 17 个 `LuXiFa_*` 特效预制体在 `effect_high.bytes`（16.8 MB）/ `effect_low.bytes`（13.2 MB）里，这两个包在整理交付时就**没被导出**，原始 APK 也已删除，因此拿不回来。已经给了还原它需要的全部原料（贴图/材质绑定/配置/网格），但粒子参数（发射数量、寿命、速度曲线）只存在于预制体里，**只能自己搭**。 |
| **音频只有 3 段** | 原包里露西法只导出了 3 个技能音。普攻挥砍、命中、死亡语音用的是 FMOD 共享事件（`Hero_attack`、`Hit/*`、`Voice/duoluotianshi/*`），没有单独导出成本地文件。 |
| **2 张特效贴图缺失** | `CFX_T_Anim7_Electricity`（Cartoon FX 包的电流图）、`tx_guangyun_36`（光晕）是共享 shader 库的贴图，不在露西法的包里。 |
| **图标只有 4 个** | 普攻 + 3 个技能。露西法的英雄立绘 / 头像大图没有导出（原包这 230 个"立绘/头像"包没解出来）。 |
| **皮肤是贴图，不是独立模型** | t01/t02/t03 三套皮肤共用同一套骨骼和网格，差别只在贴图（和翅膀材质），换 `.fbm` 里的贴图即可。 |
| **没有语音台词** | 游戏里的英雄台词走 FMOD bank，没导出。 |
| `.asset` 特效网格 | 是 Unity 4.x 的 YAML Mesh 资产，**Unity 2022.3 实测能直接导入**（Sphere 188 顶点 / Torus 126 / Disc 33 / Polygon 4）。 |

---

## 六、验证（Unity 2022.3.62f3c1，空工程 batchmode）

| 检查项 | 结果 |
|---|---|
| `01_模型FBX` | `Animation Type = Generic`，**13 个 clip**，1 个材质挂上贴图，10,791 顶点 / 80 骨骼，根节点 Scale = 1 |
| `02_技能图标` | 8 张全部导入为 Texture2D，**128×128** |
| `03_音频` | 3 个全部导入为 AudioClip：1.67 s / 1.54 s / 5.41 s，44.1 kHz |
| `04_技能特效` | 44 张贴图全部导入；4 个特效网格全部导入（188/126/33/4 顶点） |
| `05_动作` | 13 个 AnimationClip 全部导入 |
| `06_皮肤贴图` | 28 张全部导入 |
| `07_原始资源包` | 两个 prefab 都能实例化：`char_h_luxifa_rig` **39 个 SMR + 13 个 clip + 39/39 材质有贴图**；`char_h_luxifa_g_rig` **8 个 SMR + 6 个 clip + 8/8 材质有贴图**；根节点 Scale 都是 1 |

> `char_h_luxifa_g_rig` 的动作是另一套（战斗版）：`idle01 / standby01 / standby02 / stun / taunt / victory`，
> 和 `char_h_luxifa_rig` 的 13 个战斗动作互补。
>
> 注：`.meta` 文件**只在 `07_原始资源包/` 里保留**（那是原始 GUID）。
> 其他目录里的同名文件是搬运副本，如果也带 `.meta`，Unity 会因为 GUID 重复而重新分配，
> 反而把原始 prefab 的材质/贴图引用打断——所以那几层故意没放 `.meta`，让 Unity 自己生成。

---

## 七、来源与重建

| 内容 | 来源 |
|---|---|
| 模型 FBX | `08_FBX角色模型/char_h_luxifa/`（由 Blender 5.2 从骨骼数据 + 动画曲线重建） |
| 技能图标 | `09_UI按钮分类/分类/1_战斗触控_技能与攻击图标/`（= `03_Unity全量工程/Assets/Textures/Characters/Hero_Skill_56/`） |
| 音频 | `01_角色资产包/char_h_luxifa/Audio/`（= `05_素材导出/音频分类/luxifa/技能/`） |
| 特效贴图 / 特效网格 / 特效材质 | `01_角色资产包/char_h_luxifa_g/`（战斗包）+ `05_素材导出/材质与绑定/materials.csv` |
| 技能配置 | `05_素材导出/文本配置/H_luxifa_*.xml`、`luxifa_die.xml` |
| 动作 | `01_角色资产包/char_h_luxifa/Animations/` |
| 皮肤贴图 | 两个包的 `Textures/` |

一键重建：

```powershell
& python 07_脚本\fbx_export\build_luxifa_pack.py    # 收文件
& python 07_脚本\fbx_export\make_luxifa_docs.py      # 生成说明 / 总览图 / 图标拼图
```
