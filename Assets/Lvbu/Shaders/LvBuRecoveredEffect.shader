Shader "Recovered/LvBu/Effect Shader 1"
{
    Properties
    {
        _Color ("Main Color", Color) = (1,1,1,1)
        _Brightness ("Brightness (RGB only)", Float) = 1
        _MainTex ("Main Texture", 2D) = "white" {}
        [Toggle(MASK_ON)] _UseMask ("Use mask", Float) = 0
        _MaskTex ("Mask Texture (R)", 2D) = "white" {}
        _UVParam ("Main UV Offset XY / Scale ZW", Vector) = (0,0,1,1)
        _UVTile ("Main Tile Offset XY / Scale ZW", Vector) = (0,0,1,1)
        _Rotate ("Main UV Rotation", Float) = 0
        _MaskUVParam ("Mask UV Offset XY / Scale ZW", Vector) = (0,0,1,1)
        _MaskRotate ("Mask UV Rotation", Float) = 0
        [Toggle(_FLOW_ON)] _Flow ("Use flow map", Float) = 0
        _FlowUVParam ("Flow UV Offset XY / Strength Z / Bias W", Vector) = (0,0,0,1)
        [NoScaleOffset] _FlowTex ("Flow Texture (RG)", 2D) = "black" {}
        _FlowRotate ("Flow UV Rotation", Float) = 0
        [Toggle(_SEPARATEALPHA_ON)] _SeparateAlpha ("Use separate alpha", Float) = 0
        [NoScaleOffset] _AlphaTex ("Separate Alpha (R)", 2D) = "white" {}
        _AlphaCtrl ("Vertex Alpha Control", Float) = 1
        [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend ("Source Blend", Float) = 5
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlend ("Destination Blend", Float) = 1
        [Enum(UnityEngine.Rendering.CompareFunction)] _ZTest ("Depth Test", Float) = 4
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" }
        Pass
        {
            Name "EFFECT"
            Tags { "LightMode"="Always" }
            Cull Off
            ZWrite Off
            ZTest [_ZTest]
            Blend [_SrcBlend] [_DstBlend]
            Fog { Mode Off }

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 2.0
            #pragma multi_compile_local _ MASK_ON
            #pragma multi_compile_local _ _FLOW_ON
            #pragma multi_compile_local _ _SEPARATEALPHA_ON
            #pragma multi_compile_local _ _SCALE_ON
            #include "UnityCG.cginc"

            sampler2D _MainTex, _MaskTex, _FlowTex, _AlphaTex;
            float4 _MainTex_ST, _MaskTex_ST, _UVParam, _UVTile, _MaskUVParam, _FlowUVParam;
            float _Rotate, _MaskRotate, _FlowRotate;
            half4 _Color;
            half _Brightness, _AlphaCtrl;
            // Original uniforms set by runtime, not per-material properties.
            float4 _ScalePosInWorld;
            float _ScaleSize;

            struct AppData
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                half4 color : COLOR;
            };

            struct Interpolators
            {
                float4 position : SV_POSITION;
                float2 mainUV : TEXCOORD0;
                #if defined(MASK_ON)
                float2 maskUV : TEXCOORD1;
                #endif
                #if defined(_FLOW_ON)
                float2 flowUV : TEXCOORD2;
                #endif
                half4 color : COLOR;
            };

            float2 RotateUVVector(float2 p, float rotateDegrees)
            {
                float sn, cs;
                sincos(rotateDegrees / 57.2958, sn, cs);
                return float2(p.x * cs - p.y * sn, p.x * sn + p.y * cs);
            }

            Interpolators vert(AppData v)
            {
                Interpolators o;
                #if defined(_SCALE_ON)
                float3 worldPosition = mul(unity_ObjectToWorld, v.vertex).xyz;
                worldPosition = (worldPosition - _ScalePosInWorld.xyz) * _ScaleSize + _ScalePosInWorld.xyz;
                o.position = UnityWorldToClipPos(worldPosition);
                #else
                o.position = UnityObjectToClipPos(v.vertex);
                #endif
                float2 uv = RotateUVVector(TRANSFORM_TEX(v.uv, _MainTex) - 0.5, _Rotate);
                o.mainUV = (uv * _UVParam.zw + _UVParam.xy + 0.5) * _UVTile.zw + _UVTile.xy;
                #if defined(MASK_ON)
                float2 mask = RotateUVVector(TRANSFORM_TEX(v.uv, _MaskTex) - 0.5, _MaskRotate);
                o.maskUV = mask * _MaskUVParam.zw + _MaskUVParam.xy + 0.5;
                #endif
                #if defined(_FLOW_ON)
                // No _FlowTex_ST in the original program.
                o.flowUV = RotateUVVector(v.uv - 0.5, _FlowRotate) + 0.5 + _FlowUVParam.xy;
                #endif
                o.color = half4(v.color.rgb, v.color.a * _AlphaCtrl);
                return o;
            }

            half4 frag(Interpolators i) : SV_Target
            {
                float2 uv = i.mainUV;
                #if defined(_FLOW_ON)
                uv += (tex2D(_FlowTex, i.flowUV).rg + _FlowUVParam.w) * _FlowUVParam.z;
                #endif
                half4 c = tex2D(_MainTex, uv);
                #if defined(_SEPARATEALPHA_ON)
                // Original overwrites (not multiplies) main texture alpha, using red and the displaced main UV.
                c.a = tex2D(_AlphaTex, uv).r;
                #endif
                c *= i.color;
                #if defined(MASK_ON)
                c.a *= tex2D(_MaskTex, i.maskUV).r;
                #endif
                c *= _Color;
                c.rgb *= _Brightness;
                return c;
            }
            ENDCG
        }
    }
    Fallback Off
}
