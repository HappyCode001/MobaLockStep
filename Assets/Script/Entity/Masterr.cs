// 职责：小兵（SyncObject 派生，可被攻击）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转、print 改 Debug.Log、补 PhysicsWorld/body 判空、公开字段加注释
using UnityEngine;

public class Masterr : SyncObject
{
	/// <summary>小兵当前血量（初始 100）</summary>
	public int HP = 100;

	/// <summary>模型上的 Animator（Start 时从子物体缓存）</summary>
	public Animator animator;

	/// <summary>逻辑物理体（Update 只做表现跟随，不反向写 body）</summary>
	public Body body;

	/// <summary>碰撞半径（Body 用；未启动时也能在 Inspector 调）</summary>
	[SerializeField]
	private float BodyRadius = 1f;

	/// <summary>PhysicsWorld 未就绪的警告只打一次</summary>
	private bool warnedNoWorld;

	private void Start()
	{
		animator = GetComponentInChildren<Animator>();
		body = new Body(transform.position.x, transform.position.z, 0f, BodyRadius, this);
		if (GameManeger.Instance == null || GameManeger.Instance.PhysicsWorld == null)
		{
			if (!warnedNoWorld)
			{
				warnedNoWorld = true;
				Debug.LogWarning($"[小兵] {name}：GameManeger/PhysicsWorld 未就绪，body 未加入物理世界。", this);
			}
			return;
		}
		GameManeger.Instance.PhysicsWorld.AddBody(body);
	}

	public override void TakeDamage(int damage)
	{
		HP -= damage;
		Debug.Log("Master ------");
		if (HP <= 0)
		{
			Debug.Log("Master is dead");
		}
	}

	private void Update()
	{
		if (body == null)
		{
			return;
		}
		transform.position = body.position.ToVecter3();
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
