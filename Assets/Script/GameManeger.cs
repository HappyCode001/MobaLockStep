// 职责：对局总入口：英雄表/输入分发/快照/同步校验/HUD/帧率
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System.Collections.Generic;
using UnityEngine;
using Object = UnityEngine.Object;

public class GameManeger : MonoBehaviour
{
	public const int TargetFrameRate = 120;

	public static GameManeger Instance;

	public bool isLocalTest = false;

	public bool SimulateDisconnect = false;

	private bool lastSimulateDisconnect;

	public GameObject NetObeject;

	public float OpLatencyMs = -1f;

	public GameObject AndroidInput;

	public GameObject MapRoot;

	public int localPort;

	public GameObject HostHeroPF;

	public GameObject HostHero;

	public GameObject RemoteHeroPF;

	public GameObject RemoteHero;

	public GameObject MasterFp;

	public GameObject Master;

	public PhysicsWorld PhysicsWorld;

	public KcpClient KcpClient;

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

	public Dictionary<string, Hero> HeroTb = new Dictionary<string, Hero>();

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
			GameObject val = new GameObject("InputManager");
			val.AddComponent<InputCollection>();
			val.GetComponent<InputCollection>().isTest = isLocalTest;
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
				Debug.LogWarning((object)"[配置] GameManeger.NetObeject 未赋值，KcpClient 可能没被激活");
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
			Debug.LogError((object)"[配置] 场景里找不到 KcpClient（KcpClient.Instance 为空），联机模式无法收发报文");
		}
	}

	private void Update()
	{
		if (SimulateDisconnect != lastSimulateDisconnect)
		{
			lastSimulateDisconnect = SimulateDisconnect;
			Debug.LogWarning((object)("[测试] 断网模拟：" + (SimulateDisconnect ? "开（丢弃所有收发）" : "关（等待自动重连）")));
		}
		if (isLocalTest && InputCollection.actions.Count > 0)
		{
			HostHero.GetComponent<Hero>().Apply(InputCollection.actions.Dequeue());
			PhysicsWorld.Step();
			TimerManager.Instance.Tick();
		}
	}

	private void OnGUI()
	{
		if (!((Object)(object)KcpClient.Instance == (Object)null))
		{
			if (hudStyle == null)
			{
				hudStyle = new GUIStyle(GUI.skin.label);
				hudStyle.alignment = (TextAnchor)4;
			}
			float rttMs = KcpClient.Instance.RttMs;
			float opLatencyMs = OpLatencyMs;
			float num = ((Time.smoothDeltaTime > 0f) ? (1f / Time.smoothDeltaTime) : 0f);
			int num2 = (((Object)(object)ResolvingPakege.Instant != (Object)null) ? ResolvingPakege.Instant.MesPackages.Count : 0);
			string arg = ((KcpClient.Instance.LastFrame < 0) ? "--" : KcpClient.Instance.LastFrame.ToString());
			bool flag = SimulateDisconnect || KcpClient.Instance.IsReconnecting;
			string text;
			Color textColor;
			if (SimulateDisconnect)
			{
				text = "网络延迟  -- ms（断网模拟）";
				textColor = Color.red;
			}
			else if (KcpClient.Instance.IsReconnecting)
			{
				text = "网络延迟  -- ms（重连中）";
				textColor = Color.yellow;
			}
			else if (rttMs < 0f)
			{
				text = "网络延迟  -- ms";
				textColor = Color.gray;
			}
			else
			{
				text = $"网络延迟  {rttMs:F0} ms";
				if (rttMs < 60f)
				{
					textColor = Color.green;
				}
				else
				{
					textColor = ((rttMs < 120f) ? Color.yellow : Color.red);
				}
			}
			string text2;
			Color textColor2;
			if (flag || opLatencyMs < 0f)
			{
				text2 = "操作延迟  -- ms";
				textColor2 = Color.gray;
			}
			else
			{
				text2 = $"操作延迟  {opLatencyMs:F0} ms";
				if (opLatencyMs < 130f)
				{
					textColor2 = Color.green;
				}
				else
				{
					textColor2 = ((opLatencyMs < 220f) ? Color.yellow : Color.red);
				}
			}
			int num3 = Mathf.Clamp(Mathf.RoundToInt((float)Screen.height / 42f), 16, 34);
			int num4 = Mathf.RoundToInt((float)num3 * 0.6f);
			float num5 = Mathf.Min(620f, (float)Screen.width * 0.9f);
			float num6 = (float)num3 * 2f + (float)num4 + 34f;
			float num7 = Screen.height;
			Rect safeArea = Screen.safeArea;
			float num8 = num7 - safeArea.yMax;
			Rect val = new Rect(((float)Screen.width - num5) * 0.5f, num8 + 10f, num5, num6);
			Color color = GUI.color;
			GUI.color = new Color(0f, 0f, 0f, 0.45f);
			GUI.DrawTexture(val, (Texture)(object)Texture2D.whiteTexture);
			GUI.color = color;
			float num9 = val.y + 6f;
			hudStyle.fontSize = num3;
			hudStyle.normal.textColor = textColor;
			GUI.Label(new Rect(val.x, num9, num5, (float)num3 + 8f), text, hudStyle);
			num9 += (float)num3 + 10f;
			hudStyle.normal.textColor = textColor2;
			GUI.Label(new Rect(val.x, num9, num5, (float)num3 + 8f), text2, hudStyle);
			num9 += (float)num3 + 8f;
			hudStyle.fontSize = num4;
			hudStyle.normal.textColor = new Color(1f, 1f, 1f, 0.7f);
			GUI.Label(new Rect(val.x, num9, num5, (float)num4 + 6f), $"FPS {num:F0}   帧 {arg}   队列 {num2}", hudStyle);
		}
	}

	private void FixedUpdate()
	{
	}

	public void DateAssign(Herolist herolist, bool log = true)
	{
		foreach (HeroPosition player in herolist.Players)
		{
			string key = player.Player.ToString();
			HeroTb.TryGetValue(key, out var value);
			value.Apply(player);
			if (player.ClientMs > 0 && (Object)(object)KcpClient.Instance != (Object)null && !KcpClient.Instance.Replaying && player.Player == (int)KcpClient.Instance.conv)
			{
				double num = KcpClient.NowMs - (double)player.ClientMs;
				if (num >= 0.0 && num < 5000.0)
				{
					OpLatencyMs = ((OpLatencyMs < 0f) ? ((float)num) : (OpLatencyMs * 0.7f + (float)num * 0.3f));
				}
			}
		}
		PhysicsWorld.Step();
		TimerManager.Instance.Tick();
	}

	public int ComputeStateHash()
	{
		List<string> list = new List<string>(HeroTb.Keys);
		list.Sort(string.CompareOrdinal);
		long num = 17L;
		foreach (string item in list)
		{
			Hero hero = HeroTb[item];
			if (!((Object)(object)hero == (Object)null))
			{
				num = num * 31 + ((item == "55") ? 1 : 2);
				num = num * 31 + hero.HP;
				Body body = hero.body;
				if (body != null)
				{
					num = num * 31 + body.position.x.Raw;
					num = num * 31 + body.position.z.Raw;
					num = num * 31 + body.angle.Raw;
					num = num * 31 + body.speed.x.Raw;
					num = num * 31 + body.speed.z.Raw;
				}
			}
		}
		return (int)(num ^ (num >> 32));
	}

	public StateSnapshot CaptureSnapshot(int frame)
	{
		StateSnapshot stateSnapshot = new StateSnapshot
		{
			Frame = frame
		};
		List<string> list = new List<string>(HeroTb.Keys);
		list.Sort(string.CompareOrdinal);
		foreach (string item in list)
		{
			Hero hero = HeroTb[item];
			if (!((Object)(object)hero == (Object)null))
			{
				HeroState heroState = new HeroState
				{
					Player = int.Parse(item),
					Hp = hero.HP,
					Atkcd = hero.ATKCD,
					ComboCooldown = hero.ComboCooldown
				};
				if (hero.body != null)
				{
					heroState.X = hero.body.position.x.Raw;
					heroState.Z = hero.body.position.z.Raw;
					heroState.Angle = hero.body.angle.Raw;
				}
				stateSnapshot.Heroes.Add(heroState);
			}
		}
		return stateSnapshot;
	}

	public void ApplySnapshot(StateSnapshot snap)
	{
		foreach (HeroState hero in snap.Heroes)
		{
			if (HeroTb.TryGetValue(hero.Player.ToString(), out var value) && !((Object)(object)value == (Object)null))
			{
				Body body = value.body;
				if (body != null)
				{
					body.position = new FPVector2(new FP(hero.X), new FP(hero.Z));
					body.angle = new FP(hero.Angle);
					body.speed = FPVector2.Zero;
					value.SnapRender();
				}
				value.HP = hero.Hp;
				value.ATKCD = hero.Atkcd;
				value.ComboCooldown = hero.ComboCooldown;
			}
		}
	}

	public void InitHero_Local()
	{
		// ★ [修复] 离线单机路径同样要防 prefab/相机缺失，否则 Awake 直接中断
		if (HostHeroPF == null || RemoteHeroPF == null)
		{
			Debug.LogError((object)"[配置] GameManeger.HostHeroPF / RemoteHeroPF 未赋值，无法生成英雄");
			return;
		}
		HostHero = Object.Instantiate<GameObject>(HostHeroPF);
		RemoteHero = Object.Instantiate<GameObject>(RemoteHeroPF);
		if (MasterFp != null)
		{
			Master = Object.Instantiate<GameObject>(MasterFp);
			Master.transform.position = new Vector3(-6f, 0f, 6f);
		}
		Camera mainCam = Camera.main;
		MOBACameraFollow follow = ((mainCam != null) ? ((Component)mainCam).GetComponent<MOBACameraFollow>() : null);
		if (follow != null)
		{
			follow.SetTarget(HostHero.transform);
		}
		else
		{
			Debug.LogWarning((object)"[配置] 主相机没有 MOBACameraFollow，不跟随本地英雄");
		}
	}

	public void InitHero(PlayerList list)
	{
		foreach (Hero value2 in HeroTb.Values)
		{
			if ((Object)(object)value2 != (Object)null)
			{
				Object.Destroy((Object)(object)((Component)value2).gameObject);
			}
		}
		HeroTb.Clear();
		// ★ [修复] prefab 引用没挂上时，原来的 Instantiate(null) 会抛异常并中断整批报文处理
		if (HostHeroPF == null || RemoteHeroPF == null)
		{
			Debug.LogError((object)"[配置] GameManeger.HostHeroPF / RemoteHeroPF 未赋值，无法生成英雄");
			return;
		}
		if (PhysicsWorld != null)
		{
			PhysicsWorld.bodies.Clear();
		}
		if ((Object)(object)DelegeteList.Instant != (Object)null)
		{
			DelegeteList.Instant.CDCount = null;
		}
		if ((Object)(object)KcpClient.Instance != (Object)null)
		{
			KcpClient.Instance.LastFrame = int.MinValue;
		}
		foreach (string item in list.PlayerID)
		{
			if (item == 55.ToString())
			{
				HostHero = Object.Instantiate<GameObject>(HostHeroPF);
				HostHero.transform.position = new Vector3(6f, 0f, 6f);
				((Object)HostHero).name = item;
			}
			else
			{
				RemoteHero = Object.Instantiate<GameObject>(RemoteHeroPF);
				RemoteHero.transform.position = new Vector3(-6f, 0f, -6f);
				((Object)RemoteHero).name = item;
			}
		}
		foreach (string item2 in list.PlayerID)
		{
			if (item2 == 55.ToString())
			{
				HeroTb.Add(55.ToString(), HostHero.GetComponent<Hero>());
			}
			else
			{
				HeroTb.Add(item2, RemoteHero.GetComponent<Hero>());
			}
		}
		Hero value = null;
		// ★ [修复] 原来直接读序列化字段 KcpClient，Awake 顺序不对时为 null → 这里 NRE
		//（2026-11-30 场景重建后实测：ResolvingPakege.Resolve → InitHero 第 338 行）
		KcpClient net = Net;
		string selfId;
		if (net != null)
		{
			selfId = net.conv.ToString();
		}
		else
		{
			selfId = ((HeroTb.Count > 0) ? new List<string>(HeroTb.Keys)[0] : "55");
			Debug.LogWarning((object)("[配置] 取不到 KcpClient.conv，临时用 " + selfId + " 认定本地英雄"));
		}
		HeroTb.TryGetValue(selfId, out value);
		if (!((Object)(object)value == (Object)null))
		{
			// ★ [修复] 场景重建后 Camera.main / MOBACameraFollow 可能缺失，表现层不能让逻辑入口抛异常
			Camera mainCam = Camera.main;
			MOBACameraFollow follow = ((mainCam != null) ? ((Component)mainCam).GetComponent<MOBACameraFollow>() : null);
			if (follow != null)
			{
				follow.SetTarget(((Component)value).transform);
			}
			else
			{
				Debug.LogWarning((object)"[配置] 主相机没有 MOBACameraFollow，不跟随本地英雄");
			}
			if ((int)Application.platform == 11)
			{
				if (AndroidInput != null)
				{
					Object.Instantiate<GameObject>(AndroidInput);
				}
			}
			else if ((Object)(object)((Component)value).GetComponent<InputCollection>() == (Object)null)
			{
				InputCollection inputCollection = ((Component)value).gameObject.AddComponent<InputCollection>();
				inputCollection.isTest = isLocalTest;
			}
		}
	}

	public void CreateMap()
	{
		Transform[] componentsInChildren = MapRoot.GetComponentsInChildren<Transform>();
		foreach (Transform val in componentsInChildren)
		{
		}
	}

	private static void ApplyFrameRate()
	{
		QualitySettings.vSyncCount = 0;
		Application.targetFrameRate = 120;
	}

	private void OnApplicationFocus(bool hasFocus)
	{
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
}


