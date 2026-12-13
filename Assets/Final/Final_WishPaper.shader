Shader "Final_WishPaper"
{
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" }
        Pass
        {
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            struct In { float4 pos : POSITION; float3 normal : NORMAL; float2 uv : TEXCOORD0; };
            struct Out { float4 pos : SV_POSITION; float3 normal : TEXCOORD0; float2 uv : TEXCOORD1; };
            Out Vert(In v)
            {
                Out o;
                o.pos = TransformObjectToHClip(v.pos.xyz);
                o.normal = TransformObjectToWorldNormal(v.normal);
                o.uv = v.uv;
                return o;
            }
            half4 Frag(Out i) : SV_Target
            {
                Light moon = GetMainLight();
                float halfLambert = .5 + .5*dot(normalize(i.normal),moon.direction);
                float3 paper = lerp(float3(.38,.19,.09),float3(.94,.72,.40),smoothstep(.24,.78,halfLambert));
                float2 seal = abs(i.uv-float2(.5,.30))*float2(1,2.2);
                float diamond = seal.x+seal.y;
                float ink = 1-smoothstep(.016,.026,abs(diamond-.20));
                ink += 1-smoothstep(.04,.06,diamond);
                return half4(lerp(paper,float3(.45,.052,.026),saturate(ink)),1);
            }
            ENDHLSL
        }
    }
}
