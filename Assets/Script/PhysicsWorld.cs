// 职责：物理世界：步进、重力/摩擦力、O(n²) 碰撞检测
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System.Collections.Generic;

public class PhysicsWorld
{
	public List<Body> bodies = new List<Body>();

	public int bodyID = 1;

	public FP Fixed_DT = FP.FromFloat(1f / 60f);

	public int FrarmeCount = 0;

	public void AddBody(Body body)
	{
		body.id = bodyID;
		bodies.Add(body);
		bodyID++;
	}

	public void Step()
	{
		foreach (Body body in bodies)
		{
			body.speed += body.acceleration * Fixed_DT;
			body.position += body.speed * Fixed_DT * FP.FromInt(15);
		}
		List<CollisionInfoPair?> list = new List<CollisionInfoPair?>();
		for (int i = 0; i < bodies.Count; i++)
		{
			for (int j = i + 1; j < bodies.Count; j++)
			{
				Body a = bodies[i];
				Body b = bodies[j];
				CollisionInfoPair? item = CollisionDetection(a, b);
				if (item.HasValue)
				{
					list.Add(item);
				}
			}
		}
		SolvePosition(list);
		FrarmeCount++;
		DelegeteList.Instant.CDCount?.Invoke();
	}

	private CollisionInfoPair? CollisionDetection(Body A, Body B)
	{
		if (CollisionArithmetic.Collide(A.shape, B.shape, out var n, out var d))
		{
			return new CollisionInfoPair
			{
				A = A,
				B = B,
				Normal = n,
				Penetration = d
			};
		}
		return null;
	}

	public void SolvePosition(List<CollisionInfoPair?> infos)
	{
		foreach (CollisionInfoPair? info in infos)
		{
			FP fP = info.Value.A.Mass + info.Value.B.Mass;
			FPVector2 fPVector = info.Value.Normal * (info.Value.Penetration / fP);
			info.Value.A.position -= fPVector * info.Value.A.Mass;
			info.Value.B.position += fPVector * info.Value.B.Mass;
		}
	}
}
