// 职责：逻辑物理体：位置/速度/角度/质量/碰撞形状（逻辑真值，表现层只读）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去掉 (Object)(object) 装箱强转与无用局部变量，魔法数字提取常量，输入判空
using System;
using System.Collections.Generic;
using UnityEngine;

public class Body
{
	// 关联的表现层同步对象（可为 null；物理本身不依赖它）
	private SyncObject hero;

	/// <summary>归属的同步对象（Hero / Minion / …；未关联时为 null）</summary>
	public SyncObject Owner
	{
		get { return hero; }
	}

	// 普攻判定半径（原值 5f）
	private const float ATTACK_RADIUS = 5f;

	// 普攻判定扇形总角，单位度（原值 120f）
	private const float ATTACK_FOV_ANGLE = 120f;

	// 技能盒半长（原值 4f）
	private const float SKILL_BOX_HALF_X = 4f;

	// 技能盒半宽（原值 8f）
	private const float SKILL_BOX_HALF_Z = 8f;

	// 技能盒偏移量（原值 4f，x 与 z 复用）
	private const float SKILL_OFFSET = 4f;

	// 输入为 null 时的一次性告警标志
	private static bool warnedNullAction;

	// 物理体编号（由 PhysicsWorld.AddBody 分配）
	public int id;

	// 质量（位置修正按质量反比分配）
	public FP Mass;

	// 逻辑位置（x/z 平面）
	public FPVector2 position;

	// 朝向，单位「度」（Unity yaw：0 度 = +Z）
	public FP angle;

	// 速度
	public FPVector2 speed;

	// 加速度（AddFroce 写入，Step 里积分）
	public FPVector2 acceleration;

	// 碰撞形状（圆或盒）
	public Shape shape;

	// 圆形碰撞体
	public Body(float x, float y, float angle, float Radius, SyncObject hero = null, float mass = 1f)
	{
		this.hero = hero;
		Mass = FP.FromFloat(mass);
		position = new FPVector2(x, y);
		speed = FPVector2.Zero;
		this.angle = FP.FromFloat(angle);
		acceleration = FPVector2.Zero;
		shape = new Circle(this, FP.FromFloat(Radius));
	}

	// 矩形碰撞体（盒中心取构造时的位置）
	public Body(float x, float y, float angle, float halfX, float halfY, SyncObject hero = null, float mass = 1f)
	{
		this.hero = hero;
		Mass = FP.FromFloat(mass);
		position = new FPVector2(x, y);
		speed = FPVector2.Zero;
		this.angle = FP.FromFloat(angle);
		acceleration = FPVector2.Zero;
		shape = new Box(new FPVector2(halfX, halfY), FP.FromFloat(angle), new FPVector2(x, y));
	}

	// 说明：原实现只有一句 float num = angle * 0.3f;（算完没用到，无副作用），已删除；
	// 方法本身保留，以免破坏现有调用方。
	public void RotationLerp(float angle, float t)
	{
	}

	// 施加力：直接把加速度设为 force / Mass
	public void AddFroce(FPVector2 force)
	{
		acceleration = force / Mass;
	}

	// 转 Unity 世界坐标（y 恒为 0）
	public Vector3 ToVecter3()
	{
		return position.ToVecter3();
	}

	// 普攻：对扇形内的其它 Body 造成伤害，返回命中列表
	public List<Body> Attack(List<Body> bodies)
	{
		List<Body> hits = new List<Body>();
		foreach (Body body in bodies)
		{
			if (body != this && IsInSector(position, shape.GetDirect(), FP.FromFloat(ATTACK_RADIUS), ATTACK_FOV_ANGLE, body.position))
			{
				hits.Add(body);
			}
		}
		if (hits.Count == 0)
		{
			return hits;
		}
		// 先收集再结算：小兵被这一下打死会在 TakeDamage 里把自己从 PhysicsWorld.bodies 摘掉，
		// 在原 foreach 里边判定边结算会触发「集合已修改」异常
		int atk = (hero as Hero).ATKValue;
		foreach (Body hit in hits)
		{
			hit.demage(atk);
		}
		return hits;
	}

	// 对关联的同步对象造成伤害（hero 为空则忽略）
	public void demage(int damage)
	{
		if (hero != null)
		{
			hero.TakeDamage(damage);
		}
	}

	// 调试用：打印半径 r 内的其它 Body（原拼写不受影响）
	public void AttackTest(List<Body> bodies, float r)
	{
		foreach (Body body in bodies)
		{
			if (body != this && (body.position - position).Magnitude().ToFloat() < r)
			{
				Debug.Log($"碰撞到{body}");
			}
		}
	}

	// 技能：身前生成临时盒，把盒内 Body 沿施法者正前方推到 SKILL_OFFSET 处
	public void Skill_Over(List<Body> bodies)
	{
		FPVector2 forward = new FPVector2(FPMathf.Sin(angle), FPMathf.Cos(angle));
		// Box 的本地 +X 是「半长」（原实现的偏移也加在 X 上），转 90° − angle 让长边朝施法者正前方
		Box skillBox = new Box(new FPVector2(SKILL_BOX_HALF_X, SKILL_BOX_HALF_Z), FP.FromFloat(90f) - angle, position + forward * FP.FromFloat(SKILL_OFFSET));
		foreach (Body body in bodies)
		{
			if (body != this && CollisionArithmetic.Collide(skillBox, body.shape, out _, out _))
			{
				FP along = FPVector2.Dot(body.position - position, forward);
				body.position += forward * (FP.FromFloat(SKILL_OFFSET) - along);
			}
		}
	}

	// 扇形判定：origin 圆心、forward 朝向、radius 半径、fovAngle 总角（度）、target 目标点
	public bool IsInSector(FPVector2 origin, FPVector2 forward, FP radius, float fovAngle, FPVector2 target)
	{
		FP radiusSq = radius * radius;
		FP cosHalfFov = FP.FromFloat((float)Math.Cos((double)fovAngle * 0.5 * Math.PI / 180.0));
		FPVector2 delta = target - origin;
		FP distSq = FPVector2.Dot(delta, delta);
		if (distSq > radiusSq)
		{
			return false;
		}
		if (distSq == FP.Zero)
		{
			return true;
		}
		FP dot = FPVector2.Dot(forward, delta);
		if (dot <= FP.Zero)
		{
			return false;
		}
		return dot * dot >= distSq * cosHalfFov * cosHalfFov;
	}

	// 本地单机输入：horizontal → x、vertical → z（与 Hero.ApplyCore 的映射一致）
	public void Apply(inputAction action)
	{
		speed.x = FP.FromFloat(action.horizontal);
		speed.z = FP.FromFloat(action.vertical);
	}

	// 联机输入：直接取服务端原样带回的移动量（Horizental 为原作者拼写）
	public void Apply(HeroPosition action)
	{
		if (action == null)
		{
			if (!warnedNullAction)
			{
				warnedNullAction = true;
				Debug.LogWarning("Body.Apply: HeroPosition 为 null，已跳过本帧输入");
			}
			return;
		}
		speed.x = FP.FromFloat(action.Horizental);
		speed.z = FP.FromFloat(action.Vertical);
		if (action.Horizental != 0f || action.Vertical != 0f)
		{
			Debug.Log($"Apply FrameID <color=#FF0000>{action.FrameID}</color> : {action.Horizental} ----- {action.Vertical}");
		}
		else
		{
			Debug.Log($"Apply{action.FrameID}: {action.Horizental} ----- {action.Vertical}");
		}
	}
}
