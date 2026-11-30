// 职责：移动端输入采样：虚拟摇杆/攻击/技能按钮 → 15Hz 生成 HeroPosition
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转与无用 using、protobuf 只序列化一次、提 const 与注释（采样时序不变）
using System;
using Google.Protobuf;
using UnityEngine;

public class AndroidInput : MonoBehaviour
{
	// 虚拟摇杆（移动方向）
	public VirtualJoyStick joystick;

	// 技能按钮
	public VirtualButten skillButton;

	// 普攻按钮
	public VirtualButten attackButton;

	private int FrameId = 0;

	private int PlayerId = 0;

	private float horizontal = 0f;

	private float vertical = 0f;

	private float rotation = 0f;

	private bool attack = false;

	private bool skill_1 = false;

	private float time = 0f;

	// 采样周期：15Hz（原值 0.0666f）
	private const float SampleInterval = 0.0666f;

	// 摇杆死区平方（原值 0.0001f，即 0.01 的平方）
	private const float DeadZoneSqr = 0.0001f;

	private void OnEnable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.AddListener(OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.AddListener(OnAttack);
		}
	}

	private void OnAttack()
	{
		attack = true;
	}

	private void OnJump()
	{
		skill_1 = true;
	}

	private void OnDisable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.RemoveListener(OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.RemoveListener(OnAttack);
		}
	}

	private void Start()
	{
		PlayerId = (int)KcpClient.Instance.conv;
	}

	private void Update()
	{
		Vector2 stick = ((joystick != null) ? joystick.Value : Vector2.zero);
		if (stick.sqrMagnitude < DeadZoneSqr)
		{
			stick = Vector2.zero;
		}
		horizontal = stick.x;
		vertical = stick.y;
		time += Time.deltaTime;
		if (time >= SampleInterval)
		{
			HeroPosition heroPosition = new HeroPosition
			{
				FrameID = FrameId,
				Player = PlayerId,
				Vertical = vertical,
				Horizental = horizontal,
				Rotation = rotation,
				Attack = attack,
				Skill = skill_1,
				ClientMs = (long)KcpClient.NowMs
			};
			// 上行报文：4 字节小端 mesType=1 + protobuf body（body 只序列化一次）
			byte[] header = BitConverter.GetBytes(1);
			byte[] body = heroPosition.ToByteArray();
			byte[] array = new byte[header.Length + body.Length];
			Buffer.BlockCopy(header, 0, array, 0, header.Length);
			Buffer.BlockCopy(body, 0, array, header.Length, body.Length);
			// ★ [修复] 同上：GameManeger.KcpClient 在 Awake 顺序不当时为 null，这里不能让采样抛异常
			KcpClient net = KcpClient.Instance;
			if (net != null)
			{
				net.SendAsync(array, array.Length);
			}
			// 按钮是「一次性触发」：发完这一帧就清标志（顺序不要提前）
			attack = false;
			skill_1 = false;
			FrameId++;
			time -= SampleInterval;
		}
	}
}
