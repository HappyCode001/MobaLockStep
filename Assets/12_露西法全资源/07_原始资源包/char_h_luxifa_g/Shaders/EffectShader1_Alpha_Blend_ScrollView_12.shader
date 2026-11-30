Shader "Effect_Mid/Alpha Blend_ScrollView" {
Properties {
 _Color ("Main Color", Color) = (1,1,1,1)
 _Brightness ("Brightness", Float) = 1
 _MainTex ("Base (RGB)", 2D) = "white" {}
 _MaskTex ("Mask Texture (R)", 2D) = "white" {}
 _UVParam ("UV Param", Vector) = (0,0,1,1)
 _UVTile ("UV Tile", Vector) = (0,0,1,1)
 _Rotate ("UV Rotate", Range(0,360)) = 0
 _MaskUVParam ("Mask UV Param", Vector) = (0,0,1,1)
 _MaskRotate ("Mask UV Rotate", Range(0,360)) = 0
[Toggle]  _Flow ("_Flow", Float) = 0
 _FlowUVParam ("_Flow UV Param", Vector) = (0,0,0,1)
 _FlowTex ("Flow Texture (RG)", 2D) = "black" {}
 _FlowRotate ("FlowRotate", Range(0,360)) = 0
[KeywordEnum(Off,On)]  _SeparateAlpha ("_Separate Alpha(Do not edit)", Float) = 0
 _AlphaTex ("Alpha Texture(Do not edit)", 2D) = "white" {}
 _AlphaCtrl ("Alpha control ***Do not edit***", Float) = 1
 _MinX ("Min X", Float) = -1000
 _MaxX ("Max X", Float) = 1000
 _MinY ("Min Y", Float) = -1000
 _MaxY ("Max Y", Float) = 1000
}
SubShader { 
 Tags { "QUEUE"="Transparent" "IGNOREPROJECTOR"="true" "RenderType"="MobaAlphaBlend" }
 Pass {
  Name "EFFECT"
  Tags { "QUEUE"="Transparent" "IGNOREPROJECTOR"="true" "RenderType"="MobaAlphaBlend" }
  ZWrite Off
  Cull Off
  Fog { Mode Off }
  Blend SrcAlpha OneMinusSrcAlpha
Program "vp" {
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_11;
  cse_11 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_11;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_11.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2 = ((texture2D (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_11;
  cse_11 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_11;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_11.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2 = ((texture (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_10;
  uvRotate_10 = (_FlowRotate / 57.2958);
  highp float tmpvar_11;
  tmpvar_11 = sin(uvRotate_10);
  highp float tmpvar_12;
  tmpvar_12 = cos(uvRotate_10);
  highp vec2 tmpvar_13;
  tmpvar_13 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_14;
  tmpvar_14.x = ((tmpvar_13.x * tmpvar_12) - (tmpvar_13.y * tmpvar_11));
  tmpvar_14.y = ((tmpvar_13.x * tmpvar_11) + (tmpvar_13.y * tmpvar_12));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_15;
  cse_15 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_15;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_14 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_15.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2 = ((texture2D (_MainTex, P_6) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_7;
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_10;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_10;
  uvRotate_10 = (_FlowRotate / 57.2958);
  highp float tmpvar_11;
  tmpvar_11 = sin(uvRotate_10);
  highp float tmpvar_12;
  tmpvar_12 = cos(uvRotate_10);
  highp vec2 tmpvar_13;
  tmpvar_13 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_14;
  tmpvar_14.x = ((tmpvar_13.x * tmpvar_12) - (tmpvar_13.y * tmpvar_11));
  tmpvar_14.y = ((tmpvar_13.x * tmpvar_11) + (tmpvar_13.y * tmpvar_12));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_15;
  cse_15 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_15;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_14 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_15.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2 = ((texture (_MainTex, P_6) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_7;
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_10;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2 = ((texture2D (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2 = ((texture (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_12;
  uvRotate_12 = (_FlowRotate / 57.2958);
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_12);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_12);
  highp vec2 tmpvar_15;
  tmpvar_15 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_16 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2 = ((texture2D (_MainTex, P_6) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_7;
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_10;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_12;
  uvRotate_12 = (_FlowRotate / 57.2958);
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_12);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_12);
  highp vec2 tmpvar_15;
  tmpvar_15 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_16 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2 = ((texture (_MainTex, P_6) * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_7;
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_10;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_11;
  cse_11 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_11;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_11.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture2D (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture2D (_AlphaTex, xlv_TEXCOORD0.xy).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_11;
  cse_11 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_11;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_11.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture (_AlphaTex, xlv_TEXCOORD0.xy).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_10;
  uvRotate_10 = (_FlowRotate / 57.2958);
  highp float tmpvar_11;
  tmpvar_11 = sin(uvRotate_10);
  highp float tmpvar_12;
  tmpvar_12 = cos(uvRotate_10);
  highp vec2 tmpvar_13;
  tmpvar_13 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_14;
  tmpvar_14.x = ((tmpvar_13.x * tmpvar_12) - (tmpvar_13.y * tmpvar_11));
  tmpvar_14.y = ((tmpvar_13.x * tmpvar_11) + (tmpvar_13.y * tmpvar_12));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_15;
  cse_15 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_15;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_14 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_15.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture2D (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture2D (_AlphaTex, P_7).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  tmpvar_2.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_10;
  uvRotate_10 = (_FlowRotate / 57.2958);
  highp float tmpvar_11;
  tmpvar_11 = sin(uvRotate_10);
  highp float tmpvar_12;
  tmpvar_12 = cos(uvRotate_10);
  highp vec2 tmpvar_13;
  tmpvar_13 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_14;
  tmpvar_14.x = ((tmpvar_13.x * tmpvar_12) - (tmpvar_13.y * tmpvar_11));
  tmpvar_14.y = ((tmpvar_13.x * tmpvar_11) + (tmpvar_13.y * tmpvar_12));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_15;
  cse_15 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_15;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_14 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_15.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture (_AlphaTex, P_7).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture2D (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture2D (_AlphaTex, xlv_TEXCOORD0.xy).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture (_AlphaTex, xlv_TEXCOORD0.xy).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_3;
  tmpvar_3 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_3;
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_6;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_12;
  uvRotate_12 = (_FlowRotate / 57.2958);
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_12);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_12);
  highp vec2 tmpvar_15;
  tmpvar_15 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_16 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture2D (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture2D (_AlphaTex, P_7).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  tmpvar_3.zw = _glesMultiTexCoord0.xy;
  highp float uvRotate_12;
  uvRotate_12 = (_FlowRotate / 57.2958);
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_12);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_12);
  highp vec2 tmpvar_15;
  tmpvar_15 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_16 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture (_AlphaTex, P_7).x;
  color_2 = ((color_2 * xlv_COLOR) * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  highp float uvRotate_11;
  uvRotate_11 = (_MaskRotate / 57.2958);
  highp vec2 outUV_12;
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_11);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_11);
  highp vec2 tmpvar_15;
  tmpvar_15 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  outUV_12.x = (tmpvar_16.x * _MaskUVParam.z);
  outUV_12.y = (tmpvar_16.y * _MaskUVParam.w);
  outUV_12 = ((outUV_12 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_12;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_17;
  cse_17 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_17;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_17.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (texture2D (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  highp float uvRotate_11;
  uvRotate_11 = (_MaskRotate / 57.2958);
  highp vec2 outUV_12;
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_11);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_11);
  highp vec2 tmpvar_15;
  tmpvar_15 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  outUV_12.x = (tmpvar_16.x * _MaskUVParam.z);
  outUV_12.y = (tmpvar_16.y * _MaskUVParam.w);
  outUV_12 = ((outUV_12 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_12;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_17;
  cse_17 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_17;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_17.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (texture (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  highp float uvRotate_10;
  uvRotate_10 = (_MaskRotate / 57.2958);
  highp vec2 outUV_11;
  highp float tmpvar_12;
  tmpvar_12 = sin(uvRotate_10);
  highp float tmpvar_13;
  tmpvar_13 = cos(uvRotate_10);
  highp vec2 tmpvar_14;
  tmpvar_14 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_15;
  tmpvar_15.x = ((tmpvar_14.x * tmpvar_13) - (tmpvar_14.y * tmpvar_12));
  tmpvar_15.y = ((tmpvar_14.x * tmpvar_12) + (tmpvar_14.y * tmpvar_13));
  outUV_11.x = (tmpvar_15.x * _MaskUVParam.z);
  outUV_11.y = (tmpvar_15.y * _MaskUVParam.w);
  outUV_11 = ((outUV_11 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_11;
  highp float uvRotate_16;
  uvRotate_16 = (_FlowRotate / 57.2958);
  highp float tmpvar_17;
  tmpvar_17 = sin(uvRotate_16);
  highp float tmpvar_18;
  tmpvar_18 = cos(uvRotate_16);
  highp vec2 tmpvar_19;
  tmpvar_19 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_20;
  tmpvar_20.x = ((tmpvar_19.x * tmpvar_18) - (tmpvar_19.y * tmpvar_17));
  tmpvar_20.y = ((tmpvar_19.x * tmpvar_17) + (tmpvar_19.y * tmpvar_18));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_21;
  cse_21 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_21;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_20 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_21.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  lowp vec4 tmpvar_7;
  tmpvar_7 = (texture2D (_MainTex, P_6) * xlv_COLOR);
  color_2.xyz = tmpvar_7.xyz;
  color_2.w = (tmpvar_7.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  highp float uvRotate_10;
  uvRotate_10 = (_MaskRotate / 57.2958);
  highp vec2 outUV_11;
  highp float tmpvar_12;
  tmpvar_12 = sin(uvRotate_10);
  highp float tmpvar_13;
  tmpvar_13 = cos(uvRotate_10);
  highp vec2 tmpvar_14;
  tmpvar_14 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_15;
  tmpvar_15.x = ((tmpvar_14.x * tmpvar_13) - (tmpvar_14.y * tmpvar_12));
  tmpvar_15.y = ((tmpvar_14.x * tmpvar_12) + (tmpvar_14.y * tmpvar_13));
  outUV_11.x = (tmpvar_15.x * _MaskUVParam.z);
  outUV_11.y = (tmpvar_15.y * _MaskUVParam.w);
  outUV_11 = ((outUV_11 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_11;
  highp float uvRotate_16;
  uvRotate_16 = (_FlowRotate / 57.2958);
  highp float tmpvar_17;
  tmpvar_17 = sin(uvRotate_16);
  highp float tmpvar_18;
  tmpvar_18 = cos(uvRotate_16);
  highp vec2 tmpvar_19;
  tmpvar_19 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_20;
  tmpvar_20.x = ((tmpvar_19.x * tmpvar_18) - (tmpvar_19.y * tmpvar_17));
  tmpvar_20.y = ((tmpvar_19.x * tmpvar_17) + (tmpvar_19.y * tmpvar_18));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_21;
  cse_21 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_21;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_20 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_21.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  lowp vec4 tmpvar_7;
  tmpvar_7 = (texture (_MainTex, P_6) * xlv_COLOR);
  color_2.xyz = tmpvar_7.xyz;
  color_2.w = (tmpvar_7.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  highp float uvRotate_13;
  uvRotate_13 = (_MaskRotate / 57.2958);
  highp vec2 outUV_14;
  highp float tmpvar_15;
  tmpvar_15 = sin(uvRotate_13);
  highp float tmpvar_16;
  tmpvar_16 = cos(uvRotate_13);
  highp vec2 tmpvar_17;
  tmpvar_17 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_18;
  tmpvar_18.x = ((tmpvar_17.x * tmpvar_16) - (tmpvar_17.y * tmpvar_15));
  tmpvar_18.y = ((tmpvar_17.x * tmpvar_15) + (tmpvar_17.y * tmpvar_16));
  outUV_14.x = (tmpvar_18.x * _MaskUVParam.z);
  outUV_14.y = (tmpvar_18.y * _MaskUVParam.w);
  outUV_14 = ((outUV_14 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_14;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (texture2D (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  highp float uvRotate_13;
  uvRotate_13 = (_MaskRotate / 57.2958);
  highp vec2 outUV_14;
  highp float tmpvar_15;
  tmpvar_15 = sin(uvRotate_13);
  highp float tmpvar_16;
  tmpvar_16 = cos(uvRotate_13);
  highp vec2 tmpvar_17;
  tmpvar_17 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_18;
  tmpvar_18.x = ((tmpvar_17.x * tmpvar_16) - (tmpvar_17.y * tmpvar_15));
  tmpvar_18.y = ((tmpvar_17.x * tmpvar_15) + (tmpvar_17.y * tmpvar_16));
  outUV_14.x = (tmpvar_18.x * _MaskUVParam.z);
  outUV_14.y = (tmpvar_18.y * _MaskUVParam.w);
  outUV_14 = ((outUV_14 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_14;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (texture (_MainTex, xlv_TEXCOORD0.xy) * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  highp float uvRotate_12;
  uvRotate_12 = (_MaskRotate / 57.2958);
  highp vec2 outUV_13;
  highp float tmpvar_14;
  tmpvar_14 = sin(uvRotate_12);
  highp float tmpvar_15;
  tmpvar_15 = cos(uvRotate_12);
  highp vec2 tmpvar_16;
  tmpvar_16 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_17;
  tmpvar_17.x = ((tmpvar_16.x * tmpvar_15) - (tmpvar_16.y * tmpvar_14));
  tmpvar_17.y = ((tmpvar_16.x * tmpvar_14) + (tmpvar_16.y * tmpvar_15));
  outUV_13.x = (tmpvar_17.x * _MaskUVParam.z);
  outUV_13.y = (tmpvar_17.y * _MaskUVParam.w);
  outUV_13 = ((outUV_13 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_13;
  highp float uvRotate_18;
  uvRotate_18 = (_FlowRotate / 57.2958);
  highp float tmpvar_19;
  tmpvar_19 = sin(uvRotate_18);
  highp float tmpvar_20;
  tmpvar_20 = cos(uvRotate_18);
  highp vec2 tmpvar_21;
  tmpvar_21 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_22;
  tmpvar_22.x = ((tmpvar_21.x * tmpvar_20) - (tmpvar_21.y * tmpvar_19));
  tmpvar_22.y = ((tmpvar_21.x * tmpvar_19) + (tmpvar_21.y * tmpvar_20));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_22 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  lowp vec4 tmpvar_7;
  tmpvar_7 = (texture2D (_MainTex, P_6) * xlv_COLOR);
  color_2.xyz = tmpvar_7.xyz;
  color_2.w = (tmpvar_7.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  highp float uvRotate_12;
  uvRotate_12 = (_MaskRotate / 57.2958);
  highp vec2 outUV_13;
  highp float tmpvar_14;
  tmpvar_14 = sin(uvRotate_12);
  highp float tmpvar_15;
  tmpvar_15 = cos(uvRotate_12);
  highp vec2 tmpvar_16;
  tmpvar_16 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_17;
  tmpvar_17.x = ((tmpvar_16.x * tmpvar_15) - (tmpvar_16.y * tmpvar_14));
  tmpvar_17.y = ((tmpvar_16.x * tmpvar_14) + (tmpvar_16.y * tmpvar_15));
  outUV_13.x = (tmpvar_17.x * _MaskUVParam.z);
  outUV_13.y = (tmpvar_17.y * _MaskUVParam.w);
  outUV_13 = ((outUV_13 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_13;
  highp float uvRotate_18;
  uvRotate_18 = (_FlowRotate / 57.2958);
  highp float tmpvar_19;
  tmpvar_19 = sin(uvRotate_18);
  highp float tmpvar_20;
  tmpvar_20 = cos(uvRotate_18);
  highp vec2 tmpvar_21;
  tmpvar_21 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_22;
  tmpvar_22.x = ((tmpvar_21.x * tmpvar_20) - (tmpvar_21.y * tmpvar_19));
  tmpvar_22.y = ((tmpvar_21.x * tmpvar_19) + (tmpvar_21.y * tmpvar_20));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_22 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  lowp vec4 tmpvar_7;
  tmpvar_7 = (texture (_MainTex, P_6) * xlv_COLOR);
  color_2.xyz = tmpvar_7.xyz;
  color_2.w = (tmpvar_7.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_8;
  tmpvar_8 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_8;
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_11;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  highp float uvRotate_11;
  uvRotate_11 = (_MaskRotate / 57.2958);
  highp vec2 outUV_12;
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_11);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_11);
  highp vec2 tmpvar_15;
  tmpvar_15 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  outUV_12.x = (tmpvar_16.x * _MaskUVParam.z);
  outUV_12.y = (tmpvar_16.y * _MaskUVParam.w);
  outUV_12 = ((outUV_12 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_12;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_17;
  cse_17 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_17;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_17.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture2D (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture2D (_AlphaTex, xlv_TEXCOORD0.xy).x;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp vec2 tmpvar_3;
  highp float uvRotate_4;
  uvRotate_4 = (_Rotate / 57.2958);
  highp vec2 outUV_5;
  highp float tmpvar_6;
  tmpvar_6 = sin(uvRotate_4);
  highp float tmpvar_7;
  tmpvar_7 = cos(uvRotate_4);
  highp vec2 tmpvar_8;
  tmpvar_8 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_9;
  tmpvar_9.x = ((tmpvar_8.x * tmpvar_7) - (tmpvar_8.y * tmpvar_6));
  tmpvar_9.y = ((tmpvar_8.x * tmpvar_6) + (tmpvar_8.y * tmpvar_7));
  outUV_5.x = (tmpvar_9.x * _UVParam.z);
  outUV_5.y = (tmpvar_9.y * _UVParam.w);
  highp vec2 tmpvar_10;
  tmpvar_10 = ((outUV_5 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_5.x = ((tmpvar_10.x * _UVTile.z) + _UVTile.x);
  outUV_5.y = ((tmpvar_10.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_5;
  highp float uvRotate_11;
  uvRotate_11 = (_MaskRotate / 57.2958);
  highp vec2 outUV_12;
  highp float tmpvar_13;
  tmpvar_13 = sin(uvRotate_11);
  highp float tmpvar_14;
  tmpvar_14 = cos(uvRotate_11);
  highp vec2 tmpvar_15;
  tmpvar_15 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_16;
  tmpvar_16.x = ((tmpvar_15.x * tmpvar_14) - (tmpvar_15.y * tmpvar_13));
  tmpvar_16.y = ((tmpvar_15.x * tmpvar_13) + (tmpvar_15.y * tmpvar_14));
  outUV_12.x = (tmpvar_16.x * _MaskUVParam.z);
  outUV_12.y = (tmpvar_16.y * _MaskUVParam.w);
  outUV_12 = ((outUV_12 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_12;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_17;
  cse_17 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_17;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = tmpvar_3;
  xlv_TEXCOORD2 = cse_17.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture (_AlphaTex, xlv_TEXCOORD0.xy).x;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  highp float uvRotate_10;
  uvRotate_10 = (_MaskRotate / 57.2958);
  highp vec2 outUV_11;
  highp float tmpvar_12;
  tmpvar_12 = sin(uvRotate_10);
  highp float tmpvar_13;
  tmpvar_13 = cos(uvRotate_10);
  highp vec2 tmpvar_14;
  tmpvar_14 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_15;
  tmpvar_15.x = ((tmpvar_14.x * tmpvar_13) - (tmpvar_14.y * tmpvar_12));
  tmpvar_15.y = ((tmpvar_14.x * tmpvar_12) + (tmpvar_14.y * tmpvar_13));
  outUV_11.x = (tmpvar_15.x * _MaskUVParam.z);
  outUV_11.y = (tmpvar_15.y * _MaskUVParam.w);
  outUV_11 = ((outUV_11 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_11;
  highp float uvRotate_16;
  uvRotate_16 = (_FlowRotate / 57.2958);
  highp float tmpvar_17;
  tmpvar_17 = sin(uvRotate_16);
  highp float tmpvar_18;
  tmpvar_18 = cos(uvRotate_16);
  highp vec2 tmpvar_19;
  tmpvar_19 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_20;
  tmpvar_20.x = ((tmpvar_19.x * tmpvar_18) - (tmpvar_19.y * tmpvar_17));
  tmpvar_20.y = ((tmpvar_19.x * tmpvar_17) + (tmpvar_19.y * tmpvar_18));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_21;
  cse_21 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_21;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_20 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_21.xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture2D (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture2D (_AlphaTex, P_7).x;
  lowp vec4 tmpvar_8;
  tmpvar_8 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_8.xyz;
  color_2.w = (tmpvar_8.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_11;
  highp float tmpvar_12;
  tmpvar_12 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_12;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 tmpvar_2;
  highp float uvRotate_3;
  uvRotate_3 = (_Rotate / 57.2958);
  highp vec2 outUV_4;
  highp float tmpvar_5;
  tmpvar_5 = sin(uvRotate_3);
  highp float tmpvar_6;
  tmpvar_6 = cos(uvRotate_3);
  highp vec2 tmpvar_7;
  tmpvar_7 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_8;
  tmpvar_8.x = ((tmpvar_7.x * tmpvar_6) - (tmpvar_7.y * tmpvar_5));
  tmpvar_8.y = ((tmpvar_7.x * tmpvar_5) + (tmpvar_7.y * tmpvar_6));
  outUV_4.x = (tmpvar_8.x * _UVParam.z);
  outUV_4.y = (tmpvar_8.y * _UVParam.w);
  highp vec2 tmpvar_9;
  tmpvar_9 = ((outUV_4 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_4.x = ((tmpvar_9.x * _UVTile.z) + _UVTile.x);
  outUV_4.y = ((tmpvar_9.y * _UVTile.w) + _UVTile.y);
  tmpvar_2.xy = outUV_4;
  highp float uvRotate_10;
  uvRotate_10 = (_MaskRotate / 57.2958);
  highp vec2 outUV_11;
  highp float tmpvar_12;
  tmpvar_12 = sin(uvRotate_10);
  highp float tmpvar_13;
  tmpvar_13 = cos(uvRotate_10);
  highp vec2 tmpvar_14;
  tmpvar_14 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_15;
  tmpvar_15.x = ((tmpvar_14.x * tmpvar_13) - (tmpvar_14.y * tmpvar_12));
  tmpvar_15.y = ((tmpvar_14.x * tmpvar_12) + (tmpvar_14.y * tmpvar_13));
  outUV_11.x = (tmpvar_15.x * _MaskUVParam.z);
  outUV_11.y = (tmpvar_15.y * _MaskUVParam.w);
  outUV_11 = ((outUV_11 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_2.zw = outUV_11;
  highp float uvRotate_16;
  uvRotate_16 = (_FlowRotate / 57.2958);
  highp float tmpvar_17;
  tmpvar_17 = sin(uvRotate_16);
  highp float tmpvar_18;
  tmpvar_18 = cos(uvRotate_16);
  highp vec2 tmpvar_19;
  tmpvar_19 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_20;
  tmpvar_20.x = ((tmpvar_19.x * tmpvar_18) - (tmpvar_19.y * tmpvar_17));
  tmpvar_20.y = ((tmpvar_19.x * tmpvar_17) + (tmpvar_19.y * tmpvar_18));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  highp vec4 cse_21;
  cse_21 = (glstate_matrix_mvp * _glesVertex);
  gl_Position = cse_21;
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_2;
  xlv_TEXCOORD1 = ((tmpvar_20 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = cse_21.xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture (_AlphaTex, P_7).x;
  lowp vec4 tmpvar_8;
  tmpvar_8 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_8.xyz;
  color_2.w = (tmpvar_8.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_11;
  highp float tmpvar_12;
  tmpvar_12 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_12;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  highp float uvRotate_13;
  uvRotate_13 = (_MaskRotate / 57.2958);
  highp vec2 outUV_14;
  highp float tmpvar_15;
  tmpvar_15 = sin(uvRotate_13);
  highp float tmpvar_16;
  tmpvar_16 = cos(uvRotate_13);
  highp vec2 tmpvar_17;
  tmpvar_17 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_18;
  tmpvar_18.x = ((tmpvar_17.x * tmpvar_16) - (tmpvar_17.y * tmpvar_15));
  tmpvar_18.y = ((tmpvar_17.x * tmpvar_15) + (tmpvar_17.y * tmpvar_16));
  outUV_14.x = (tmpvar_18.x * _MaskUVParam.z);
  outUV_14.y = (tmpvar_18.y * _MaskUVParam.w);
  outUV_14 = ((outUV_14 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_14;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture2D (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture2D (_AlphaTex, xlv_TEXCOORD0.xy).x;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec2 tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_5.w;
  pos_2.xyz = (tmpvar_5.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_6;
  uvRotate_6 = (_Rotate / 57.2958);
  highp vec2 outUV_7;
  highp float tmpvar_8;
  tmpvar_8 = sin(uvRotate_6);
  highp float tmpvar_9;
  tmpvar_9 = cos(uvRotate_6);
  highp vec2 tmpvar_10;
  tmpvar_10 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_11;
  tmpvar_11.x = ((tmpvar_10.x * tmpvar_9) - (tmpvar_10.y * tmpvar_8));
  tmpvar_11.y = ((tmpvar_10.x * tmpvar_8) + (tmpvar_10.y * tmpvar_9));
  outUV_7.x = (tmpvar_11.x * _UVParam.z);
  outUV_7.y = (tmpvar_11.y * _UVParam.w);
  highp vec2 tmpvar_12;
  tmpvar_12 = ((outUV_7 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_7.x = ((tmpvar_12.x * _UVTile.z) + _UVTile.x);
  outUV_7.y = ((tmpvar_12.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_7;
  highp float uvRotate_13;
  uvRotate_13 = (_MaskRotate / 57.2958);
  highp vec2 outUV_14;
  highp float tmpvar_15;
  tmpvar_15 = sin(uvRotate_13);
  highp float tmpvar_16;
  tmpvar_16 = cos(uvRotate_13);
  highp vec2 tmpvar_17;
  tmpvar_17 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_18;
  tmpvar_18.x = ((tmpvar_17.x * tmpvar_16) - (tmpvar_17.y * tmpvar_15));
  tmpvar_18.y = ((tmpvar_17.x * tmpvar_15) + (tmpvar_17.y * tmpvar_16));
  outUV_14.x = (tmpvar_18.x * _MaskUVParam.z);
  outUV_14.y = (tmpvar_18.y * _MaskUVParam.w);
  outUV_14 = ((outUV_14 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_14;
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  color_2.xyz = texture (_MainTex, xlv_TEXCOORD0.xy).xyz;
  color_2.w = texture (_AlphaTex, xlv_TEXCOORD0.xy).x;
  lowp vec4 tmpvar_3;
  tmpvar_3 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_3.xyz;
  color_2.w = (tmpvar_3.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_4;
  tmpvar_4 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_4;
  highp float tmpvar_5;
  tmpvar_5 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_5;
  highp float tmpvar_6;
  tmpvar_6 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_6;
  highp float tmpvar_7;
  tmpvar_7 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_7;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesColor;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  highp float uvRotate_12;
  uvRotate_12 = (_MaskRotate / 57.2958);
  highp vec2 outUV_13;
  highp float tmpvar_14;
  tmpvar_14 = sin(uvRotate_12);
  highp float tmpvar_15;
  tmpvar_15 = cos(uvRotate_12);
  highp vec2 tmpvar_16;
  tmpvar_16 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_17;
  tmpvar_17.x = ((tmpvar_16.x * tmpvar_15) - (tmpvar_16.y * tmpvar_14));
  tmpvar_17.y = ((tmpvar_16.x * tmpvar_14) + (tmpvar_16.y * tmpvar_15));
  outUV_13.x = (tmpvar_17.x * _MaskUVParam.z);
  outUV_13.y = (tmpvar_17.y * _MaskUVParam.w);
  outUV_13 = ((outUV_13 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_13;
  highp float uvRotate_18;
  uvRotate_18 = (_FlowRotate / 57.2958);
  highp float tmpvar_19;
  tmpvar_19 = sin(uvRotate_18);
  highp float tmpvar_20;
  tmpvar_20 = cos(uvRotate_18);
  highp vec2 tmpvar_21;
  tmpvar_21 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_22;
  tmpvar_22.x = ((tmpvar_21.x * tmpvar_20) - (tmpvar_21.y * tmpvar_19));
  tmpvar_22.y = ((tmpvar_21.x * tmpvar_19) + (tmpvar_21.y * tmpvar_20));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_22 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
varying lowp vec4 xlv_COLOR;
varying highp vec4 xlv_TEXCOORD0;
varying highp vec2 xlv_TEXCOORD1;
varying highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture2D (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture2D (_AlphaTex, P_7).x;
  lowp vec4 tmpvar_8;
  tmpvar_8 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_8.xyz;
  color_2.w = (tmpvar_8.w * texture2D (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_11;
  highp float tmpvar_12;
  tmpvar_12 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_12;
  tmpvar_1 = color_2;
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesColor;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 glstate_matrix_modelview0;
uniform highp mat4 unity_MatrixVP;
uniform highp vec4 _UVParam;
uniform highp vec4 _UVTile;
uniform highp float _Rotate;
uniform highp vec4 _MaskUVParam;
uniform highp float _MaskRotate;
uniform highp vec4 _FlowUVParam;
uniform highp float _FlowRotate;
uniform lowp float _AlphaCtrl;
uniform highp vec4 _MainTex_ST;
uniform highp vec4 _MaskTex_ST;
uniform highp mat4 _Camera2World;
uniform highp vec4 _ScalePosInWorld;
uniform mediump float _ScaleSize;
out lowp vec4 xlv_COLOR;
out highp vec4 xlv_TEXCOORD0;
out highp vec2 xlv_TEXCOORD1;
out highp vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1.xyz = _glesColor.xyz;
  highp vec4 pos_2;
  highp vec4 tmpvar_3;
  highp vec4 tmpvar_4;
  tmpvar_4 = (_Camera2World * (glstate_matrix_modelview0 * _glesVertex));
  pos_2.w = tmpvar_4.w;
  pos_2.xyz = (tmpvar_4.xyz - _ScalePosInWorld.xyz);
  pos_2.xyz = (pos_2.xyz * _ScaleSize);
  pos_2.xyz = (pos_2.xyz + _ScalePosInWorld.xyz);
  highp float uvRotate_5;
  uvRotate_5 = (_Rotate / 57.2958);
  highp vec2 outUV_6;
  highp float tmpvar_7;
  tmpvar_7 = sin(uvRotate_5);
  highp float tmpvar_8;
  tmpvar_8 = cos(uvRotate_5);
  highp vec2 tmpvar_9;
  tmpvar_9 = (((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_10;
  tmpvar_10.x = ((tmpvar_9.x * tmpvar_8) - (tmpvar_9.y * tmpvar_7));
  tmpvar_10.y = ((tmpvar_9.x * tmpvar_7) + (tmpvar_9.y * tmpvar_8));
  outUV_6.x = (tmpvar_10.x * _UVParam.z);
  outUV_6.y = (tmpvar_10.y * _UVParam.w);
  highp vec2 tmpvar_11;
  tmpvar_11 = ((outUV_6 + _UVParam.xy) + vec2(0.5, 0.5));
  outUV_6.x = ((tmpvar_11.x * _UVTile.z) + _UVTile.x);
  outUV_6.y = ((tmpvar_11.y * _UVTile.w) + _UVTile.y);
  tmpvar_3.xy = outUV_6;
  highp float uvRotate_12;
  uvRotate_12 = (_MaskRotate / 57.2958);
  highp vec2 outUV_13;
  highp float tmpvar_14;
  tmpvar_14 = sin(uvRotate_12);
  highp float tmpvar_15;
  tmpvar_15 = cos(uvRotate_12);
  highp vec2 tmpvar_16;
  tmpvar_16 = (((_glesMultiTexCoord0.xy * _MaskTex_ST.xy) + _MaskTex_ST.zw) - vec2(0.5, 0.5));
  highp vec2 tmpvar_17;
  tmpvar_17.x = ((tmpvar_16.x * tmpvar_15) - (tmpvar_16.y * tmpvar_14));
  tmpvar_17.y = ((tmpvar_16.x * tmpvar_14) + (tmpvar_16.y * tmpvar_15));
  outUV_13.x = (tmpvar_17.x * _MaskUVParam.z);
  outUV_13.y = (tmpvar_17.y * _MaskUVParam.w);
  outUV_13 = ((outUV_13 + _MaskUVParam.xy) + vec2(0.5, 0.5));
  tmpvar_3.zw = outUV_13;
  highp float uvRotate_18;
  uvRotate_18 = (_FlowRotate / 57.2958);
  highp float tmpvar_19;
  tmpvar_19 = sin(uvRotate_18);
  highp float tmpvar_20;
  tmpvar_20 = cos(uvRotate_18);
  highp vec2 tmpvar_21;
  tmpvar_21 = (_glesMultiTexCoord0.xy - vec2(0.5, 0.5));
  highp vec2 tmpvar_22;
  tmpvar_22.x = ((tmpvar_21.x * tmpvar_20) - (tmpvar_21.y * tmpvar_19));
  tmpvar_22.y = ((tmpvar_21.x * tmpvar_19) + (tmpvar_21.y * tmpvar_20));
  tmpvar_1.w = (_glesColor.w * _AlphaCtrl);
  gl_Position = (unity_MatrixVP * pos_2);
  xlv_COLOR = tmpvar_1;
  xlv_TEXCOORD0 = tmpvar_3;
  xlv_TEXCOORD1 = ((tmpvar_22 + vec2(0.5, 0.5)) + _FlowUVParam.xy);
  xlv_TEXCOORD2 = (glstate_matrix_mvp * _glesVertex).xyz;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp float _Brightness;
uniform sampler2D _MaskTex;
uniform highp vec4 _FlowUVParam;
uniform sampler2D _FlowTex;
uniform sampler2D _AlphaTex;
uniform highp float _MinX;
uniform highp float _MaxX;
uniform highp float _MinY;
uniform highp float _MaxY;
in lowp vec4 xlv_COLOR;
in highp vec4 xlv_TEXCOORD0;
in highp vec2 xlv_TEXCOORD1;
in highp vec3 xlv_TEXCOORD2;
void main ()
{
  mediump vec4 tmpvar_1;
  lowp vec4 color_2;
  mediump vec4 flow_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_FlowTex, xlv_TEXCOORD1);
  flow_3 = tmpvar_4;
  highp vec4 tmpvar_5;
  tmpvar_5 = (flow_3 + _FlowUVParam.w);
  flow_3 = tmpvar_5;
  highp vec2 P_6;
  P_6 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.xyz = texture (_MainTex, P_6).xyz;
  highp vec2 P_7;
  P_7 = (xlv_TEXCOORD0.xy + (flow_3.xy * _FlowUVParam.z));
  color_2.w = texture (_AlphaTex, P_7).x;
  lowp vec4 tmpvar_8;
  tmpvar_8 = (color_2 * xlv_COLOR);
  color_2.xyz = tmpvar_8.xyz;
  color_2.w = (tmpvar_8.w * texture (_MaskTex, xlv_TEXCOORD0.zw).x);
  color_2 = (color_2 * _Color);
  color_2.xyz = (color_2.xyz * _Brightness);
  highp float tmpvar_9;
  tmpvar_9 = (color_2.w * float((xlv_TEXCOORD2.x >= _MinX)));
  color_2.w = tmpvar_9;
  highp float tmpvar_10;
  tmpvar_10 = (color_2.w * float((xlv_TEXCOORD2.x <= _MaxX)));
  color_2.w = tmpvar_10;
  highp float tmpvar_11;
  tmpvar_11 = (color_2.w * float((xlv_TEXCOORD2.y >= _MinY)));
  color_2.w = tmpvar_11;
  highp float tmpvar_12;
  tmpvar_12 = (color_2.w * float((xlv_TEXCOORD2.y <= _MaxY)));
  color_2.w = tmpvar_12;
  tmpvar_1 = color_2;
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
}
Program "fp" {
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "MASK_OFF" "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "MASK_OFF" "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_OFF" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_SCALE_OFF" "_FLOW_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_OFF" "_SCALE_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SEPARATEALPHA_OFF" "_FLOW_ON" "_SCALE_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SCALE_OFF" "_FLOW_OFF" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_SCALE_OFF" "_FLOW_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_FLOW_OFF" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_FLOW_ON" "_SCALE_ON" "_SEPARATEALPHA_ON" "MASK_ON" }
"!!GLES3"
}
}
 }
}
Fallback Off
}