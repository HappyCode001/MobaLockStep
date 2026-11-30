using System;

public class Circle : Shape
{
	public Body b;

	public FP Radius;

	public FPVector2 pos => b.position;

	public FP rot => b.angle;

	public Circle(Body b, FP radius)
	{
		this.b = b;
		Radius = radius;
	}

	public override FPVector2 GetDirect()
	{
		return new FPVector2(FPMathf.Sin(rot), FPMathf.Cos(rot));
	}

	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
