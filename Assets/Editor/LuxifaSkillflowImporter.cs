// 职责：把原游戏 skillflow XML 转成 HeroSkillAsset（菜单：Tools / 从 skillflow 生成选中角色的技能表）
// 用法：Project 窗口选中角色预制体（如 char_h_luxifa）或角色资源文件夹（如 Assets/Luxifa），再点菜单
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Xml.Linq;
using UnityEditor;
using UnityEngine;

public static class LuxifaSkillflowImporter
{
	/// <summary>解包工程的证据目录（下面有各角色的 skillflow 子目录，递归扫）</summary>
	private const string FlowDir = @"C:\Users\30695\Desktop\解包\04_吕布_特效还原_Unity\SourceEvidence";

	/// <summary>buff 流程里 mEffectTime 写的是 200000(20s)，按 6 秒挂</summary>
	private const float BuffLifeSeconds = 6f;

	/// <summary>位移距离占位：配置里落点是「相对敌人」的（敌我半径和），工程暂无选敌，先按自身正前方这个米数</summary>
	private const float MoveDistanceMeters = 4f;

	/// <summary>角色 token 别名 → 资源文件夹名（小写）</summary>
	private static readonly Dictionary<string, string> DirAlias = new Dictionary<string, string>
	{
		{ "meidusha", "medusa" },
		{ "xiaoshimei", "mia" },
	};

	[MenuItem("Tools/从 skillflow 生成选中角色的技能表", false, 1)]
	[MenuItem("Assets/从 skillflow 生成选中角色的技能表", false, 1)]
	public static void ImportSelected()
	{
		string token = ResolveToken(Selection.activeObject);
		if (string.IsNullOrEmpty(token))
		{
			Debug.LogError("[MOBA] 请先在 Project 窗口选中角色预制体（如 char_h_luxifa）或角色资源文件夹");
			return;
		}

		string assetDir = ResolveAssetDir(token);
		if (string.IsNullOrEmpty(assetDir))
		{
			Debug.LogError("[MOBA] 找不到角色资源目录：Assets/" + token + "（可在 DirAlias 里加别名）");
			return;
		}

		if (!Directory.Exists(FlowDir))
		{
			Debug.LogError("[MOBA] 找不到技能流目录：" + FlowDir);
			return;
		}

		string[] files = Directory.GetFiles(FlowDir, "*.xml", SearchOption.AllDirectories);
		List<string> mine = files.Where(f => Path.GetFileName(f).ToLowerInvariant().Contains(token)).ToList();
		if (mine.Count == 0)
		{
			Debug.LogError("[MOBA] 技能流目录里没有名字含 \"" + token + "\" 的 XML");
			return;
		}

		// 普攻：取 attack01 那个文件（里面含三段 NormalAttack）
		string attackFile = mine
			.Where(IsAttackFile)
			.OrderBy(f => Path.GetFileName(f))
			.FirstOrDefault();

		// 技能主流程：skilla / skillb / skillc + fire，排除 buff 和皮肤
		List<string> skillFiles = mine
			.Where(IsSkillFile)
			.OrderBy(f => Path.GetFileName(f))
			.ToList();

		List<string> buffFiles = mine.Where(IsBuffFile).OrderBy(f => Path.GetFileName(f)).ToList();

		List<SkillDef> attacks = new List<SkillDef>();
		if (attackFile != null)
		{
			attacks = BuildAttacks(XDocument.Load(attackFile), assetDir);
		}
		else
		{
			Debug.LogWarning("[MOBA] 没有找到普攻流程文件");
		}

		List<SkillDef> skills = new List<SkillDef>();
		foreach (string firePath in skillFiles)
		{
			string key = SkillKey(firePath);
			// 同一技能可能有多个 buff 流程（skilla01_buff / skilla01_jianjia_buff / skilla02_buff01 + buff02），全部合并
			List<string> matchedBuffs = buffFiles
				.Where(b => Path.GetFileName(b).ToLowerInvariant().Contains(key))
				.ToList();
			SkillDef def = BuildSkill(XDocument.Load(firePath), matchedBuffs, assetDir);
			skills.Add(def);
		}

		if (skills.Count == 0)
		{
			Debug.LogError("[MOBA] 没有找到技能流程文件（skilla/skillb/skillc）");
			return;
		}

		string outPath = "Assets/SkillTables/" + token + "_skilltable.asset";
		Directory.CreateDirectory(Path.GetDirectoryName(outPath));
		HeroSkillAsset asset = AssetDatabase.LoadAssetAtPath<HeroSkillAsset>(outPath);
		if (asset == null)
		{
			asset = ScriptableObject.CreateInstance<HeroSkillAsset>();
			AssetDatabase.CreateAsset(asset, outPath);
		}
		asset.attacks = attacks.ToArray();
		asset.skills = skills.ToArray();

		EditorUtility.SetDirty(asset);
		AssetDatabase.SaveAssets();
		AssetDatabase.Refresh();
		Debug.Log("[MOBA] " + token + " 技能表已生成：" + outPath +
			"（普攻 " + asset.attacks.Length + " 段，技能 " + asset.skills.Length + " 个，来源目录 " + assetDir + "）");
	}

	/// <summary>选中对象名 → 角色 token：char_h_luxifa / h_luxifa_pre / luxifa → luxifa</summary>
	private static string ResolveToken(UnityEngine.Object obj)
	{
		if (obj == null)
		{
			return null;
		}
		string name = obj.name.ToLowerInvariant();
		foreach (string prefix in new[] { "char_", "h_", "hero_" })
		{
			if (name.StartsWith(prefix))
			{
				name = name.Substring(prefix.Length);
			}
		}
		int cut = name.IndexOf('_');
		if (cut > 0)
		{
			name = name.Substring(0, cut);
		}
		return name;
	}

	/// <summary>Assets 下找与 token 同名的文件夹（含别名映射）</summary>
	private static string ResolveAssetDir(string token)
	{
		string target = token;
		string alias;
		if (DirAlias.TryGetValue(token, out alias))
		{
			target = alias;
		}
		foreach (string folder in AssetDatabase.GetSubFolders("Assets"))
		{
			if (Path.GetFileName(folder).ToLowerInvariant() == target)
			{
				return folder;
			}
		}
		return null;
	}

	private static bool IsAttackFile(string path)
	{
		string n = Path.GetFileName(path).ToLowerInvariant();
		return n.Contains("attack") && n.Contains("fire") && !n.Contains("pifu");
	}

	private static bool IsSkillFile(string path)
	{
		string n = Path.GetFileName(path).ToLowerInvariant();
		if (n.Contains("pifu") || n.Contains("buff") || n.Contains("attack") || n.Contains("bianti"))
		{
			return false;
		}
		return (n.Contains("skilla") || n.Contains("skillb") || n.Contains("skillc")) && n.Contains("fire");
	}

	private static bool IsBuffFile(string path)
	{
		string n = Path.GetFileName(path).ToLowerInvariant();
		return n.Contains("buff") && !n.Contains("pifu");
	}

	/// <summary>从 h_luxifa_skilla01_fire.xml 取 skilla01</summary>
	private static string SkillKey(string path)
	{
		return Regex.Match(Path.GetFileNameWithoutExtension(path).ToLowerInvariant(), @"skill[a-z]\d*").Value;
	}

	/// <summary>普攻：流程里每个 NormalAttack 节点各成一段</summary>
	private static List<SkillDef> BuildAttacks(XDocument doc, string assetDir)
	{
		List<SkillDef> list = new List<SkillDef>();
		foreach (XElement node in ReadNodes(doc).Values)
		{
			if (node.Name.LocalName != "NormalAttack")
			{
				continue;
			}
			string clip = Var(node, "mAnimateName");
			if (string.IsNullOrEmpty(clip))
			{
				continue;
			}
			float finish = FVar(node, "mWaitTimeFinish") / 10000f;
			list.Add(new SkillDef
			{
				animClip = clip,
				lockFrames = Mathf.Max(1, Mathf.CeilToInt(finish * 15f)),
				effects = new[]
				{
					new EffectStep
					{
						time = EffectTime(node),
						prefab = LoadPrefab(Var(node, "mEffectPath"), assetDir),
						life = Mathf.Max(1f, finish),
						anchor = EffectAnchor.Body,
						euler = Vector3.zero,
					}
				}
			});
		}
		return list.OrderBy(d => d.animClip).ToList();
	}

	/// <summary>技能：主流程 + 若干 buff 流程，合并成一条时间轴</summary>
	private static SkillDef BuildSkill(XDocument fireDoc, List<string> buffFiles, string assetDir)
	{
		SkillDef def = new SkillDef { animClip = PickAnimClip(fireDoc), lockFrames = 8 };
		List<EffectStep> steps = new List<EffectStep>();
		float finish = 0f;

		Collect(fireDoc, def, steps, 0f, ref finish, assetDir);
		foreach (string buffPath in buffFiles)
		{
			Collect(XDocument.Load(buffPath), def, steps, BuffLifeSeconds, ref finish, assetDir);
		}

		def.lockFrames = Mathf.Max(1, Mathf.CeilToInt(Mathf.Max(finish, 0.5f) * 15f));
		def.effects = steps.OrderBy(s => s.time).ToArray();
		return def;
	}

	/// <summary>取动画片段名：优先可达的 NormalAttack，都不可达就用流程里任意一个</summary>
	private static string PickAnimClip(XDocument doc)
	{
		Dictionary<int, XElement> nodes = ReadNodes(doc);
		Dictionary<int, float> enter = Propagate(nodes, ReadConnections(doc));
		string fallback = null;
		foreach (KeyValuePair<int, XElement> pair in nodes)
		{
			if (pair.Value.Name.LocalName != "NormalAttack")
			{
				continue;
			}
			string clip = Var(pair.Value, "mAnimateName");
			if (string.IsNullOrEmpty(clip))
			{
				continue;
			}
			if (enter.ContainsKey(pair.Key))
			{
				return clip;
			}
			if (fallback == null)
			{
				fallback = clip;
			}
		}
		return fallback ?? "cast";
	}

	/// <summary>收集一个流程里所有可达节点的特效；lifeOverride > 0 时用它覆盖存活时长</summary>
	private static void Collect(XDocument doc, SkillDef def, List<EffectStep> steps, float lifeOverride, ref float finish, string assetDir)
	{
		Dictionary<int, XElement> nodes = ReadNodes(doc);
		Dictionary<int, float> enter = Propagate(nodes, ReadConnections(doc));

		foreach (KeyValuePair<int, XElement> pair in nodes)
		{
			// 没有进入时刻 = 节点在流程里不可达（未接入），跳过
			float at;
			if (!enter.TryGetValue(pair.Key, out at))
			{
				continue;
			}
			XElement node = pair.Value;

			switch (node.Name.LocalName)
			{
				case "NormalAttack":
					{
						finish = Mathf.Max(finish, at + FVar(node, "mWaitTimeFinish") / 10000f);
						AddStep(steps, Var(node, "mEffectPath"), at + EffectTime(node), Life(FVar(node, "mWaitTimeFinish") / 10000f, lifeOverride), EffectAnchor.Body, null, assetDir);
						break;
					}
				case "HurtNode":
					{
						string bone = CleanBone(Var(node, "bindPointName"));
						AddStep(steps, Var(node, "graphicObjPath"), at + FVar(node, "mWaitTimeEffect") / 10000f, Life(FVar(node, "timeLen") / 10000f, lifeOverride), string.IsNullOrEmpty(bone) ? EffectAnchor.Self : EffectAnchor.Bone, bone, assetDir);
						break;
					}
				case "EffectOnActorNode":
					{
						string bone = CleanBone(Var(node, "bindPointName"));
						AddStep(steps, Var(node, "mEffectPath"), at, Life(FVar(node, "mEffectTime") / 10000f, lifeOverride), string.IsNullOrEmpty(bone) ? EffectAnchor.Self : EffectAnchor.Bone, bone, assetDir);
						break;
					}
				case "EffectOnPostionNode":
					AddStep(steps, Var(node, "mEffectPath"), at, Life(FVar(node, "mEffectTime") / 10000f, lifeOverride), EffectAnchor.TargetPoint, null, assetDir);
					break;
				case "TeleportNode":
					def.moveTime = at;
					def.moveDuration = 0f;
					def.moveDistance = MoveDistanceMeters;
					break;
				case "HeroTimeMove":
					def.moveTime = at;
					def.moveDuration = FVar(node, "movingTimeLen") / 10000f;
					def.moveDistance = MoveDistanceMeters;
					break;
				case "PlayAnimation":
					{
						string anim = Var(node, "animName");
						if (!string.IsNullOrEmpty(anim))
						{
							List<AnimStep> extra = new List<AnimStep>(def.anims ?? new AnimStep[0]);
							extra.Add(new AnimStep { time = at, clip = anim });
							def.anims = extra.ToArray();
						}
						break;
					}
			}
		}
	}

	/// <summary>特效时刻：mWaitTimeEffect 优先，为 0 时退到 mWaitTimeDamage</summary>
	private static float EffectTime(XElement node)
	{
		float effect = FVar(node, "mWaitTimeEffect") / 10000f;
		return (effect > 0f) ? effect : FVar(node, "mWaitTimeDamage") / 10000f;
	}

	/// <summary>存活时长：有覆盖值用覆盖值，否则用流程里的；至少 0.05 秒</summary>
	private static float Life(float fromFlow, float lifeOverride)
	{
		return Mathf.Max(0.05f, (lifeOverride > 0f) ? lifeOverride : fromFlow);
	}

	/// <summary>绑点名 "0" 表示没有绑点</summary>
	private static string CleanBone(string bone)
	{
		if (string.IsNullOrEmpty(bone) || bone == "0")
		{
			return null;
		}
		return bone;
	}

	private static void AddStep(List<EffectStep> steps, string effectPath, float time, float life, EffectAnchor anchor, string boneKey, string assetDir)
	{
		if (string.IsNullOrEmpty(effectPath))
		{
			return;
		}
		GameObject prefab = LoadPrefab(effectPath, assetDir);
		if (prefab == null)
		{
			Debug.LogWarning("[MOBA] 找不到特效 prefab：" + effectPath);
			return;
		}
		steps.Add(new EffectStep
		{
			time = Mathf.Max(0f, time),
			prefab = prefab,
			life = life,
			anchor = anchor,
			boneKey = boneKey ?? "",
			offset = Vector3.zero,
			euler = Vector3.zero,
		});
	}

	/// <summary>prefab/DLDeffect/LuXiFa_xxx → {角色目录}/High/Prefabs/luxifa_xxx.prefab；空壳自动换 _0 副本</summary>
	private static GameObject LoadPrefab(string sourcePath, string assetDir)
	{
		if (string.IsNullOrEmpty(sourcePath))
		{
			return null;
		}
		string file = Path.GetFileNameWithoutExtension(sourcePath).ToLowerInvariant();
		string[] roots = { assetDir + "/High/Prefabs", assetDir + "/Low/Prefabs" };
		foreach (string root in roots)
		{
			GameObject go = AssetDatabase.LoadAssetAtPath<GameObject>(root + "/" + file + ".prefab");
			if (go != null && go.GetComponentsInChildren<Renderer>(true).Length > 0)
			{
				return go;
			}
		}
		foreach (string root in roots)
		{
			GameObject copy = AssetDatabase.LoadAssetAtPath<GameObject>(root + "/" + file + "_0.prefab");
			if (copy != null)
			{
				return copy;
			}
		}
		return null;
	}

	private static Dictionary<int, XElement> ReadNodes(XDocument doc)
	{
		Dictionary<int, XElement> nodes = new Dictionary<int, XElement>();
		XElement root = doc.Root;
		XElement container = (root != null) ? root.Element("Nodes") : null;
		if (container == null)
		{
			return nodes;
		}
		foreach (XElement node in container.Elements())
		{
			XAttribute id = node.Attribute("ID");
			int value;
			if (id != null && int.TryParse(id.Value, out value))
			{
				nodes[value] = node;
			}
		}
		return nodes;
	}

	private struct Conn
	{
		public int src;
		public string outName;
		public int dst;
	}

	private static List<Conn> ReadConnections(XDocument doc)
	{
		List<Conn> list = new List<Conn>();
		XElement root = doc.Root;
		XElement container = (root != null) ? root.Element("Connections") : null;
		if (container == null)
		{
			return list;
		}
		foreach (XElement conn in container.Elements("conn"))
		{
			XElement src = conn.Element("src");
			XElement dst = conn.Element("dst");
			if (src == null || dst == null)
			{
				continue;
			}
			list.Add(new Conn
			{
				src = int.Parse(src.Attribute("node_id").Value, CultureInfo.InvariantCulture),
				outName = (string)src.Attribute("name"),
				dst = int.Parse(dst.Attribute("node_id").Value, CultureInfo.InvariantCulture),
			});
		}
		return list;
	}

	/// <summary>
	/// 从 StartNode 出发按出口时刻累加进入时刻（取最小值）；
	/// mOnDiffOut（敌对分支）直接跳过，同队/敌对二选一时只保留同队那条。
	/// </summary>
	private static Dictionary<int, float> Propagate(Dictionary<int, XElement> nodes, List<Conn> conns)
	{
		Dictionary<int, float> enter = new Dictionary<int, float>();
		foreach (KeyValuePair<int, XElement> pair in nodes)
		{
			if (pair.Value.Name.LocalName == "StartNode")
			{
				enter[pair.Key] = 0f;
				break;
			}
		}
		bool changed = true;
		while (changed)
		{
			changed = false;
			foreach (Conn conn in conns)
			{
				if (conn.outName == "mOnDiffOut")
				{
					continue;
				}
				float srcTime;
				if (!enter.TryGetValue(conn.src, out srcTime))
				{
					continue;
				}
				XElement node;
				if (!nodes.TryGetValue(conn.src, out node))
				{
					continue;
				}
				float at = srcTime + ExitTime(node, conn.outName);
				float existing;
				if (!enter.TryGetValue(conn.dst, out existing) || at < existing)
				{
					enter[conn.dst] = at;
					changed = true;
				}
			}
		}
		return enter;
	}

	/// <summary>出口对应的时刻（秒）</summary>
	private static float ExitTime(XElement node, string outName)
	{
		switch (outName)
		{
			case "mDamageOut":
				return FVar(node, "mWaitTimeDamage") / 10000f;
			case "mQiaoYaoOut":
				return FVar(node, "mWaitTimeQianYao") / 10000f;
			case "mFinishOut":
				return FVar(node, "mWaitTimeFinish") / 10000f;
			default:
				return 0f;
		}
	}

	private static string Var(XElement node, string name)
	{
		XElement v = node.Elements("var").FirstOrDefault(e => (string)e.Attribute("name") == name);
		return (v != null) ? (string)v.Attribute("val") : null;
	}

	private static float FVar(XElement node, string name)
	{
		string raw = Var(node, name);
		float value;
		if (!string.IsNullOrEmpty(raw) && float.TryParse(raw, NumberStyles.Float, CultureInfo.InvariantCulture, out value))
		{
			return value;
		}
		return 0f;
	}
}
