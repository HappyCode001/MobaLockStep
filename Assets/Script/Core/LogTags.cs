// 职责：流程状态日志的彩色标记头（与服务端 Log.LogTag 同一套状态词表与色系）
// ★ [新增] 2026-12-01：两端统一「连接/握手/房间/开局/追帧/断线/配置/错误」标记，
//   标记头着色、正文保持默认色；Console 不渲染富文本时会退化成 "[连接] 正文"，仍然可读。
using UnityEngine;

/// <summary>流程状态打印：<color=#RRGGBB>[标记]</color> 正文。</summary>
public static class LogTags
{
	private const string ConnectColor = "#22D3EE";   // 青
	private const string HelloColor = "#4ADE80";     // 绿
	private const string RoomColor = "#60A5FA";      // 蓝
	private const string StartColor = "#E879F9";     // 品红
	private const string ReplayColor = "#FACC15";    // 黄
	private const string DropColor = "#FB923C";      // 橙
	private const string ConfigColor = "#94A3B8";    // 灰蓝
	private const string ErrorColor = "#F87171";     // 红

	/// <summary>[连接] 发起连接、链路建立</summary>
	public static void Connect(string message) => Debug.Log(Wrap(ConnectColor, "连接", message));

	/// <summary>[握手] Hello / 收到房间名单</summary>
	public static void Hello(string message) => Debug.Log(Wrap(HelloColor, "握手", message));

	/// <summary>[房间] 等待玩家、房间开启</summary>
	public static void Room(string message) => Debug.Log(Wrap(RoomColor, "房间", message));

	/// <summary>[开局] 创建对局、生成英雄</summary>
	public static void Start(string message) => Debug.Log(Wrap(StartColor, "开局", message));

	/// <summary>[追帧] 请求补帧、回放、关键帧覆盖</summary>
	public static void Replay(string message) => Debug.Log(Wrap(ReplayColor, "追帧", message));

	/// <summary>[追帧] 异常情况（帧不连续），保持 Warning 级别</summary>
	public static void ReplayWarn(string message) => Debug.LogWarning(Wrap(ReplayColor, "追帧", message));

	/// <summary>[断线] 超时、重连、断网模拟</summary>
	public static void Drop(string message) => Debug.LogWarning(Wrap(DropColor, "断线", message));

	/// <summary>[配置] 场景引用缺失（可降级运行）</summary>
	public static void Config(string message) => Debug.LogWarning(Wrap(ConfigColor, "配置", message));

	/// <summary>[配置] 场景引用缺失（无法运行），保持 Error 级别</summary>
	public static void ConfigError(string message) => Debug.LogError(Wrap(ConfigColor, "配置", message));

	/// <summary>[错误] 收发异常等</summary>
	public static void Error(string message) => Debug.LogError(Wrap(ErrorColor, "错误", message));

	private static string Wrap(string color, string label, string message)
		=> $"<color={color}>[{label}]</color> {message}";
}
