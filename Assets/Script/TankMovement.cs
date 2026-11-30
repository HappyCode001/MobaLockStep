using System.Collections.Generic;
using UnityEngine;

public class TankMovement : MonoBehaviour
{
	private FP _posX;

	private FP _posY;

	private FP _speed = FP.FromFloat(6f);

	private FP _step = FP.FromFloat(0.02f);

	private List<byte> _inputLog = new List<byte>();

	private bool _isReplaying = false;

	private int _replayIndex = 0;

	private int _tick = 0;

	private FP mapMin = FP.FromFloat(-8f);

	private FP mapMax = FP.FromFloat(8f);

	private FP _obstacleX = FP.FromFloat(5f);

	private FP _obstacleY = FP.Zero;

	private FP _obstacleHalfW = FP.FromFloat(1f);

	private FP _obstacleHalfH = FP.FromFloat(1f);

	private FP _tankRadius = FP.FromFloat(0.4f);

	private void Start()
	{
		_posX = FP.Zero;
		_posY = FP.Zero;
	}

	private void FixedUpdate()
	{
		//IL_098c: Unknown result type (might be due to invalid IL or missing references)
		_tick++;
		byte b = 0;
		if (!_isReplaying)
		{
			if (Input.GetKey((KeyCode)119))
			{
				b = 1;
			}
			if (Input.GetKey((KeyCode)115))
			{
				b = 2;
			}
			if (Input.GetKey((KeyCode)97))
			{
				b = 3;
			}
			if (Input.GetKey((KeyCode)100))
			{
				b = 4;
			}
			_inputLog.Add(b);
		}
		else if (_replayIndex < _inputLog.Count)
		{
			b = _inputLog[_replayIndex];
			_replayIndex++;
		}
		if (b == 1)
		{
			FP fP = _speed * _step;
			_posY += fP;
			if (CheckCircleVsAABB(_posX, _posY, _tankRadius, _obstacleX, _obstacleY, _obstacleHalfW, _obstacleHalfH))
			{
				FP fP2 = _posX - _obstacleX;
				FP fP3 = _posY - _obstacleY;
				if (fP2.Raw == 0L && fP3.Raw == 0)
				{
					fP2 = FP.FromFloat(1f);
				}
				FP fP4 = _obstacleHalfW + _tankRadius - FP.Abs(_posX - _obstacleX);
				FP fP5 = _obstacleHalfH + _tankRadius - FP.Abs(_posY - _obstacleY);
				if (fP4 < fP5)
				{
					if (_posX > _obstacleX)
					{
						_posX += fP4;
					}
					else
					{
						_posX -= fP4;
					}
				}
				else if (_posY > _obstacleY)
				{
					_posY += fP5;
				}
				else
				{
					_posY -= fP5;
				}
			}
			if (_posY > mapMax)
			{
				_posY = mapMax;
			}
		}
		if (b == 2)
		{
			FP fP6 = _speed * _step;
			_posY -= fP6;
			if (CheckCircleVsAABB(_posX, _posY, _tankRadius, _obstacleX, _obstacleY, _obstacleHalfW, _obstacleHalfH))
			{
				FP fP7 = _posX - _obstacleX;
				FP fP8 = _posY - _obstacleY;
				if (fP7.Raw == 0L && fP8.Raw == 0)
				{
					fP7 = FP.FromFloat(1f);
				}
				FP fP9 = _obstacleHalfW + _tankRadius - FP.Abs(_posX - _obstacleX);
				FP fP10 = _obstacleHalfH + _tankRadius - FP.Abs(_posY - _obstacleY);
				if (fP9 < fP10)
				{
					if (_posX > _obstacleX)
					{
						_posX += fP9;
					}
					else
					{
						_posX -= fP9;
					}
				}
				else if (_posY > _obstacleY)
				{
					_posY += fP10;
				}
				else
				{
					_posY -= fP10;
				}
			}
			if (_posY < mapMin)
			{
				_posY = mapMin;
			}
		}
		if (b == 3)
		{
			FP fP11 = _speed * _step;
			_posX -= fP11;
			if (CheckCircleVsAABB(_posX, _posY, _tankRadius, _obstacleX, _obstacleY, _obstacleHalfW, _obstacleHalfH))
			{
				FP fP12 = _posX - _obstacleX;
				FP fP13 = _posY - _obstacleY;
				if (fP12.Raw == 0L && fP13.Raw == 0)
				{
					fP12 = FP.FromFloat(1f);
				}
				FP fP14 = _obstacleHalfW + _tankRadius - FP.Abs(_posX - _obstacleX);
				FP fP15 = _obstacleHalfH + _tankRadius - FP.Abs(_posY - _obstacleY);
				if (fP14 < fP15)
				{
					if (_posX > _obstacleX)
					{
						_posX += fP14;
					}
					else
					{
						_posX -= fP14;
					}
				}
				else if (_posY > _obstacleY)
				{
					_posY += fP15;
				}
				else
				{
					_posY -= fP15;
				}
			}
			if (_posX < mapMin)
			{
				_posX = mapMin;
			}
		}
		if (b == 4)
		{
			FP fP16 = _speed * _step;
			_posX += fP16;
			if (CheckCircleVsAABB(_posX, _posY, _tankRadius, _obstacleX, _obstacleY, _obstacleHalfW, _obstacleHalfH))
			{
				FP fP17 = _posX - _obstacleX;
				FP fP18 = _posY - _obstacleY;
				if (fP17.Raw == 0L && fP18.Raw == 0)
				{
					fP17 = FP.FromFloat(1f);
				}
				FP fP19 = _obstacleHalfW + _tankRadius - FP.Abs(_posX - _obstacleX);
				FP fP20 = _obstacleHalfH + _tankRadius - FP.Abs(_posY - _obstacleY);
				if (fP19 < fP20)
				{
					if (_posX > _obstacleX)
					{
						_posX += fP19;
					}
					else
					{
						_posX -= fP19;
					}
				}
				else if (_posY > _obstacleY)
				{
					_posY += fP20;
				}
				else
				{
					_posY -= fP20;
				}
			}
			if (CheckCircleVsAABB(_posX, _posY, _tankRadius, _obstacleX, _obstacleY, _obstacleHalfW, _obstacleHalfH))
			{
				FP fP21 = _posX - _obstacleX;
				FP fP22 = _posY - _obstacleY;
				if (fP21.Raw == 0L && fP22.Raw == 0)
				{
					fP21 = FP.FromFloat(1f);
				}
				FP fP23 = _obstacleHalfW + _tankRadius - FP.Abs(_posX - _obstacleX);
				FP fP24 = _obstacleHalfH + _tankRadius - FP.Abs(_posY - _obstacleY);
				if (fP23 < fP24)
				{
					if (_posX > _obstacleX)
					{
						_posX += fP23;
					}
					else
					{
						_posX -= fP23;
					}
				}
				else if (_posY > _obstacleY)
				{
					_posY += fP24;
				}
				else
				{
					_posY -= fP24;
				}
			}
			if (_posX > mapMax)
			{
				_posX = mapMax;
			}
		}
		((Component)this).transform.position = new Vector3(_posX.ToFloat(), 0f, _posY.ToFloat());
	}

	private void Update()
	{
		if (Input.GetKeyDown((KeyCode)114) && !_isReplaying && _inputLog.Count > 0)
		{
			_posX = FP.Zero;
			_posY = FP.Zero;
			_isReplaying = true;
			_replayIndex = 0;
			Debug.Log((object)("开始回放！共录制了 " + _inputLog.Count + " 帧逻辑。"));
		}
	}

	private bool CheckCircleVsAABB(FP cx, FP cy, FP radius, FP rx, FP ry, FP halfW, FP halfH)
	{
		FP value = cx - rx;
		FP value2 = cy - ry;
		FP fP = FP.Abs(value);
		FP fP2 = FP.Abs(value2);
		FP fP3 = ((fP > halfW) ? halfW : fP);
		FP fP4 = ((fP2 > halfH) ? halfH : fP2);
		FP fP5 = fP - fP3;
		FP fP6 = fP2 - fP4;
		FP fP7 = fP5 * fP5 + fP6 * fP6;
		FP fP8 = radius * radius;
		return fP7 < fP8;
	}
}
