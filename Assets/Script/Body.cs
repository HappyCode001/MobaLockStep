using System;
using System.Collections.Generic;
using UnityEngine;
using Object = UnityEngine.Object;

public class Body
{
	private SyncObject hero;

	public int id;

	public FP Mass;

	public FPVector2 position;

	public FP angle;

	public FPVector2 speed;

	public FPVector2 acceleration;

	public Shape shape;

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

	public void RotationLerp(float angle, float t)
	{
		float num = angle * 0.3f;
	}

	public void AddFroce(FPVector2 force)
	{
		acceleration = force / Mass;
	}

	public Vector3 ToVecter3()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_000f: Unknown result type (might be due to invalid IL or missing references)
		return position.ToVecter3();
	}

	public List<Body> Attack(List<Body> bodies)
	{
		List<Body> list = new List<Body>();
		foreach (Body body in bodies)
		{
			if (body != this && IsInSector(position, shape.GetDirect(), FP.FromFloat(5f), 120f, body.position))
			{
				list.Add(body);
				body.demage((hero as Hero).ATKValue);
			}
		}
		return list;
	}

	public void demage(int damage)
	{
		if ((Object)(object)hero != (Object)null)
		{
			hero.TakeDamage(damage);
		}
	}

	public void AttackTest(List<Body> bodies, float r)
	{
		foreach (Body body in bodies)
		{
			if (body != this && (body.position - position).Magnitude().ToFloat() < r)
			{
				Debug.Log((object)("碰撞到" + body.ToString()));
			}
		}
	}

	public void Skill_Over(List<Body> bodies)
	{
		Box a = new Box(new FPVector2(4f, 8f), FP.FromFloat(0f), position + new FPVector2(4f, 0f));
		position += new FPVector2(FP.Zero, FP.FromFloat(4f));
		foreach (Body body in bodies)
		{
			if (body != this && CollisionArithmetic.Collide(a, body.shape, out var _, out var _))
			{
				FP fP = position.z - body.position.z;
				FP fP2 = FP.FromFloat(4f) + fP;
				body.position.z += fP2;
			}
		}
	}

	public bool IsInSector(FPVector2 origin, FPVector2 forward, FP radius, float fovAngle, FPVector2 target)
	{
		FP fP = radius * radius;
		FP fP2 = FP.FromFloat((float)Math.Cos((double)fovAngle * 0.5 * Math.PI / 180.0));
		FPVector2 fPVector = target - origin;
		FP fP3 = FPVector2.Dot(fPVector, fPVector);
		if (fP3 > fP)
		{
			return false;
		}
		if (fP3 == FP.Zero)
		{
			return true;
		}
		FP fP4 = FPVector2.Dot(forward, fPVector);
		if (fP4 <= FP.Zero)
		{
			return false;
		}
		return fP4 * fP4 >= fP3 * fP2 * fP2;
	}

	public void Apply(inputAction action)
	{
		speed.x = FP.FromFloat(action.vertical);
		speed.z = FP.FromFloat(action.horizontal);
	}

	public void Apply(HeroPosition action)
	{
		speed.x = FP.FromFloat(action.Horizental);
		speed.z = FP.FromFloat(action.Vertical);
		if (action.Horizental != 0f || action.Vertical != 0f)
		{
			Debug.Log((object)$"Apply FrameID <color=#FF0000>{action.FrameID}</color> : {action.Horizental} ----- {action.Vertical}");
		}
		else
		{
			Debug.Log((object)$"Apply{action.FrameID}: {action.Horizental} ----- {action.Vertical}");
		}
	}
}
