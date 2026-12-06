// 职责：物理世界：步进、重力/摩擦力、O(n²) 碰撞检测
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：碰撞对列表改字段复用（去掉每逻辑帧 new List），补判空 + 一次性告警
using System.Collections.Generic;
using UnityEngine;

public class PhysicsWorld
{
	// 全部物理体（逻辑真值，表现层只读）
	public List<Body> bodies = new List<Body>();

	// 下一个要分配的物理体编号
	public int bodyID = 1;

	// 物理步长（秒）；位置积分另外再乘 15，见 Step
	public FP Fixed_DT = FP.FromFloat(1f / 60f);

	// 已执行的物理帧数（原拼写 Frarme 保留）
	public int FrarmeCount = 0;

	// 位置积分倍率（原值 15；属时序常量，禁止改动）
	private const int POSITION_SCALE = 15;

	// 碰撞对缓存：每逻辑帧 Clear 后复用（前提：Step 不重入，CD 回调里也不会调 Step）
	private readonly List<CollisionInfoPair?> collisionPairs = new List<CollisionInfoPair?>();

	// 一次性告警标志，避免逻辑帧路径刷屏
	private static bool warnedNullBody;

	// 一次性告警标志：场景里缺 DelegeteList 时只警告一次
	private static bool warnedNoDelegeteList;

	// 登记物理体：分配编号后加入列表
	public void AddBody(Body body)
	{
		if (body == null)
		{
			if (!warnedNullBody)
			{
				warnedNullBody = true;
				Debug.LogWarning("PhysicsWorld.AddBody: body 为 null，已忽略");
			}
			return;
		}
		body.id = bodyID;
		bodies.Add(body);
		bodyID++;
	}

	// 推进一个逻辑帧：积分 → O(n²) 碰撞检测 → 位置修正 → CD 回调
	public void Step()
	{
		foreach (Body body in bodies)
		{
			body.speed += body.acceleration * Fixed_DT;
			body.position += body.speed * Fixed_DT * FP.FromInt(POSITION_SCALE);
		}
		List<CollisionInfoPair?> pairs = collisionPairs;
		pairs.Clear();
		for (int i = 0; i < bodies.Count; i++)
		{
			for (int j = i + 1; j < bodies.Count; j++)
			{
				Body a = bodies[i];
				Body b = bodies[j];
				// 英雄之间不做位置修正：允许互相重叠，不再互相挤开（其它组合照旧）
				if (a.Owner is Hero && b.Owner is Hero)
				{
					continue;
				}
				CollisionInfoPair? item = CollisionDetection(a, b);
				if (item.HasValue)
				{
					pairs.Add(item);
				}
			}
		}
		SolvePosition(pairs);
		FrarmeCount++;
		DelegeteList dl = DelegeteList.Instant;
		if (dl == null)
		{
			if (!warnedNoDelegeteList)
			{
				warnedNoDelegeteList = true;
				Debug.LogWarning("PhysicsWorld.Step: DelegeteList.Instant 为空，跳过 CD 回调");
			}
			return;
		}
		dl.CDCount?.Invoke();
	}

	// 单对形状检测；未碰撞返回 null
	private CollisionInfoPair? CollisionDetection(Body A, Body B)
	{
		if (CollisionArithmetic.Collide(A.shape, B.shape, out FPVector2 n, out FP d))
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

	// 按质量分配位置修正：穿透量沿法线推开，质量大的位移小
	public void SolvePosition(List<CollisionInfoPair?> infos)
	{
		foreach (CollisionInfoPair? info in infos)
		{
			CollisionInfoPair pair = info.Value;
			FP massSum = pair.A.Mass + pair.B.Mass;
			FPVector2 offset = pair.Normal * (pair.Penetration / massSum);
			pair.A.position -= offset * pair.A.Mass;
			pair.B.position += offset * pair.B.Mass;
		}
	}
}
