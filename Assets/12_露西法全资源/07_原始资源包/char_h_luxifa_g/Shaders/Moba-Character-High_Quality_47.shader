Shader "Moba/Charater-High Quality" {
Properties {
 _MainTex ("Base (RGB)", 2D) = "white" {}
 _NormMap ("Normalmap", 2D) = "bump" {}
 _FresnelWarpTex ("FresnelWarp (RGB)", 2D) = "white" {}
 _DiffuseWarpTex ("DiffuseWarp (RGB)", 2D) = "white" {}
 fSpecularColor ("Specular Color", Color) = (1,1,1,1)
 fSpecularScale ("Specular Scale", Float) = 1
 _SpecTex ("Specular Texture (RGB)", 2D) = "white" {}
 fSpecularExponent ("Specular Exponent", Range(0.1,100)) = 16
 fRimLightColor ("Rim Light Color", Color) = (1,1,1,1)
 fRimLightScale ("Rim Light Scale", Float) = 1
 _RimTex ("Rim Texture (RGB)", 2D) = "white" {}
 _SelfIlluTex ("Self Illumination Map", 2D) = "black" {}
}
SubShader { 
 LOD 300
 Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Geometry+490" "RenderType"="Opaque" }
 Pass {
  Name "FORWARDBASE"
  Tags { "LIGHTMODE"="ForwardBase" "SHADOWSUPPORT"="true" "QUEUE"="Geometry+490" "RenderType"="Opaque" }
  Cull Off
  Fog { Mode Off }
Program "vp" {
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
}



#endif
#ifdef FRAGMENT

uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  gl_FragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  _glesFragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
}



#endif
#ifdef FRAGMENT

uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  gl_FragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  _glesFragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
}



#endif
#ifdef FRAGMENT

uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  gl_FragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  _glesFragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

uniform highp vec4 _LightShadowData;
uniform sampler2D _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float tmpvar_19;
  mediump float lightShadowDataX_20;
  highp float dist_21;
  lowp float tmpvar_22;
  tmpvar_22 = texture2DProj (_ShadowMapTexture, xlv_TEXCOORD4).x;
  dist_21 = tmpvar_22;
  highp float tmpvar_23;
  tmpvar_23 = _LightShadowData.x;
  lightShadowDataX_20 = tmpvar_23;
  highp float tmpvar_24;
  tmpvar_24 = max (float((dist_21 > 
    (xlv_TEXCOORD4.z / xlv_TEXCOORD4.w)
  )), lightShadowDataX_20);
  tmpvar_19 = tmpvar_24;
  lowp vec3 tmpvar_25;
  tmpvar_25 = (((final_2 + tmpvar_18) * tmpvar_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_25;
  lowp vec4 tmpvar_26;
  tmpvar_26.w = 1.0;
  tmpvar_26.xyz = tmpvar_25;
  gl_FragData[0] = tmpvar_26;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

uniform highp vec4 _LightShadowData;
uniform sampler2D _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float tmpvar_19;
  mediump float lightShadowDataX_20;
  highp float dist_21;
  lowp float tmpvar_22;
  tmpvar_22 = texture2DProj (_ShadowMapTexture, xlv_TEXCOORD4).x;
  dist_21 = tmpvar_22;
  highp float tmpvar_23;
  tmpvar_23 = _LightShadowData.x;
  lightShadowDataX_20 = tmpvar_23;
  highp float tmpvar_24;
  tmpvar_24 = max (float((dist_21 > 
    (xlv_TEXCOORD4.z / xlv_TEXCOORD4.w)
  )), lightShadowDataX_20);
  tmpvar_19 = tmpvar_24;
  lowp vec3 tmpvar_25;
  tmpvar_25 = (((final_2 + tmpvar_18) * tmpvar_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_25;
  lowp vec4 tmpvar_26;
  tmpvar_26.w = 1.0;
  tmpvar_26.xyz = tmpvar_25;
  gl_FragData[0] = tmpvar_26;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

uniform highp vec4 _LightShadowData;
uniform sampler2D _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float tmpvar_19;
  mediump float lightShadowDataX_20;
  highp float dist_21;
  lowp float tmpvar_22;
  tmpvar_22 = texture2DProj (_ShadowMapTexture, xlv_TEXCOORD4).x;
  dist_21 = tmpvar_22;
  highp float tmpvar_23;
  tmpvar_23 = _LightShadowData.x;
  lightShadowDataX_20 = tmpvar_23;
  highp float tmpvar_24;
  tmpvar_24 = max (float((dist_21 > 
    (xlv_TEXCOORD4.z / xlv_TEXCOORD4.w)
  )), lightShadowDataX_20);
  tmpvar_19 = tmpvar_24;
  lowp vec3 tmpvar_25;
  tmpvar_25 = (((final_2 + tmpvar_18) * tmpvar_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_25;
  lowp vec4 tmpvar_26;
  tmpvar_26.w = 1.0;
  tmpvar_26.xyz = tmpvar_25;
  gl_FragData[0] = tmpvar_26;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" "VERTEXLIGHT_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
}



#endif
#ifdef FRAGMENT

uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  gl_FragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" "VERTEXLIGHT_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp vec3 tmpvar_19;
  tmpvar_19 = ((final_2 + tmpvar_18) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_19;
  lowp vec4 tmpvar_20;
  tmpvar_20.w = 1.0;
  tmpvar_20.xyz = tmpvar_19;
  _glesFragData[0] = tmpvar_20;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" "VERTEXLIGHT_ON" }
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

uniform highp vec4 _LightShadowData;
uniform sampler2D _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float tmpvar_19;
  mediump float lightShadowDataX_20;
  highp float dist_21;
  lowp float tmpvar_22;
  tmpvar_22 = texture2DProj (_ShadowMapTexture, xlv_TEXCOORD4).x;
  dist_21 = tmpvar_22;
  highp float tmpvar_23;
  tmpvar_23 = _LightShadowData.x;
  lightShadowDataX_20 = tmpvar_23;
  highp float tmpvar_24;
  tmpvar_24 = max (float((dist_21 > 
    (xlv_TEXCOORD4.z / xlv_TEXCOORD4.w)
  )), lightShadowDataX_20);
  tmpvar_19 = tmpvar_24;
  lowp vec3 tmpvar_25;
  tmpvar_25 = (((final_2 + tmpvar_18) * tmpvar_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_25;
  lowp vec4 tmpvar_26;
  tmpvar_26.w = 1.0;
  tmpvar_26.xyz = tmpvar_25;
  gl_FragData[0] = tmpvar_26;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

#extension GL_EXT_shadow_samplers : enable
attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

#extension GL_EXT_shadow_samplers : enable
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  lowp float tmpvar_20;
  tmpvar_20 = shadow2DEXT (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  highp float tmpvar_21;
  tmpvar_21 = (_LightShadowData.x + (tmpvar_20 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_21;
  lowp vec3 tmpvar_22;
  tmpvar_22 = (((final_2 + tmpvar_18) * shadow_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_22;
  lowp vec4 tmpvar_23;
  tmpvar_23.w = 1.0;
  tmpvar_23.xyz = tmpvar_22;
  gl_FragData[0] = tmpvar_23;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
out highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
in highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  mediump float tmpvar_20;
  tmpvar_20 = texture (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  lowp float tmpvar_21;
  tmpvar_21 = tmpvar_20;
  highp float tmpvar_22;
  tmpvar_22 = (_LightShadowData.x + (tmpvar_21 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_22;
  lowp vec3 tmpvar_23;
  tmpvar_23 = (((final_2 + tmpvar_18) * shadow_19) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_23;
  lowp vec4 tmpvar_24;
  tmpvar_24.w = 1.0;
  tmpvar_24.xyz = tmpvar_23;
  _glesFragData[0] = tmpvar_24;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES


#ifdef VERTEX

#extension GL_EXT_shadow_samplers : enable
attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

#extension GL_EXT_shadow_samplers : enable
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  lowp float tmpvar_20;
  tmpvar_20 = shadow2DEXT (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  highp float tmpvar_21;
  tmpvar_21 = (_LightShadowData.x + (tmpvar_20 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_21;
  lowp vec3 tmpvar_22;
  tmpvar_22 = (((final_2 + tmpvar_18) * shadow_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_22;
  lowp vec4 tmpvar_23;
  tmpvar_23.w = 1.0;
  tmpvar_23.xyz = tmpvar_22;
  gl_FragData[0] = tmpvar_23;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
out highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
in highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  mediump float tmpvar_20;
  tmpvar_20 = texture (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  lowp float tmpvar_21;
  tmpvar_21 = tmpvar_20;
  highp float tmpvar_22;
  tmpvar_22 = (_LightShadowData.x + (tmpvar_21 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_22;
  lowp vec3 tmpvar_23;
  tmpvar_23 = (((final_2 + tmpvar_18) * shadow_19) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_23;
  lowp vec4 tmpvar_24;
  tmpvar_24.w = 1.0;
  tmpvar_24.xyz = tmpvar_23;
  _glesFragData[0] = tmpvar_24;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES


#ifdef VERTEX

#extension GL_EXT_shadow_samplers : enable
attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

#extension GL_EXT_shadow_samplers : enable
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  lowp float tmpvar_20;
  tmpvar_20 = shadow2DEXT (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  highp float tmpvar_21;
  tmpvar_21 = (_LightShadowData.x + (tmpvar_20 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_21;
  lowp vec3 tmpvar_22;
  tmpvar_22 = (((final_2 + tmpvar_18) * shadow_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_22;
  lowp vec4 tmpvar_23;
  tmpvar_23.w = 1.0;
  tmpvar_23.xyz = tmpvar_22;
  gl_FragData[0] = tmpvar_23;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
out highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
in highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  mediump float tmpvar_20;
  tmpvar_20 = texture (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  lowp float tmpvar_21;
  tmpvar_21 = tmpvar_20;
  highp float tmpvar_22;
  tmpvar_22 = (_LightShadowData.x + (tmpvar_21 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_22;
  lowp vec3 tmpvar_23;
  tmpvar_23 = (((final_2 + tmpvar_18) * shadow_19) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_23;
  lowp vec4 tmpvar_24;
  tmpvar_24.w = 1.0;
  tmpvar_24.xyz = tmpvar_23;
  _glesFragData[0] = tmpvar_24;
}



#endif"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" "VERTEXLIGHT_ON" }
"!!GLES


#ifdef VERTEX

#extension GL_EXT_shadow_samplers : enable
attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
attribute vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  highp vec3 binormal_3;
  lowp vec3 tmpvar_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  mediump vec3 tmpvar_7;
  tmpvar_7 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_3 = tmpvar_7;
  highp vec3 tmpvar_8;
  tmpvar_8 = tmpvar_2.xyz;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_1;
  highp mat3 tmpvar_10;
  tmpvar_10[0].x = tmpvar_8.x;
  tmpvar_10[0].y = binormal_3.x;
  tmpvar_10[0].z = tmpvar_9.x;
  tmpvar_10[1].x = tmpvar_8.y;
  tmpvar_10[1].y = binormal_3.y;
  tmpvar_10[1].z = tmpvar_9.y;
  tmpvar_10[2].x = tmpvar_8.z;
  tmpvar_10[2].y = binormal_3.z;
  tmpvar_10[2].z = tmpvar_9.z;
  highp vec3 tmpvar_11;
  tmpvar_11 = (tmpvar_10 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_4 = tmpvar_11;
  highp vec4 tmpvar_12;
  tmpvar_12.w = 1.0;
  tmpvar_12.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_13;
  tmpvar_13 = (tmpvar_10 * ((
    (_World2Object * tmpvar_12)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_5 = tmpvar_13;
  highp mat3 tmpvar_14;
  tmpvar_14[0] = _World2Object[0].xyz;
  tmpvar_14[1] = _World2Object[1].xyz;
  tmpvar_14[2] = _World2Object[2].xyz;
  lowp vec3 tmpvar_15;
  tmpvar_15 = (tmpvar_14 * vec3(0.0, 1.0, 0.0));
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_10 * tmpvar_15);
  tmpvar_6 = tmpvar_16;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_4;
  xlv_TEXCOORD2 = tmpvar_5;
  xlv_TEXCOORD3 = tmpvar_6;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT

#extension GL_EXT_shadow_samplers : enable
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD1;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD3;
varying highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture2D (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture2D (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture2D (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture2D (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  lowp float tmpvar_20;
  tmpvar_20 = shadow2DEXT (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  highp float tmpvar_21;
  tmpvar_21 = (_LightShadowData.x + (tmpvar_20 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_21;
  lowp vec3 tmpvar_22;
  tmpvar_22 = (((final_2 + tmpvar_18) * shadow_19) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_22;
  lowp vec4 tmpvar_23;
  tmpvar_23.w = 1.0;
  tmpvar_23.xyz = tmpvar_22;
  gl_FragData[0] = tmpvar_23;
}



#endif"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" "VERTEXLIGHT_ON" }
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
in vec4 _glesTANGENT;
uniform highp vec3 _WorldSpaceCameraPos;
uniform lowp vec4 _WorldSpaceLightPos0;
uniform highp mat4 unity_World2Shadow[4];
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
uniform highp mat4 _World2Object;
uniform highp vec4 unity_Scale;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD1;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD3;
out highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  mediump vec4 tmpvar_2;
  tmpvar_2.xyz = normalize(_glesTANGENT.xyz);
  tmpvar_2.w = _glesTANGENT.w;
  lowp vec3 oUp_3;
  highp vec3 binormal_4;
  lowp vec3 tmpvar_5;
  lowp vec3 tmpvar_6;
  lowp vec3 tmpvar_7;
  mediump vec3 tmpvar_8;
  tmpvar_8 = (((tmpvar_1.yzx * tmpvar_2.zxy) - (tmpvar_1.zxy * tmpvar_2.yzx)) * _glesTANGENT.w);
  binormal_4 = tmpvar_8;
  highp vec3 tmpvar_9;
  tmpvar_9 = tmpvar_2.xyz;
  highp vec3 tmpvar_10;
  tmpvar_10 = tmpvar_1;
  highp mat3 tmpvar_11;
  tmpvar_11[0].x = tmpvar_9.x;
  tmpvar_11[0].y = binormal_4.x;
  tmpvar_11[0].z = tmpvar_10.x;
  tmpvar_11[1].x = tmpvar_9.y;
  tmpvar_11[1].y = binormal_4.y;
  tmpvar_11[1].z = tmpvar_10.y;
  tmpvar_11[2].x = tmpvar_9.z;
  tmpvar_11[2].y = binormal_4.z;
  tmpvar_11[2].z = tmpvar_10.z;
  highp vec3 tmpvar_12;
  tmpvar_12 = (tmpvar_11 * (_World2Object * _WorldSpaceLightPos0).xyz);
  tmpvar_5 = tmpvar_12;
  highp vec4 tmpvar_13;
  tmpvar_13.w = 1.0;
  tmpvar_13.xyz = _WorldSpaceCameraPos;
  highp vec3 tmpvar_14;
  tmpvar_14 = (tmpvar_11 * ((
    (_World2Object * tmpvar_13)
  .xyz * unity_Scale.w) - _glesVertex.xyz));
  tmpvar_6 = tmpvar_14;
  highp mat3 tmpvar_15;
  tmpvar_15[0] = _World2Object[0].xyz;
  tmpvar_15[1] = _World2Object[1].xyz;
  tmpvar_15[2] = _World2Object[2].xyz;
  highp vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 * vec3(0.0, 1.0, 0.0));
  oUp_3 = tmpvar_16;
  highp vec3 tmpvar_17;
  tmpvar_17 = (tmpvar_11 * oUp_3);
  tmpvar_7 = tmpvar_17;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD1 = tmpvar_5;
  xlv_TEXCOORD2 = tmpvar_6;
  xlv_TEXCOORD3 = tmpvar_7;
  xlv_TEXCOORD4 = (unity_World2Shadow[0] * (_Object2World * _glesVertex));
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform highp vec4 _LightShadowData;
uniform lowp sampler2DShadow _ShadowMapTexture;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _NormMap;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fSpecularColor;
uniform mediump float fSpecularExponent;
uniform mediump float fSpecularScale;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _SpecTex;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD1;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD3;
in highp vec4 xlv_TEXCOORD4;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 final_2;
  lowp vec3 SpecularLighting_3;
  lowp vec3 tmpvar_4;
  tmpvar_4 = normalize(xlv_TEXCOORD2);
  lowp vec3 tmpvar_5;
  tmpvar_5 = normalize(xlv_TEXCOORD1);
  lowp vec3 tmpvar_6;
  tmpvar_6 = ((texture (_NormMap, xlv_TEXCOORD0).xyz * 2.0) - 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_SpecTex, xlv_TEXCOORD0);
  lowp vec4 tmpvar_8;
  tmpvar_8 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_9;
  tmpvar_9.y = 0.5;
  tmpvar_9.x = clamp (dot (tmpvar_4, tmpvar_6), 0.0, 1.0);
  lowp vec4 tmpvar_10;
  tmpvar_10 = texture (_FresnelWarpTex, tmpvar_9);
  lowp vec2 tmpvar_11;
  tmpvar_11.y = 0.1;
  tmpvar_11.x = ((dot (tmpvar_6, tmpvar_5) * 0.5) + 0.5);
  lowp float tmpvar_12;
  tmpvar_12 = clamp (dot (tmpvar_5, (
    (2.0 * (dot (tmpvar_6, tmpvar_4) * tmpvar_6))
   - tmpvar_4)), 0.0, 1.0);
  mediump vec3 tmpvar_13;
  tmpvar_13 = vec3(pow (tmpvar_12, fSpecularExponent));
  SpecularLighting_3 = tmpvar_13;
  lowp vec3 tmpvar_14;
  tmpvar_14 = (SpecularLighting_3 * _LightColor0.xyz);
  SpecularLighting_3 = tmpvar_14;
  lowp vec3 tmpvar_15;
  tmpvar_15 = ((texture (_DiffuseWarpTex, tmpvar_11).xyz * _LightColor0.xyz) * texture (_MainTex, xlv_TEXCOORD0).xyz);
  mediump vec3 tmpvar_16;
  tmpvar_16 = (tmpvar_15 + ((
    (tmpvar_14 * fSpecularScale)
   * tmpvar_7.xyz) * fSpecularColor.xyz));
  final_2 = tmpvar_16;
  mediump vec3 tmpvar_17;
  tmpvar_17 = ((tmpvar_10.x * fRimLightScale) * tmpvar_8.xyz);
  rimLighting_1 = tmpvar_17;
  lowp vec3 tmpvar_18;
  tmpvar_18 = ((rimLighting_1 * clamp (
    dot (tmpvar_6, xlv_TEXCOORD3)
  , 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_18;
  lowp float shadow_19;
  mediump float tmpvar_20;
  tmpvar_20 = texture (_ShadowMapTexture, xlv_TEXCOORD4.xyz);
  lowp float tmpvar_21;
  tmpvar_21 = tmpvar_20;
  highp float tmpvar_22;
  tmpvar_22 = (_LightShadowData.x + (tmpvar_21 * (1.0 - _LightShadowData.x)));
  shadow_19 = tmpvar_22;
  lowp vec3 tmpvar_23;
  tmpvar_23 = (((final_2 + tmpvar_18) * shadow_19) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  final_2 = tmpvar_23;
  lowp vec4 tmpvar_24;
  tmpvar_24.w = 1.0;
  tmpvar_24.xyz = tmpvar_23;
  _glesFragData[0] = tmpvar_24;
}



#endif"
}
}
Program "fp" {
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_OFF" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_OFF" "DIRLIGHTMAP_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_OFF" }
"!!GLES3"
}
SubProgram "gles " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES"
}
SubProgram "gles3 " {
Keywords { "DIRECTIONAL" "SHADOWS_SCREEN" "SHADOWS_NATIVE" "LIGHTMAP_ON" "DIRLIGHTMAP_ON" }
"!!GLES3"
}
}
 }
}
SubShader { 
 LOD 100
 Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Geometry+490" "RenderType"="Opaque" }
 Pass {
  Name "FORWARDBASE"
  Tags { "LIGHTMODE"="ForwardBase" "QUEUE"="Geometry+490" "RenderType"="Opaque" }
  Cull Off
  Fog { Mode Off }
Program "vp" {
SubProgram "gles " {
"!!GLES


#ifdef VERTEX

attribute vec4 _glesVertex;
attribute vec3 _glesNormal;
attribute vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD5;
void main ()
{
  lowp vec3 tmpvar_1;
  highp vec3 tmpvar_2;
  tmpvar_2 = normalize((_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz));
  tmpvar_1 = tmpvar_2;
  highp mat3 tmpvar_3;
  tmpvar_3[0] = _Object2World[0].xyz;
  tmpvar_3[1] = _Object2World[1].xyz;
  tmpvar_3[2] = _Object2World[2].xyz;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD2 = normalize((tmpvar_3 * normalize(_glesNormal)));
  xlv_TEXCOORD5 = tmpvar_1;
}



#endif
#ifdef FRAGMENT

uniform highp vec4 _WorldSpaceLightPos0;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
varying mediump vec2 xlv_TEXCOORD0;
varying lowp vec3 xlv_TEXCOORD2;
varying lowp vec3 xlv_TEXCOORD5;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 L_2;
  lowp vec3 tmpvar_3;
  tmpvar_3 = normalize(xlv_TEXCOORD2);
  highp vec3 tmpvar_4;
  tmpvar_4 = normalize(_WorldSpaceLightPos0.xyz);
  L_2 = tmpvar_4;
  lowp vec4 tmpvar_5;
  tmpvar_5 = texture2D (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_6;
  tmpvar_6.y = 0.5;
  tmpvar_6.x = clamp (dot (normalize(xlv_TEXCOORD5), tmpvar_3), 0.0, 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture2D (_FresnelWarpTex, tmpvar_6);
  lowp vec2 tmpvar_8;
  tmpvar_8.y = 0.1;
  tmpvar_8.x = ((dot (tmpvar_3, L_2) * 0.5) + 0.5);
  mediump vec3 tmpvar_9;
  tmpvar_9 = ((tmpvar_7.x * fRimLightScale) * tmpvar_5.xyz);
  rimLighting_1 = tmpvar_9;
  lowp vec3 tmpvar_10;
  tmpvar_10 = ((rimLighting_1 * clamp (tmpvar_3.y, 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_10;
  lowp vec4 tmpvar_11;
  tmpvar_11.w = 1.0;
  tmpvar_11.xyz = (((
    (texture2D (_DiffuseWarpTex, tmpvar_8).xyz * _LightColor0.xyz)
   * texture2D (_MainTex, xlv_TEXCOORD0).xyz) + tmpvar_10) + texture2D (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  gl_FragData[0] = tmpvar_11;
}



#endif"
}
SubProgram "gles3 " {
"!!GLES3#version 300 es


#ifdef VERTEX


in vec4 _glesVertex;
in vec3 _glesNormal;
in vec4 _glesMultiTexCoord0;
uniform highp vec3 _WorldSpaceCameraPos;
uniform highp mat4 glstate_matrix_mvp;
uniform highp mat4 _Object2World;
out mediump vec2 xlv_TEXCOORD0;
out lowp vec3 xlv_TEXCOORD2;
out lowp vec3 xlv_TEXCOORD5;
void main ()
{
  lowp vec3 tmpvar_1;
  tmpvar_1 = normalize(_glesNormal);
  lowp vec3 tmpvar_2;
  lowp vec3 tmpvar_3;
  highp vec3 tmpvar_4;
  tmpvar_4 = normalize((_WorldSpaceCameraPos - (_Object2World * _glesVertex).xyz));
  tmpvar_3 = tmpvar_4;
  highp mat3 tmpvar_5;
  tmpvar_5[0] = _Object2World[0].xyz;
  tmpvar_5[1] = _Object2World[1].xyz;
  tmpvar_5[2] = _Object2World[2].xyz;
  highp vec3 tmpvar_6;
  tmpvar_6 = normalize((tmpvar_5 * tmpvar_1));
  tmpvar_2 = tmpvar_6;
  gl_Position = (glstate_matrix_mvp * _glesVertex);
  xlv_TEXCOORD0 = _glesMultiTexCoord0.xy;
  xlv_TEXCOORD2 = tmpvar_2;
  xlv_TEXCOORD5 = tmpvar_3;
}



#endif
#ifdef FRAGMENT


layout(location=0) out mediump vec4 _glesFragData[4];
uniform highp vec4 _WorldSpaceLightPos0;
uniform lowp vec4 _LightColor0;
uniform sampler2D _MainTex;
uniform sampler2D _FresnelWarpTex;
uniform sampler2D _DiffuseWarpTex;
uniform lowp vec4 fRimLightColor;
uniform mediump float fRimLightScale;
uniform sampler2D _RimTex;
uniform sampler2D _SelfIlluTex;
in mediump vec2 xlv_TEXCOORD0;
in lowp vec3 xlv_TEXCOORD2;
in lowp vec3 xlv_TEXCOORD5;
void main ()
{
  lowp vec3 rimLighting_1;
  lowp vec3 L_2;
  lowp vec3 tmpvar_3;
  tmpvar_3 = normalize(xlv_TEXCOORD2);
  highp vec3 tmpvar_4;
  tmpvar_4 = normalize(_WorldSpaceLightPos0.xyz);
  L_2 = tmpvar_4;
  lowp vec4 tmpvar_5;
  tmpvar_5 = texture (_RimTex, xlv_TEXCOORD0);
  lowp vec2 tmpvar_6;
  tmpvar_6.y = 0.5;
  tmpvar_6.x = clamp (dot (normalize(xlv_TEXCOORD5), tmpvar_3), 0.0, 1.0);
  lowp vec4 tmpvar_7;
  tmpvar_7 = texture (_FresnelWarpTex, tmpvar_6);
  lowp vec2 tmpvar_8;
  tmpvar_8.y = 0.1;
  tmpvar_8.x = ((dot (tmpvar_3, L_2) * 0.5) + 0.5);
  mediump vec3 tmpvar_9;
  tmpvar_9 = ((tmpvar_7.x * fRimLightScale) * tmpvar_5.xyz);
  rimLighting_1 = tmpvar_9;
  lowp vec3 tmpvar_10;
  tmpvar_10 = ((rimLighting_1 * clamp (tmpvar_3.y, 0.0, 1.0)) * fRimLightColor.xyz);
  rimLighting_1 = tmpvar_10;
  lowp vec4 tmpvar_11;
  tmpvar_11.w = 1.0;
  tmpvar_11.xyz = (((
    (texture (_DiffuseWarpTex, tmpvar_8).xyz * _LightColor0.xyz)
   * texture (_MainTex, xlv_TEXCOORD0).xyz) + tmpvar_10) + texture (_SelfIlluTex, xlv_TEXCOORD0).xyz);
  _glesFragData[0] = tmpvar_11;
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
}
Fallback "VertexLit"
}