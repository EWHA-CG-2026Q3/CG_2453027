Shader "CG/S17_MyTexture"
{
    Properties
    {
        _BaseMap ("Base Map", 2D) = "white" {}
    }
    SubShader
    {
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            sampler2D _BaseMap;

            void vert(float3 positionOS : POSITION,
                      float2 uv : TEXCOORD0,
                      out float2 uvOut : TEXCOORD0,
                      out float4 positionCS : SV_POSITION)
            {
                uvOut = uv;
                positionCS = TransformObjectToHClip(positionOS);
            }

            float4 frag(float2 uv : TEXCOORD0) : SV_Target
            {
                // 미션 1 (확인 완료): p = uv * 0.25 + float2(0.25, 0.5);
                // 미션 2 (확인 완료): p = uv * 2; 범위 밖은 회색으로 반환
                float2 p = uv * 0.25 + float2(0.5, 0);
                return tex2D(_BaseMap, p);
            }
            ENDHLSL
        }
    }
}