// 职责：遗留测试脚本，可删除
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using UnityEngine;

public class StratTest : MonoBehaviour
{
	private Body hero = new Body(0f, 0f, 0f, 1f);

	private Body hero1 = new Body(4f, 4f, 0f, 1f);

	private Body wall = new Body(5f, -5f, 30f, 2f, 1f, null, 0f);

	private PhysicsWorld world = new PhysicsWorld();

	public GameObject b1;

	public GameObject wallz;

	private KcpClient kcp;

	private void Start()
	{
		world.AddBody(hero);
		world.AddBody(hero1);
		world.AddBody(wall);
	}

	private void FixedUpdate()
	{
		world.Step();
	}

	private void Update()
	{
		float axis = Input.GetAxis("Vertical");
		float axis2 = Input.GetAxis("Horizontal");
		float axis3 = Input.GetAxis("Mouse X");
		if (InputCollection.actions.Count > 0)
		{
			inputAction action = InputCollection.actions.Dequeue();
			hero.Apply(action);
		}
		((Component)this).gameObject.transform.position = new Vector3(hero.position.x.ToFloat(), 0f, hero.position.z.ToFloat());
		((Component)this).gameObject.transform.eulerAngles = new Vector3(0f, hero.angle.ToFloat(), 0f);
		b1.transform.position = new Vector3(hero1.position.x.ToFloat(), 0f, hero1.position.z.ToFloat());
		wallz.transform.position = wall.position.ToVecter3();
		wallz.transform.eulerAngles = new Vector3(0f, wall.angle.ToFloat(), 0f);
		if (!Input.GetKey((KeyCode)101))
		{
		}
	}
}
