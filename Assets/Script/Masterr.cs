// 职责：小兵（SyncObject 派生，可被攻击）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using UnityEngine;

public class Masterr : SyncObject
{
	public int HP = 100;

	public Animator animator;

	public Body body;

	private void Start()
	{
		animator = ((Component)this).GetComponentInChildren<Animator>();
		body = new Body(((Component)this).transform.position.x, ((Component)this).transform.position.z, 0f, 1f, this);
		GameManeger.Instance.PhysicsWorld.AddBody(body);
	}

	public override void TakeDamage(int damage)
	{
		HP -= damage;
		MonoBehaviour.print((object)"Master ------");
		if (HP <= 0)
		{
			MonoBehaviour.print((object)"Master is dead");
		}
	}

	private void Update()
	{
		((Component)this).transform.position = body.position.ToVecter3();
	}
}
