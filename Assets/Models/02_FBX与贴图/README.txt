level26 — 1v1 标准战场（单文件 FBX + 贴图）

文件
  level26.fbx      6,690,908 字节；102,096 顶点 / 85,553 三角面 / 7 个网格对象（按材质拆）
  level26.fbm/     5 张 PNG（贴图缓存，Unity 靠它自动挂贴图）
  贴图源文件/      与 .fbm 同名的 5 张原始 PNG（1v1_b01 / 1v1_b02 / 1v1_b03 / 1v1_b04 / pvp_plant，均为 1024² 或 512²）
  preview.png      Blender 等轴俯视预览

用法
  1) 把 level26.fbx 和 level26.fbm/ 一起拷进目标工程 Assets/ 下，贴图零点击自动挂上。
  2) 只拷 FBX 也能用：贴图内嵌在 FBX 里，选中 FBX → Inspector → Materials →
     Extract Textures / Extract Materials 解一次即可。
  3) 导入设置建议：Scale Factor = 1、Convert Units 勾上、Animation Type = None、
     Import Cameras / Lights 都取消。

内容与限制
  - 只有静态几何（浮空岛地面 / 石桥 / 建筑 / 废墟 / 植被 / 水面），
    没有灯光、粒子、碰撞体、触发器、导航网格。
  - 透明植被（pvp_plant）需要把材质 Rendering Mode 改成 Cutout（Alpha Cutoff ≈ 0.3）。
  - 地图外围有几块原作的大平面「远景背板」（画着地面纹理的巨幅贴图），
    它们在合并网格里和地形共用材质，删不掉；从上方俯视会看到它们，
    低角度看就是远处的背景板。这是原作的实现方式，不是导入出错。
  - 原包缺失约 19% 物件的网格（多是碰撞体代理和部分树叶/特效面片），以及 24 张特效贴图。
  - 防御塔不在这里，见同级的 05_防御塔/。

完整的场景、光照、相机、塔位与说明见上一级 `01_Unity工程/` 与 `README.md`。
