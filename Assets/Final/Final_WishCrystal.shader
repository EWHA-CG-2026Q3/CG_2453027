Shader "Final_WishCrystal"
{
    Properties { _BaseColor("Crystal tint", Color) = (.09,.65,.8,.78) }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        Pass
        {
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            CBUFFER_START(UnityPerMaterial)
            float4 _BaseColor;
            CBUFFER_END
            struct Input { float4 position : POSITION; float3 normal : NORMAL; };
            struct Surface { float4 clip : SV_POSITION; float3 world : TEXCOORD0; float3 normal : TEXCOORD1; };
            Surface Vert(Input v)
            {
                Surface o;
                o.world = TransformObjectToWorld(v.position.xyz);
                o.clip = TransformWorldToHClip(o.world);
                o.normal = TransformObjectToWorldNormal(v.normal);
                return o;
            }
            half4 Frag(Surface i) : SV_Target
            {
                float3 n = normalize(i.normal), view = GetWorldSpaceNormalizeViewDir(i.world);
                Light moon = GetMainLight();
                float diffuse = saturate(dot(n, moon.direction));
                float rim = pow(1 - saturate(dot(n, view)), 2.8);
                float glint = pow(saturate(dot(reflect(-moon.direction,n),view)), 32);
                float3 color = _BaseColor.rgb * (.48 + diffuse * .85 + rim * 1.7);
                color += moon.color * glint * 3 + rim * float3(.19,.32,.36);
                return half4(color, saturate(_BaseColor.a + rim * .25));
            }
            ENDHLSL
        }
    }
}
