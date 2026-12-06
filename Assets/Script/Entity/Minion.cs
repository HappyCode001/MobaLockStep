// 职责：小兵：三种攻击范围、受击、手动普攻
using System;
using UnityEngine;

public enum MinionType
{
	Melee,
	Ranged,
	Siege
}

public class Minion : SyncObject
{
	[Header("类型")]
	[SerializeField]
	private MinionType type = MinionType.Melee;

	[Header("攻击范围（米，按体表算）")]
	[SerializeField]
	private float meleeRange = 1.5f;

	[SerializeField]
	private float rangedRange = 5f;

	[SerializeField]
	private float siegeRange = 7.5f;

	[Header("属性")]
	public int HP = 100;

	public int ATKValue = 10;

	[SerializeField]
	private int AttackIntervalFrames = 15;

	[Header("表现")]
	[SerializeField]
	private float ModelYawOffset = 0f;

	[Header("碰撞")]
	/// <summary>碰撞半径（Body 用；未启动时也能在 Inspector 调）</summary>
	[SerializeField]
	private float BodyRadius ;

	public Body body;

	public int AttackCooldown;

	private bool registered;
	private bool dead;
	private bool ticking;

	public float AttackRange
	{
		get
		{
			if (type == MinionType.Ranged)
			{
				return rangedRange;
			}
			if (type == MinionType.Siege)
			{
				return siegeRange;
			}
			return meleeRange;
		}
	}

	private void Awake()
	{
		body = new Body(transform.position.x, transform.position.z, transform.eulerAngles.y, BodyRadius, this);
		Register();
	}

	private void Start()
	{
		Register();
		Hook();
	}

	private void Update()
	{
		if (body == null)
		{
			return;
		}
		if (!registered)
		{
			Register();
		}
		if (!ticking)
		{
			Hook();
		}
		if (!registered)
		{
			return;
		}
		transform.position = body.position.ToVecter3();
		transform.eulerAngles = new Vector3(0f, body.angle.ToFloat() + ModelYawOffset, 0f);
	}

	private void Register()
	{
		if (registered || body == null)
		{
			return;
		}
		GameManeger gm = GameManeger.Instance;
		if (gm == null || gm.PhysicsWorld == null)
		{
			return;
		}
		gm.PhysicsWorld.AddBody(body);
		registered = true;
	}

	private void Hook()
	{
		if (ticking)
		{
			return;
		}
		DelegeteList dl = DelegeteList.Instant;
		if (dl == null)
		{
			return;
		}
		dl.CDCount += OnLogicTick;
		ticking = true;
	}

	private void OnLogicTick()
	{
		if (AttackCooldown > 0)
		{
			AttackCooldown--;
		}
	}

	/// <summary>目标是否在范围内：圆心距离 ≤ 攻击范围 + 双方半径</summary>
	public bool IsInAttackRange(Body target)
	{
		if (body == null || target == null)
		{
			return false;
		}
		FP range = FP.FromFloat(AttackRange) + Radius(body) + Radius(target);
		FPVector2 delta = target.position - body.position;
		return FPVector2.Dot(delta, delta) <= range * range;
	}

	/// <summary>冷却和范围都满足才出招手</summary>
	public bool TryAttack(Body target)
	{
		if (dead || body == null || target == null || target == body)
		{
			return false;
		}
		if (AttackCooldown > 0 || !IsInAttackRange(target))
		{
			return false;
		}
		Face(target.position);
		target.demage(ATKValue);
		AttackCooldown = Mathf.Max(1, AttackIntervalFrames);
		return true;
	}

	private void Face(FPVector2 point)
	{
		FPVector2 delta = point - body.position;
		if (delta.x == FP.Zero && delta.z == FP.Zero)
		{
			return;
		}
		body.angle = FP.FromFloat((float)Math.Atan2(delta.x.ToFloat(), delta.z.ToFloat()) * 57.29578f);
	}

	public override void TakeDamage(int damage)
	{
		if (dead)
		{
			return;
		}
		HP -= damage;
		if (HP <= 0)
		{
			dead = true;
			HP = 0;
			Remove();
			Destroy(gameObject);
		}
	}

	private void Remove()
	{
		GameManeger gm = GameManeger.Instance;
		if (gm != null && gm.PhysicsWorld != null && body != null)
		{
			gm.PhysicsWorld.bodies.Remove(body);
		}
		registered = false;
	}

	private void OnDestroy()
	{
		DelegeteList dl = DelegeteList.Instant;
		if (dl != null)
		{
			dl.CDCount -= OnLogicTick;
		}
		Remove();
	}

	private static FP Radius(Body target)
	{
		Circle circle = target.shape as Circle;
		return (circle != null) ? circle.Radius : FP.Zero;
	}

	/// <summary>Scene 视图：绿色碰撞圈（未启动时按 Inspector 的 BodyRadius 画）</summary>
	private void OnDrawGizmos()
	{
		Gizmos.color = Color.green;
		Vector3 center = (body != null) ? body.position.ToVecter3() : transform.position;
		DrawCircle(center + Vector3.up * 0.03f, BodyRadius);
	}

	private static void DrawCircle(Vector3 center, float radius)
	{
		int segments = 32;
		Vector3 previous = center + new Vector3(radius, 0f, 0f);
		for (int i = 1; i <= segments; i++)
		{
			float radians = 360f * i / segments * Mathf.Deg2Rad;
			Vector3 current = center + new Vector3(Mathf.Cos(radians) * radius, 0f, Mathf.Sin(radians) * radius);
			Gizmos.DrawLine(previous, current);
			previous = current;
		}
	}
}
