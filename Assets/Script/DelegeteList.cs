using System;
using UnityEngine;

public class DelegeteList : MonoBehaviour
{
	public static DelegeteList Instant;

	public Action CDCount;

	private void Awake()
	{
		Instant = this;
	}
}
