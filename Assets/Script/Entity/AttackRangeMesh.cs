// 职责：普攻范围指示器：程序化生成「填充圆 + 高亮描边」Mesh，贴地渲染（Game 视图与打包后都可见）
// ★ [新增] 2026-12-02：替代原来只在 Scene 视图可见的 Debug.DrawLine
// ★ [变更] 2026-12-02：单网格拆成两个子网格（0=填充、1=描边），描边更亮更不透明；只用一根材质实例数组渲染
using UnityEngine;
using UnityEngine.Rendering;

/// <summary>
/// 圆形范围指示器（纯 C# 类，不挂 MonoBehaviour）。
///
/// 核心思路：**几何是静态的，变换是动态的**。
/// - 半径 / 总角 / 分段数 / 描边宽度都是常量 → Mesh 只在创建时生成一次，之后永不重建；
/// - 每帧只改 GameObject 的 position + Y 轴旋转（两次赋值），零 GC、零顶点更新。
///
/// 为什么挂到根节点而不是英雄下面：
/// 英雄 prefab 的缩放会顺着父子关系污染半径，根节点 + 每帧手动摆位才能保证
/// 世界里量出来的 5 米和 Body.Attack 判定的 5 米严格一致。
/// </summary>
public sealed class AttackRangeMesh
{
	/// <summary>贴地抬升：防止与地面 z-fighting（地面在 y=0 时 0.02 足够，闪烁就调大）</summary>
	private const float GroundLift = 0.02f;

	/// <summary>描边宽度（世界单位）。半径 5 的圆用 0.12 大约 1.4°，远看仍清晰</summary>
	private const float RingWidth = 0.03f;

	private readonly GameObject root;
	private readonly Mesh mesh;
	private readonly Material[] materials;

	private AttackRangeMesh(GameObject root, Mesh mesh, Material[] materials)
	{
		this.root = root;
		this.mesh = mesh;
		this.materials = materials;
	}

	/// <summary>
	/// 创建圆形指示器：fill = 内部填充色，line = 外圈描边色（建议 alpha 更高、颜色更亮）。
	/// </summary>
	public static AttackRangeMesh Create(string name, float radius, float halfAngleDeg, int segments, Color fill, Color line, int layer = -1)
	{
		segments = Mathf.Max(3, segments);
		float half = Mathf.Clamp(halfAngleDeg, 0.5f, 180f);   // 180 = 整圆

		Mesh mesh = BuildMesh(radius, half, segments);
		Material fillMaterial = BuildMaterial(fill);
		Material lineMaterial = BuildMaterial(line);

		GameObject root = new GameObject(name);
		if (layer >= 0)
		{
			// 跟主人同层：避免相机剔除遮罩把指示器筛掉
			root.layer = layer;
		}
		MeshFilter filter = root.AddComponent<MeshFilter>();
		filter.sharedMesh = mesh;

		MeshRenderer renderer = root.AddComponent<MeshRenderer>();
		renderer.sharedMaterials = new Material[] { fillMaterial, lineMaterial };
		// 地面指示器不该有影子、不吃光照探针，省掉这些开销
		renderer.shadowCastingMode = ShadowCastingMode.Off;
		renderer.receiveShadows = false;
		renderer.lightProbeUsage = LightProbeUsage.Off;
		renderer.reflectionProbeUsage = ReflectionProbeUsage.Off;

		// 一次性诊断：看不见时先看这行有没有打出来、shader 名字对不对
		Debug.Log($"[表现] 范围指示器已创建：{name}｜shader={((fillMaterial != null) ? fillMaterial.shader.name : "null")}｜填充 {fill}｜描边 {line}｜段数 {segments}｜层 {root.layer}");

		return new AttackRangeMesh(root, mesh, new Material[] { fillMaterial, lineMaterial });
	}

	/// <summary>每帧驱动：贴到 position 上方 GroundLift，朝 yawDeg（Unity yaw，0 = +Z）。</summary>
	public void SetPose(Vector3 position, float yawDeg)
	{
		root.transform.SetPositionAndRotation(position + Vector3.up * GroundLift, Quaternion.Euler(0f, yawDeg, 0f));
	}

	/// <summary>显隐（对应 Inspector 的「普攻范围显示」开关）。</summary>
	public void SetVisible(bool visible)
	{
		if (root.activeSelf != visible)
		{
			root.SetActive(visible);
		}
	}

	/// <summary>销毁：Mesh / Material 都是运行时 new 出来的，不手动回收会漏。</summary>
	public void Destroy()
	{
		if (root != null)
		{
			Object.Destroy(root);
		}
		if (mesh != null)
		{
			Object.Destroy(mesh);
		}
		if (materials != null)
		{
			for (int i = 0; i < materials.Length; i++)
			{
				if (materials[i] != null)
				{
					Object.Destroy(materials[i]);
				}
			}
		}
	}

	/// <summary>
	/// 一次生成两个子网格：
	/// - submesh 0：填充（三角扇，顶点 0 = 圆心，1..N+1 = 圆弧点）
	/// - submesh 1：描边（外圈环形带，内径 = 半径 - RingWidth，外径 = 半径）
	///
	/// 单面几何 + 材质 Cull Off：从任何方向都可见，而且每个像素只画一次
	/// （双面几何在 Cull Off 的着色器里会把 alpha 叠两遍，反而更浓）。
	/// </summary>
	private static Mesh BuildMesh(float radius, float halfAngleDeg, int segments)
	{
		float inner = Mathf.Max(0f, radius - RingWidth);

		// 填充：segments + 2 个顶点；描边：每段内外各一个 → 2 * (segments + 1)
		Vector3[] vertices = new Vector3[segments + 2 + 2 * (segments + 1)];
		Color[] colors = new Color[vertices.Length];

		int[] fillTris = new int[segments * 3];
		int[] lineTris = new int[segments * 6];

		// ---------- 填充 ----------
		vertices[0] = Vector3.zero;
		for (int i = 0; i <= segments; i++)
		{
			float rad = (-halfAngleDeg + 2f * halfAngleDeg * i / segments) * Mathf.Deg2Rad;
			vertices[i + 1] = new Vector3(Mathf.Sin(rad) * radius, 0f, Mathf.Cos(rad) * radius);
		}
		for (int i = 0; i < segments; i++)
		{
			fillTris[i * 3] = 0;
			fillTris[i * 3 + 1] = i + 2;
			fillTris[i * 3 + 2] = i + 1;
		}

		// ---------- 描边（外圈环带） ----------
		int baseIndex = segments + 2;
		for (int i = 0; i <= segments; i++)
		{
			float rad = (-halfAngleDeg + 2f * halfAngleDeg * i / segments) * Mathf.Deg2Rad;
			float sin = Mathf.Sin(rad);
			float cos = Mathf.Cos(rad);
			vertices[baseIndex + i * 2] = new Vector3(sin * inner, 0f, cos * inner);
			vertices[baseIndex + i * 2 + 1] = new Vector3(sin * radius, 0f, cos * radius);
		}
		for (int i = 0; i < segments; i++)
		{
			int v0 = baseIndex + i * 2;        // 内圈当前
			int v1 = baseIndex + i * 2 + 1;    // 外圈当前
			int v2 = baseIndex + (i + 1) * 2;      // 内圈下一个
			int v3 = baseIndex + (i + 1) * 2 + 1;  // 外圈下一个

			lineTris[i * 6] = v0;
			lineTris[i * 6 + 1] = v1;
			lineTris[i * 6 + 2] = v3;
			lineTris[i * 6 + 3] = v0;
			lineTris[i * 6 + 4] = v3;
			lineTris[i * 6 + 5] = v2;
		}

		// 显式给白色顶点色：内置 Sprites/Default 会乘顶点色，缺这个通道时颜色可能变成全黑
		for (int i = 0; i < colors.Length; i++)
		{
			colors[i] = Color.white;
		}

		Mesh mesh = new Mesh { name = "AttackRangeMesh" };
		mesh.SetVertices(vertices);
		mesh.SetColors(colors);
		mesh.subMeshCount = 2;
		mesh.SetTriangles(fillTris, 0);
		mesh.SetTriangles(lineTris, 1);
		mesh.RecalculateNormals();
		mesh.RecalculateBounds();
		return mesh;
	}

	/// <summary>
	/// 运行时造材质：先按「当前渲染管线」挑着色器，再用属性把它切成透明。
	///
	/// ★ [修复] 2026-12-02：本工程是 Built-in 管线（GraphicsSettings 里没挂 URP Asset），
	/// URP 的 Shader 在这里会整块渲染成洋红（缺材质色）。所以按管线选：
	///   SRP(URP) → Universal Render Pipeline/Unlit
	///   Built-in → Sprites/Default（自带 Alpha Blend、Cull Off、ZWrite Off、队列 Transparent）
	///
	/// 透明相关属性（存在才设）：
	/// - _Surface = 1 + _SURFACE_TYPE_TRANSPARENT：URP 走透明分支
	/// - SrcAlpha / OneMinusSrcAlpha：标准 alpha 混合，能透出地面
	/// - ZWrite = 0：不写深度，半透明互不遮挡出硬边
	/// - Cull = Off：单面几何也能双面可见，且每个像素只画一次
	/// - renderQueue = Transparent：在不透明物体（地面、单位）之后画
	/// </summary>
	private static Material BuildMaterial(Color color)
	{
		bool useSrp = GraphicsSettings.currentRenderPipeline != null;
		Shader shader = useSrp ? Shader.Find("Universal Render Pipeline/Unlit") : Shader.Find("Sprites/Default");
		if (shader == null)
		{
			shader = Shader.Find("Sprites/Default");
		}
		if (shader == null)
		{
			shader = Shader.Find("Unlit/Color");
		}
		if (shader == null)
		{
			Debug.LogError("[表现] 找不到可用的范围指示器 Shader（Sprites/Default），范围不会显示");
			return null;
		}

		Material material = new Material(shader) { name = "AttackRange(Instance)" };

		if (material.HasProperty("_BaseColor")) material.SetColor("_BaseColor", color);
		if (material.HasProperty("_Color")) material.SetColor("_Color", color);
		if (material.HasProperty("_Surface")) material.SetFloat("_Surface", 1f);
		if (material.HasProperty("_Blend")) material.SetFloat("_Blend", 0f);
		if (material.HasProperty("_SrcBlend")) material.SetFloat("_SrcBlend", (float)BlendMode.SrcAlpha);
		if (material.HasProperty("_DstBlend")) material.SetFloat("_DstBlend", (float)BlendMode.OneMinusSrcAlpha);
		if (material.HasProperty("_ZWrite")) material.SetFloat("_ZWrite", 0f);
		if (material.HasProperty("_Cull")) material.SetFloat("_Cull", (float)CullMode.Off);

		material.EnableKeyword("_SURFACE_TYPE_TRANSPARENT");
		material.SetOverrideTag("RenderType", "Transparent");
		material.renderQueue = (int)RenderQueue.Transparent;

		return material;
	}
}
