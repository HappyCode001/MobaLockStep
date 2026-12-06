// 职责：对局总入口：英雄表/输入分发/快照/同步校验/HUD/帧率
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转/多余局部变量，OnGUI 拆出私有方法（绘制顺序/坐标/字号/颜色阈值不变）
using System.Collections.Generic;
using UnityEngine;

/// <summary>对局总入口：英雄生成与清理、输入分发、关键帧快照/追帧、同步校验、HUD、帧率。</summary>
public class GameManeger : MonoBehaviour
{
	/// <summary>目标渲染帧率；逻辑帧固定 15Hz（见 InputCollection 采样），与此值无关。</summary>
	public const int TargetFrameRate = 120;

	/// <summary>服务端约定的 A 侧玩家 ID（与场景里 KcpClient.conv 的 55/66 对应）。</summary>
	private const string PlayerIdA = "55";

	/// <summary>全局单例（Awake 里赋值）。</summary>
	public static GameManeger Instance;

	/// <summary>离线单机测试：true 时关闭 NetObeject，输入直接走 InputCollection.actions。</summary>
	public bool isLocalTest = false;

	/// <summary>断网模拟（Inspector）：勾上后 KcpClient 丢弃全部收发，3 秒后自动重连。</summary>
	public bool SimulateDisconnect = false;

	private bool lastSimulateDisconnect;

	/// <summary>KcpClient 所在的对象；联机模式 Awake 里 SetActive(true)。</summary>
	public GameObject NetObeject;

	/// <summary>操作延迟（毫秒，EMA 平滑）；-1 表示暂无数据，HUD 显示 --。</summary>
	public float OpLatencyMs = -1f;

	/// <summary>安卓虚拟摇杆 prefab（仅 Android 平台实例化）。</summary>
	public GameObject AndroidInput;

	/// <summary>地图根节点（CreateMap 用）。</summary>
	public GameObject MapRoot;

	/// <summary>本地端口配置（当前逻辑未使用，保留序列化字段）。</summary>
	public int localPort;

	public Canvas Canvas;

    /// <summary>本地英雄 prefab（PlayerID 55）。</summary>
    public GameObject HostHeroPF;

	/// <summary>本地英雄实例。</summary>
	public GameObject HostHero;

	/// <summary>远端英雄 prefab（PlayerID 66）。</summary>
	public GameObject RemoteHeroPF;

	/// <summary>远端英雄实例。</summary>
	public GameObject RemoteHero;

	/// <summary>小兵/木桩 prefab。</summary>
	public GameObject MasterFp;

	/// <summary>小兵/木桩实例。</summary>
	public GameObject Master;

	/// <summary>物理世界（Awake 里创建，每个逻辑帧 Step 一次）。</summary>
	public PhysicsWorld PhysicsWorld;

	/// <summary>网络客户端（Awake 顺序不定，可能为 null；统一用 Net 属性取）。</summary>
	public KcpClient KcpClient;

	/// <summary>PlayerID → Hero，本局所有英雄（含本地/远端）。</summary>
	public Dictionary<string, Hero> HeroTb = new Dictionary<string, Hero>();

	// ★ [修复] KcpClient 可能挂在 NetObeject 上而比本脚本晚 Awake（或者 NetObeject 未激活/未配置）：
	// Awake 里 `KcpClient = KcpClient.Instance` 取到的可能就是 null（2026-11-30 场景重建后实测：
	// InitHero 第 338 行 `KcpClient.conv`、InputCollection 上行 `GameManeger.Instance.KcpClient` 双 NRE）。
	// 统一走这里，用时兜底取一次静态单例。
	private KcpClient Net
	{
		get
		{
			if (KcpClient == null)
			{
				KcpClient = KcpClient.Instance;
			}
			return KcpClient;
		}
	}

	private GUIStyle hudStyle;

	private void Awake()
	{
		Instance = this;
		ApplyFrameRate();
		PhysicsWorld = new PhysicsWorld();
		if (isLocalTest)
		{
			if (NetObeject != null)
			{
				NetObeject.SetActive(false);
			}
			InitHero_Local();
			GameObject inputManager = new GameObject("InputManager");
			inputManager.AddComponent<InputCollection>().isTest = isLocalTest;
		}
		else
		{
			// ★ [修复] NetObeject 未赋值时原来的 SetActive 会抛 NRE，把整个 Awake 打断
			if (NetObeject != null)
			{
				NetObeject.SetActive(true);
			}
			else
			{
				LogTags.Config("GameManeger.NetObeject 未赋值，KcpClient 可能没被激活");
			}
			KcpClient = KcpClient.Instance;
		}
	}

	private void Start()
	{
		// ★ [修复] Unity 保证所有 Awake 跑完才进 Start，此时 KcpClient.Instance 一定已赋值
		//（包括 NetObeject.SetActive 触发的那次 Awake）。这里补一次，避免字段一直是 null。
		if (KcpClient == null)
		{
			KcpClient = KcpClient.Instance;
		}
		if (KcpClient == null)
		{
			LogTags.ConfigError("场景里找不到 KcpClient（KcpClient.Instance 为空），联机模式无法收发报文");
		}
	}

	private void Update()
	{
		if (SimulateDisconnect != lastSimulateDisconnect)
		{
			lastSimulateDisconnect = SimulateDisconnect;
			LogTags.Drop("断网模拟：" + (SimulateDisconnect ? "开（丢弃所有收发）" : "关（等待自动重连）"));
		}
		// 本地单测：输入队列有货就是一个逻辑帧（Apply → Step → Tick，顺序不可换）
		if (isLocalTest && InputCollection.actions.Count > 0)
		{
			HostHero.GetComponent<Hero>().Apply(InputCollection.actions.Dequeue());
			PhysicsWorld.Step();
			TimerManager.Instance.Tick();
		}
	}

	private void OnGUI()
	{
		KcpClient net = KcpClient.Instance;
		if (net == null)
		{
			return;
		}
		EnsureHudStyle();
		float fps = (Time.smoothDeltaTime > 0f) ? (1f / Time.smoothDeltaTime) : 0f;
		int queueCount = (ResolvingPakege.Instant != null) ? ResolvingPakege.Instant.MesPackages.Count : 0;
		string frameText = (net.LastFrame < 0) ? "--" : net.LastFrame.ToString();
		DrawHud(net, OpLatencyMs, fps, queueCount, frameText);
	}

	/// <summary>HUD 样式懒创建：GUI.skin 只能在 OnGUI 内访问，故首次绘制时才创建（语义不可改）。</summary>
	private void EnsureHudStyle()
	{
		if (hudStyle == null)
		{
			hudStyle = new GUIStyle(GUI.skin.label);
			hudStyle.alignment = TextAnchor.MiddleCenter;
		}
	}

	/// <summary>画 HUD：背景 → 网络延迟 → 操作延迟 → 状态行（顺序、坐标、字号、颜色均不可改）。</summary>
	private void DrawHud(KcpClient net, float opLatencyMs, float fps, int queueCount, string frameText)
	{
		float rttMs = net.RttMs;
		bool reconnecting = net.IsReconnecting;
		bool interrupted = SimulateDisconnect || reconnecting;
		BuildLatencyText(rttMs, reconnecting, out string latencyText, out Color latencyColor);
		BuildOpLatencyText(opLatencyMs, interrupted, out string opText, out Color opColor);

		int titleSize = Mathf.Clamp(Mathf.RoundToInt((float)Screen.height / 42f), 16, 34);
		int smallSize = Mathf.RoundToInt((float)titleSize * 0.6f);
		float boxWidth = Mathf.Min(620f, (float)Screen.width * 0.9f);
		float boxHeight = (float)titleSize * 2f + (float)smallSize + 34f;
		float screenHeight = Screen.height;
		Rect safeArea = Screen.safeArea;
		float top = screenHeight - safeArea.yMax;
		Rect box = new Rect(((float)Screen.width - boxWidth) * 0.5f, top + 10f, boxWidth, boxHeight);

		Color savedColor = GUI.color;
		GUI.color = new Color(0f, 0f, 0f, 0.45f);
		GUI.DrawTexture(box, Texture2D.whiteTexture);
		GUI.color = savedColor;

		float y = box.y + 6f;
		hudStyle.fontSize = titleSize;
		hudStyle.normal.textColor = latencyColor;
		GUI.Label(new Rect(box.x, y, boxWidth, (float)titleSize + 8f), latencyText, hudStyle);
		y += (float)titleSize + 10f;
		hudStyle.normal.textColor = opColor;
		GUI.Label(new Rect(box.x, y, boxWidth, (float)titleSize + 8f), opText, hudStyle);
		y += (float)titleSize + 8f;
		hudStyle.fontSize = smallSize;
		hudStyle.normal.textColor = new Color(1f, 1f, 1f, 0.7f);
		GUI.Label(new Rect(box.x, y, boxWidth, (float)smallSize + 6f), $"FPS {fps:F0}   帧 {frameText}   队列 {queueCount}", hudStyle);
	}

	/// <summary>网络延迟行文案与颜色（阈值 60/120；断网模拟、重连中、无数据显示 --）。</summary>
	private void BuildLatencyText(float rttMs, bool reconnecting, out string text, out Color color)
	{
		if (SimulateDisconnect)
		{
			text = "网络延迟  -- ms（断网模拟）";
			color = Color.red;
		}
		else if (reconnecting)
		{
			text = "网络延迟  -- ms（重连中）";
			color = Color.yellow;
		}
		else if (rttMs < 0f)
		{
			text = "网络延迟  -- ms";
			color = Color.gray;
		}
		else
		{
			text = $"网络延迟  {rttMs:F0} ms";
			if (rttMs < 60f)
			{
				color = Color.green;
			}
			else
			{
				color = (rttMs < 120f) ? Color.yellow : Color.red;
			}
		}
	}

	/// <summary>操作延迟行文案与颜色（阈值 130/220；断网/重连/无数据显示 --）。</summary>
	private void BuildOpLatencyText(float opLatencyMs, bool interrupted, out string text, out Color color)
	{
		if (interrupted || opLatencyMs < 0f)
		{
			text = "操作延迟  -- ms";
			color = Color.gray;
		}
		else
		{
			text = $"操作延迟  {opLatencyMs:F0} ms";
			if (opLatencyMs < 130f)
			{
				color = Color.green;
			}
			else
			{
				color = (opLatencyMs < 220f) ? Color.yellow : Color.red;
			}
		}
	}

	/// <summary>应用一条逻辑帧的双方输入；log 参数沿用原作者签名（当前未参与逻辑）。</summary>
	public void DateAssign(Herolist herolist, bool log = true)
	{
		foreach (HeroPosition player in herolist.Players)
		{
			HeroTb.TryGetValue(player.Player.ToString(), out Hero hero);
			if (hero == null)
			{
				// ★ [修复] 服务端给了本端不认识的 PlayerID（例如初始化竞态）时，不要让整帧抛异常
				continue;
			}
			hero.Apply(player);
			KcpClient net = KcpClient.Instance;
			if (player.ClientMs > 0 && net != null && !net.Replaying && player.Player == (int)net.conv)
			{
				double latencyMs = KcpClient.NowMs - (double)player.ClientMs;
				if (latencyMs >= 0.0 && latencyMs < 5000.0)
				{
					OpLatencyMs = (OpLatencyMs < 0f) ? ((float)latencyMs) : (OpLatencyMs * 0.7f + (float)latencyMs * 0.3f);
				}
			}
		}
		PhysicsWorld.Step();
		TimerManager.Instance.Tick();
	}

	/// <summary>状态校验和：按 PlayerID 排序累加（纯整数，跨端一致，每 5 帧上报一次）。</summary>
	public int ComputeStateHash()
	{
		long hash = 17L;
		foreach (string playerId in GetSortedPlayerIds())
		{
			Hero hero = HeroTb[playerId];
			if (hero == null)
			{
				continue;
			}
			hash = hash * 31 + ((playerId == PlayerIdA) ? 1 : 2);
			hash = hash * 31 + hero.HP;
			Body body = hero.body;
			if (body != null)
			{
				hash = hash * 31 + body.position.x.Raw;
				hash = hash * 31 + body.position.z.Raw;
				hash = hash * 31 + body.angle.Raw;
				hash = hash * 31 + body.speed.x.Raw;
				hash = hash * 31 + body.speed.z.Raw;
			}
		}
		return (int)(hash ^ (hash >> 32));
	}

	/// <summary>抓取关键帧（每 75 帧上传一次）；位置/角度用 FP.Raw 存 int64，跨端一致。</summary>
	public StateSnapshot CaptureSnapshot(int frame)
	{
		StateSnapshot snapshot = new StateSnapshot
		{
			Frame = frame
		};
		foreach (string playerId in GetSortedPlayerIds())
		{
			Hero hero = HeroTb[playerId];
			if (hero == null)
			{
				continue;
			}
			HeroState state = new HeroState
			{
				Player = int.Parse(playerId),
				Hp = hero.HP,
				Atkcd = hero.ATKCD,
				ComboCooldown = hero.ComboCooldown,
				MoveFrames = hero.MoveFrames,
				MoveEndX = hero.MoveEndX.Raw,
				MoveEndZ = hero.MoveEndZ.Raw
			};
			if (hero.body != null)
			{
				state.X = hero.body.position.x.Raw;
				state.Z = hero.body.position.z.Raw;
				state.Angle = hero.body.angle.Raw;
			}
			snapshot.Heroes.Add(state);
		}
		return snapshot;
	}

	/// <summary>应用服务端关键帧：直接覆盖逻辑真值并立即贴合渲染（追帧不滑行）。</summary>
	public void ApplySnapshot(StateSnapshot snap)
	{
		foreach (HeroState state in snap.Heroes)
		{
			if (!HeroTb.TryGetValue(state.Player.ToString(), out Hero hero) || hero == null)
			{
				continue;
			}
			Body body = hero.body;
			if (body != null)
			{
				body.position = new FPVector2(new FP(state.X), new FP(state.Z));
				body.angle = new FP(state.Angle);
				body.speed = FPVector2.Zero;
				hero.SnapRender();
			}
			//hero.HP = state.Hp;
			hero.ATKCD = state.Atkcd;
			hero.ComboCooldown = state.ComboCooldown;
			hero.MoveFrames = state.MoveFrames;
			hero.MoveEndX = new FP(state.MoveEndX);
			hero.MoveEndZ = new FP(state.MoveEndZ);
		}
	}

	/// <summary>离线单机开局：实例化双方英雄 + 木桩，并把主相机对到本地英雄。</summary>
	public void InitHero_Local()
	{
		// ★ [修复] 离线单机路径同样要防 prefab/相机缺失，否则 Awake 直接中断
		if (HostHeroPF == null || RemoteHeroPF == null)
		{
			LogTags.ConfigError("GameManeger.HostHeroPF / RemoteHeroPF 未赋值，无法生成英雄");
			return;
		}
		HostHero = Instantiate<GameObject>(HostHeroPF);
		RemoteHero = Instantiate<GameObject>(RemoteHeroPF);
		if (MasterFp != null)
		{
			Master = Instantiate<GameObject>(MasterFp);
			Master.transform.position = new Vector3(-6f, 0f, 6f);
		}
		Camera mainCam = Camera.main;
		MOBACameraFollow follow = (mainCam != null) ? mainCam.GetComponent<MOBACameraFollow>() : null;
		if (follow != null)
		{
			follow.SetTarget(HostHero.transform);
		}
		else
		{
			LogTags.Config("主相机没有 MOBACameraFollow，不跟随本地英雄");
		}
	}

	/// <summary>联机开局/重连：清场 → 按 PlayerList 生成双方英雄 → 相机/AI 输入挂载。</summary>
	public void InitHero(PlayerList list)
	{
		// ★ [修复] 只摘旧英雄的 body，不碰小兵：原来 bodies.Clear() 把小兵也从物理世界摘掉，
		// 而 Minion.registered 仍是 true → Register() 提前返回，小兵永远回不来（位置冻住、不参与碰撞）。
		// CDCount 也不再一刀清空（那会让 Minion/MinionAI 的 ticking 卡在 true，Hook() 永远挂不上）；
		// 旧英雄改为在 Hero.OnDestroy 里自己摘回调和 body。
		if (PhysicsWorld != null)
		{
			foreach (Hero hero in HeroTb.Values)
			{
				if (hero != null && hero.body != null)
				{
					PhysicsWorld.bodies.Remove(hero.body);
				}
			}
		}
		foreach (Hero hero in HeroTb.Values)
		{
			if (hero != null)
			{
				Destroy(hero.gameObject);
			}
		}
		HeroTb.Clear();
		// ★ [修复] prefab 引用没挂上时，原来的 Instantiate(null) 会抛异常并中断整批报文处理
		if (HostHeroPF == null || RemoteHeroPF == null)
		{
			LogTags.ConfigError("GameManeger.HostHeroPF / RemoteHeroPF 未赋值，无法生成英雄");
			return;
		}
		if (KcpClient.Instance != null)
		{
			KcpClient.Instance.LastFrame = int.MinValue;
		}
		// ★ [定角色] 主机角色固定归 PlayerIdA("55")，其余归远程角色：两台机器算出来一样，与「我是谁」无关。
		// 谁操控哪个只看自己那台的 KcpClient.conv —— conv=55 的那台操控主机角色，conv=66 的那台操控远程角色。
		KcpClient net = Net;
		List<string> playerIds = new List<string>(list.PlayerID);
		playerIds.Sort();
		string selfId = ((net != null) ? net.conv.ToString() : ((playerIds.Count > 0) ? playerIds[0] : PlayerIdA));
		HostHero = null;
		RemoteHero = null;
		foreach (string playerId in playerIds)
		{
			bool isHost = playerId == PlayerIdA;
			GameObject go = Instantiate(isHost ? HostHeroPF : RemoteHeroPF);
			go.transform.position = (isHost ? new Vector3(6f, 0f, 6f) : new Vector3(-6f, 0f, -6f));
			go.name = playerId;
			HeroTb.Add(playerId, go.GetComponent<Hero>());
			if (isHost)
			{
				HostHero = go;
			}
			else
			{
				RemoteHero = go;
			}
		}
		Hero localHero = null;
		HeroTb.TryGetValue(selfId, out localHero);
		if (localHero == null)
		{
			return;
		}
		// ★ [修复] 场景重建后 Camera.main / MOBACameraFollow 可能缺失，表现层不能让逻辑入口抛异常
		Camera mainCam = Camera.main;
		MOBACameraFollow follow = (mainCam != null) ? mainCam.GetComponent<MOBACameraFollow>() : null;
		if (follow == null && mainCam != null)
		{
			// ★ [修复] 主相机没挂跟随脚本时运行时补一个，否则镜头永远停在一个地方（看起来像"人不动"）
			follow = mainCam.gameObject.AddComponent<MOBACameraFollow>();
			LogTags.Config("主相机没有 MOBACameraFollow，已运行时补挂（建议在场景里手动挂上并保存）");
		}
		if (follow != null)
		{
			follow.SetTarget(localHero.transform);
		}
		if (Application.platform == RuntimePlatform.Android)
		{
			if (AndroidInput != null)
			{
				Instantiate(AndroidInput);
			}
		}
		else if (localHero.GetComponent<InputCollection>() == null)
		{
			InputCollection inputCollection = localHero.gameObject.AddComponent<InputCollection>();
			inputCollection.isTest = isLocalTest;
		}
		string remoteId = "";
		foreach (string id in list.PlayerID)
		{
			if (id != selfId)
			{
				remoteId = id;
				break;
			}
		}
		LogTags.Start($"英雄已生成：本地 {selfId} / 远端 {remoteId}");
	}

	/// <summary>地图初始化（当前只遍历一次 MapRoot 子节点；保留调用以维持原有副作用）。</summary>
	public void CreateMap()
	{
		// ◇ [优化] 原来的 foreach 循环体为空（反编译残留），只保留遍历调用本身
		MapRoot.GetComponentsInChildren<Transform>();
	}

	private static void ApplyFrameRate()
	{
		QualitySettings.vSyncCount = 0;
		Application.targetFrameRate = TargetFrameRate;
	}

	private void OnApplicationFocus(bool hasFocus)
	{
		// 从后台回来系统会重置帧率，这里重设一次
		if (hasFocus)
		{
			ApplyFrameRate();
		}
	}

	private void OnDestroy()
	{
		// ★ [修复] 原来读序列化字段，字段为 null 时 DIspose 不会执行 → socket / 线程泄漏
		KcpClient net = Net;
		if (net != null)
		{
			net.DIspose();
		}
	}

	/// <summary>按序号排序的玩家 ID 快照：校验和与关键帧都要按同一顺序遍历，保证两端一致。</summary>
	private List<string> GetSortedPlayerIds()
	{
		List<string> playerIds = new List<string>(HeroTb.Keys);
		playerIds.Sort(string.CompareOrdinal);
		return playerIds;
	}
}
