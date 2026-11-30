Shader "Moba/Charater-Low Quality" {
Properties {
 _Color ("Main Color", Color) = (0.5,0.5,0.5,1)
 _MainTex ("Base (RGB)", 2D) = "white" {}
 _OutLightColor ("OutLight Color", Color) = (1,1,1,1)
 _OutLightSize ("OutLight Size", Float) = 0.1
[KeywordEnum(Off,Blue,Gold,Image,SFX)]  _Rim ("Rim Light?", Float) = 0
 _RimBlueColor ("Rim Blue Color", Color) = (0.6,0.28,1,1)
 _RimGoldColor ("Rim Gold Color", Color) = (1,1,0,1)
 _RimSFXColor ("Rim SFX Color", Color) = (1,1,1,1)
 _RimPower ("Rim Power", Range(0.1,5)) = 1
 _DstTex ("***Do not edit***", 2D) = "white" {}
 _BlendTex ("***Do not edit***", 2D) = "white" {}
 _Amount ("***Do not edit***", Range(0,1)) = 1
 _OffsetColor ("***Do not edit***", Color) = (0,0,0,1)
}
SubShader { 
 LOD 300
 Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Transparent-400" "RenderType"="Opaque" }
 Pass {
  Name "OUTLIGHT"
  Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Transparent-400" "RenderType"="Opaque" }
  ZWrite Off
  Cull Front
  Fog { Mode Off }
Program "vp" {
SubProgram "gles " {
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
uniform highp mat4 glstate_matrix_mvp;
uniform lowp float _OutLightSize;
void main ()
{
  highp vec4 tmpvar_1;
  tmpvar_1.w = _glesVertex.w;
  tmpvar_1.xyz = (_glesVertex.xyz + (normalize(_glesNormal) * _OutLightSize));
  gl_Position = (glstate_matrix_mvp * tmpvar_1);
}



#endif
#ifdef FRAGMENT

uniform lowp vec4 _OutLightColor;
void main ()
{
  gl_FragData[0] = _OutLightColor;
}



#endif"
}
SubProgram "gles3 " {
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
uniform highp mat4 glstate_matrix_mvp;
uniform lowp float _OutLightSize;
void main ()
{
  highp vec4 tmpvar_1;
  tmpvar_1.w = _glesVertex.w;
  tmpvar_1.xyz = (_glesVertex.xyz + (normalize(_glesNormal) * _OutLightSize));
  gl_Position = (glstate_matrix_mvp * tmpvar_1);
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform lowp vec4 _OutLightColor;
void main ()
{
  _glesFragData[0] = _OutLightColor;
}



#endif"
}
}
Program "fp" {
SubProgram "gles " {
"!!GLES"
}
SubProgram "gles3 " {
"!!GLES3"
}
}
 }
 Pass {
  Name "FORWARDBASE"
  Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Transparent-400" "RenderType"="Opaque" }
  Cull Off
  Fog { Mode Off }
Program "vp" {
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimBlueColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimBlueColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimGoldColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimGoldColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_2.w;
  c_1.xyz = (tmpvar_2.xyz * vec3(0.3, 0.6, 2.0));
  gl_FragData[0] = c_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_2.w;
  c_1.xyz = (tmpvar_2.xyz * vec3(0.3, 0.6, 2.0));
  _glesFragData[0] = c_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimSFXColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimSFXColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1 = tmpvar_3;
  gl_FragData[0] = tmpvar_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1 = tmpvar_3;
  _glesFragData[0] = tmpvar_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimBlueColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimBlueColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimGoldColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimGoldColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_3.w;
  c_1.xyz = (tmpvar_3.xyz * vec3(0.3, 0.6, 2.0));
  gl_FragData[0] = c_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_3.w;
  c_1.xyz = (tmpvar_3.xyz * vec3(0.3, 0.6, 2.0));
  _glesFragData[0] = c_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimSFXColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
uniform mediump vec4 _MainTex_ST;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = ((_glesMultiTexCoord0.xy * _MainTex_ST.xy) + _MainTex_ST.zw);
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimSFXColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
}
Program "fp" {
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES3"
}
}
 }
}
SubShader { 
 LOD 100
 Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Transparent-400" "RenderType"="Opaque" }
 Pass {
  Name "FORWARDBASE"
  Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Transparent-400" "RenderType"="Opaque" }
  Cull Off
  Fog { Mode Off }
Program "vp" {
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  gl_FragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
out mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 tmpvar_1;
  tmpvar_1 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  _glesFragData[0] = tmpvar_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimBlueColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimBlueColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimGoldColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimGoldColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_2.w;
  c_1.xyz = (tmpvar_2.xyz * vec3(0.3, 0.6, 2.0));
  gl_FragData[0] = c_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_2.w;
  c_1.xyz = (tmpvar_2.xyz * vec3(0.3, 0.6, 2.0));
  _glesFragData[0] = c_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture2D (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimSFXColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = ((texture (_MainTex, xlv_TEXCOORD0) * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_4.w;
  mediump vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_5;
  lowp float tmpvar_6;
  tmpvar_6 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_7;
  tmpvar_7 = pow (tmpvar_6, _RimPower);
  edge_1 = tmpvar_7;
  c_3.xyz = (tmpvar_4.xyz + (edge_1 * _RimSFXColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1 = tmpvar_3;
  gl_FragData[0] = tmpvar_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec4 _glesMultiTexCoord0;
uniform highp mat4 glstate_matrix_mvp;
out mediump vec2 xlv_TEXCOORD0;
void main ()
{
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1 = tmpvar_3;
  _glesFragData[0] = tmpvar_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimBlueColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimBlueColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimBlueColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimGoldColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimGoldColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimGoldColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
varying mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_3.w;
  c_1.xyz = (tmpvar_3.xyz * vec3(0.3, 0.6, 2.0));
  gl_FragData[0] = c_1;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
in mediump vec2 xlv_TEXCOORD0;
void main ()
{
  lowp vec4 c_1;
  lowp vec4 tmpvar_2;
  tmpvar_2 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_2.x - _Amount) >= 0.0)) {
    c_1 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_1 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_3;
  tmpvar_3 = ((c_1 * (_Color * 2.0)) + _OffsetColor);
  c_1.w = tmpvar_3.w;
  c_1.xyz = (tmpvar_3.xyz * vec3(0.3, 0.6, 2.0));
  _glesFragData[0] = c_1;
}



#endif"
}
SubProgram "gles " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT

uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture2D (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture2D (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture2D (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimSFXColor.xyz));
  gl_FragData[0] = c_3;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  mediump vec3 tmpvar_3;
  highp mat3 tmpvar_4;
  tmpvar_4[0] = _Object2World[0].xyz;
  tmpvar_4[1] = _Object2World[1].xyz;
  tmpvar_4[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_5;
  tmpvar_5 = (tmpvar_4 * (tmpvar_1 * unity_Scale.w));
  tmpvar_2 = tmpvar_5;
  highp vec3 tmpvar_6;
  tmpvar_6 = (_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz);
  tmpvar_3 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_2;
  xlv_TEXCOORD2 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform sampler2D _MainTex;
uniform lowp vec4 _Color;
uniform lowp vec4 _OffsetColor;
uniform sampler2D _DstTex;
uniform sampler2D _BlendTex;
uniform mediump float _Amount;
uniform lowp vec4 _RimSFXColor;
uniform mediump float _RimPower;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in mediump vec3 xlv_TEXCOORD2;
void main ()
{
  lowp float edge_1;
  lowp vec3 Vn_2;
  lowp vec4 c_3;
  lowp vec4 tmpvar_4;
  tmpvar_4 = texture (_BlendTex, xlv_TEXCOORD0);
  if (((tmpvar_4.x - _Amount) >= 0.0)) {
    c_3 = texture (_MainTex, xlv_TEXCOORD0);
  } else {
    c_3 = texture (_DstTex, xlv_TEXCOORD0);
  };
  lowp vec4 tmpvar_5;
  tmpvar_5 = ((c_3 * (_Color * 2.0)) + _OffsetColor);
  c_3.w = tmpvar_5.w;
  mediump vec3 tmpvar_6;
  tmpvar_6 = normalize(xlv_TEXCOORD2);
  Vn_2 = tmpvar_6;
  lowp float tmpvar_7;
  tmpvar_7 = (1.0 - dot (Vn_2, normalize(xlv_TEXCOORD1)));
  mediump float tmpvar_8;
  tmpvar_8 = pow (tmpvar_7, _RimPower);
  edge_1 = tmpvar_8;
  c_3.xyz = (tmpvar_5.xyz + (edge_1 * _RimSFXColor.xyz));
  _glesFragData[0] = c_3;
}



#endif"
}
}
Program "fp" {
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_BLUE" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_GOLD" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_IMAGE" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_TRANSFORM_OFF" "_RIM_SFX" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_OFF" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_BLUE" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_GOLD" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_IMAGE" "_TRANSFORM_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "_RIM_SFX" "_TRANSFORM_ON" }
"!!GLES3"
}
}
 }
}
}