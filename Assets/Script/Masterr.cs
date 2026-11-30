using UnityEngine;

public class Masterr : SyncObject
{
	public int HP = 100;

	public Animator animator;

	public Body body;

	private void Start()
	{
		//IL_0014: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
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
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).transform.position = body.position.ToVecter3();
	}
}
