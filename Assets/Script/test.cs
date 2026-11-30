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
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		pos1 = GameManeger.Instance.PhysicsWorld.bodies[0].position.ToVecter3();
		pos2 = GameManeger.Instance.PhysicsWorld.bodies[1].position.ToVecter3();
		pos3 = GameManeger.Instance.PhysicsWorld.bodies[2].position.ToVecter3();
	}
}
