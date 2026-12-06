// 职责：小兵 AI：找最近英雄、直线追击、进范围停下攻击、连招动画
using System;
using System.Collections.Generic;
using UnityEngine;

public class MinionAI : MonoBehaviour
{
	[SerializeField]
	private float AggroRange = 12f;

	[SerializeField]
	private float LeashRange = 16f;

	[SerializeField]
	private float MoveSpeed = 0.6f;

	private const int RetargetFrames = 10;
	private const float StopMargin = 0.05f;

	private Minion minion;
	private Body body;
	private Animator animator;
	private Hero target;
	private int retargetTimer;
	private int combo = 1;
	private bool ticking;

	private readonly List<Hero> heroes = new List<Hero>();

	private void Awake()
	{
		minion = GetComponent<Minion>();
		animator = GetComponentInChildren<Animator>();
	}

	private void Start()
	{
		Hook();
	}

	private void Update()
	{
		if (!ticking)
		{
			Hook();
		}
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
		dl.CDCount += Tick;
		ticking = true;
	}

	private void OnDestroy()
	{
		DelegeteList dl = DelegeteList.Instant;
		if (dl != null)
		{
			dl.CDCount -= Tick;
		}
	}

	private void Tick()
	{
		if (minion == null)
		{
			return;
		}
		body = minion.body;
		if (body == null)
		{
			return;
		}
		if (minion.HP <= 0)
		{
			body.speed = FPVector2.Zero;
			SetRun(false);
			return;
		}

		if (retargetTimer > 0)
		{
			retargetTimer--;
		}
		if (target != null && (!Alive(target) || target.body == null || Distance(target.body) > LeashRange))
		{
			target = null;
		}
		if (target == null && retargetTimer <= 0)
		{
			target = FindNearest();
			retargetTimer = RetargetFrames;
		}
		if (target == null)
		{
			body.speed = FPVector2.Zero;
			SetRun(false);
			return;
		}

		if (Distance(target.body) <= StopDistance(target.body) + StopMargin)
		{
			body.speed = FPVector2.Zero;
			Face(target.body.position);
			SetRun(false);
			if (minion.TryAttack(target.body))
			{
				PlayAttack();
			}
		}
		else
		{
			Move(target.body.position);
			SetRun(true);
		}
	}

	private Hero FindNearest()
	{
		heroes.Clear();
		GameManeger gm = GameManeger.Instance;
		if (gm == null)
		{
			return null;
		}
		// ★ [修复] 联机要按 PlayerID 升序遍历，两台机器顺序才一致（原来先塞 HostHero/RemoteHero
		// 再走 Dictionary.Values，顺序不保证 —— 距离相等时两端选出的目标可能不同，会分叉）
		if (gm.HeroTb != null && gm.HeroTb.Count > 0)
		{
			List<string> ids = new List<string>(gm.HeroTb.Keys);
			ids.Sort();
			for (int i = 0; i < ids.Count; i++)
			{
				Add(gm.HeroTb[ids[i]]);
			}
		}
		else
		{
			// 单机自测：InitHero_Local 不填 HeroTb，只有这两个引用
			Add(gm.HostHero);
			Add(gm.RemoteHero);
		}

		Hero best = null;
		float bestDistance = AggroRange;
		for (int i = 0; i < heroes.Count; i++)
		{
			float distance = Distance(heroes[i].body);
			if (distance <= bestDistance)
			{
				bestDistance = distance;
				best = heroes[i];
			}
		}
		return best;
	}

	private void Add(GameObject go)
	{
		if (go != null)
		{
			Add(go.GetComponent<Hero>());
		}
	}

	private void Add(Hero hero)
	{
		if (hero == null || hero.HP <= 0 || hero.body == null || heroes.Contains(hero))
		{
			return;
		}
		heroes.Add(hero);
	}

	private float StopDistance(Body other)
	{
		return minion.AttackRange + Radius(body) + Radius(other);
	}

	private float Distance(Body other)
	{
		if (body == null || other == null)
		{
			return float.MaxValue;
		}
		return (other.position - body.position).Magnitude().ToFloat();
	}

	private void Move(FPVector2 destination)
	{
		FPVector2 delta = destination - body.position;
		float dx = delta.x.ToFloat();
		float dz = delta.z.ToFloat();
		float length = (float)Math.Sqrt(dx * dx + dz * dz);
		if (length <= 0.0001f)
		{
			return;
		}
		body.speed = new FPVector2(dx / length * MoveSpeed, dz / length * MoveSpeed);
		body.angle = FP.FromFloat((float)Math.Atan2(dx, dz) * 57.29578f);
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

	private void SetRun(bool run)
	{
		if (animator != null)
		{
			animator.SetBool("run", run);
		}
	}

	private void PlayAttack()
	{
		if (animator == null)
		{
			return;
		}
		animator.SetTrigger("a" + combo);
		combo = (combo >= 3) ? 1 : combo + 1;
	}

	private static bool Alive(Hero hero)
	{
		return hero != null && hero.HP > 0;
	}

	private static float Radius(Body target)
	{
		Circle circle = target.shape as Circle;
		return (circle != null) ? circle.Radius.ToFloat() : 0f;
	}

	/// <summary>黄圈索敌、青圈停下攻击的圆心距离、红线当前目标</summary>
	private void OnDrawGizmosSelected()
	{
		Minion m = (minion != null) ? minion : GetComponent<Minion>();
		if (m == null)
		{
			return;
		}
		Vector3 center = transform.position + Vector3.up * 0.03f;
		Gizmos.color = Color.yellow;
		DrawCircle(center, AggroRange);
		Gizmos.color = Color.cyan;
		DrawCircle(center, m.AttackRange + 2f);
		if (target != null && target.body != null)
		{
			Gizmos.color = Color.red;
			Gizmos.DrawLine(center, target.body.position.ToVecter3());
		}
	}

	private static void DrawCircle(Vector3 center, float radius)
	{
		int segments = 48;
		Vector3 previous = center + new Vector3(0f, 0f, radius);
		for (int i = 1; i <= segments; i++)
		{
			float radians = 360f * i / segments * Mathf.Deg2Rad;
			Vector3 current = center + new Vector3(Mathf.Sin(radians) * radius, 0f, Mathf.Cos(radians) * radius);
			Gizmos.DrawLine(previous, current);
			previous = current;
		}
	}
}
