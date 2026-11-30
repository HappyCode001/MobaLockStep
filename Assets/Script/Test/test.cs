// 职责：遗留测试脚本，可删除
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using UnityEngine;

public class test : MonoBehaviour
{
	[SerializeField]
	private Vector3 pos1;

	[SerializeField]
	private Vector3 pos2;

	[SerializeField]
	private Vector3 pos3;

	[SerializeField]
	private Vector3 pos4;

	[SerializeField]
	private Vector3 pos5;

	[SerializeField]
	private Vector3 pos6;

	private void Start()
	{
		FP zero = FP.Zero;
		FP degree = new FP(5898240L);
		FP degree2 = new FP(11796480L);
		FP degree3 = new FP(17694720L);
		FP degree4 = new FP(1966080L);
		MonoBehaviour.print((object)$"Sin 0={FPMathf.Sin(zero)}  30={FPMathf.Sin(degree4)}  90={FPMathf.Sin(degree)}  180={FPMathf.Sin(degree2)}  270={FPMathf.Sin(degree3)}");
		MonoBehaviour.print((object)$"Cos 0={FPMathf.Cos(zero)}  90={FPMathf.Cos(degree)}  180={FPMathf.Cos(degree2)}");
	}

	private void Update()
	{
		pos1 = GameManeger.Instance.PhysicsWorld.bodies[0].position.ToVecter3();
		pos2 = GameManeger.Instance.PhysicsWorld.bodies[1].position.ToVecter3();
		pos3 = GameManeger.Instance.PhysicsWorld.bodies[2].position.ToVecter3();
	}
}
