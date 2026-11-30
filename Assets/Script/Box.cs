using System;

public class Box : Shape
{
	public FPVector2 HalfExtents;

	public FP Sin;

	public FP Cos;

	public FPVector2 pos;

	public FP rot;

	public Box(FPVector2 halfExtents, FP angle, FPVector2 pos)
	{
		rot = angle;
		Sin = FPMathf.Sin(rot);
		Cos = FPMathf.Cos(rot);
		this.pos = pos;
		HalfExtents = halfExtents;
	}

	public override FPVector2 GetDirect()
	{
		throw new NotImplementedException();
	}

	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
