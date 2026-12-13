Shader "Final_WishingSky"
{
    SubShader
    {
        Tags { "Queue"="Background" "RenderType"="Background" "PreviewType"="Skybox" }
        Cull Off ZWrite Off
        Pass
        {
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            struct SkyPoint { float4 clip : SV_POSITION; float3 direction : TEXCOORD0; };
            SkyPoint Vert(float4 vertex : POSITION)
            {
                SkyPoint o;
                o.clip = TransformObjectToHClip(vertex.xyz);
                o.direction = vertex.xyz;
                return o;
            }
            float Hash(float2 p) { return frac(sin(dot(p,float2(17.21,71.39))) * 4375.13); }
            float Thread(float2 p, float2 a, float2 b)
            {
                float2 segment = b-a;
                float d = length(p-a-segment*saturate(dot(p-a,segment)/dot(segment,segment)));
                float width = max(fwidth(d), .0005);
                return 1-smoothstep(.00045,.00045+width,d);
            }
            float BrightStar(float2 p, float2 center)
            {
                float2 q = abs(p-center);
                float core = exp(-length(q)*520);
                float crossGlow = exp(-q.x*1900-q.y*180) + exp(-q.x*180-q.y*1900);
                return core + .45*crossGlow;
            }
            float BigDipper(float2 p)
            {
                // Alkaid, Mizar, Alioth, Megrez, Dubhe, Merak, Phecda.
                float2 a=float2(.14,.37), b=float2(.21,.39), c=float2(.27,.36);
                float2 d=float2(.33,.32), e=float2(.44,.34), f=float2(.435,.26), g=float2(.35,.25);
                float links=Thread(p,a,b)+Thread(p,b,c)+Thread(p,c,d)+Thread(p,d,e)
                    +Thread(p,e,f)+Thread(p,f,g)+Thread(p,g,d);
                return links*.12 + BrightStar(p,a)+BrightStar(p,b)+BrightStar(p,c)
                    +BrightStar(p,d)*.72+BrightStar(p,e)+BrightStar(p,f)+BrightStar(p,g);
            }

            float3 Orion(float2 p)
            {
                // Betelgeuse and Bellatrix above the three belt stars, Saiph and Rigel below.
                float2 left=float2(-.67,.36), right=float2(-.54,.38);
                float2 alnitak=float2(-.635,.274), alnilam=float2(-.612,.285), mintaka=float2(-.59,.298);
                float2 saiph=float2(-.665,.18), rigel=float2(-.54,.19);
                float links=Thread(p,left,alnitak)+Thread(p,right,mintaka)+Thread(p,alnitak,alnilam)
                    +Thread(p,alnilam,mintaka)+Thread(p,alnitak,saiph)+Thread(p,mintaka,rigel);
                float cool=BrightStar(p,right)+BrightStar(p,alnitak)+BrightStar(p,alnilam)
                    +BrightStar(p,mintaka)+BrightStar(p,saiph)+1.3*BrightStar(p,rigel);
                return float3(.65,.80,1)*(cool+.12*links)+float3(1,.66,.42)*BrightStar(p,left);
            }

            float Meteor(float2 p, float age, float2 origin)
            {
                const float duration=.72;
                if (age<0 || age>duration) return 0;
                float2 velocity=float2(-.31,-.19);
                float2 head=origin+velocity*age;
                float2 delta=p-head;
                float2 trail=-normalize(velocity);
                float along=dot(delta,trail);
                float distanceToTrail=length(delta-trail*clamp(along,0,.085));
                float glow=exp(-distanceToTrail*1250)*saturate(1-along/.085);
                return glow*smoothstep(0,.10,age)*(1-smoothstep(.48,duration,age));
            }

            half4 Frag(SkyPoint i) : SV_Target
            {
                float3 dir = normalize(i.direction);
                float az = atan2(dir.x,dir.z);
                float altitude = asin(clamp(dir.y,-1,1));
                float2 p = float2(az,altitude);
                float3 sky = lerp(float3(.055,.096,.158),float3(.006,.011,.045),smoothstep(-.04,.9,altitude));
                float2 grid = float2((az / TWO_PI + .5)*420,altitude*70);
                float2 cell = floor(grid);
                cell.x = fmod(cell.x+420,420);
                float seed = Hash(cell);
                float2 offset = float2(Hash(cell+3),Hash(cell+17))*.64+.18;
                float star = 1-smoothstep(.025,.13,length(frac(grid)-offset));
                sky += star * step(.9905,seed) * (.25+.4*seed) * smoothstep(.02,.16,altitude);
                float2 lunar = p-float2(-.34,.29);
                float crescent = (1-smoothstep(.034,.036,length(lunar))) * smoothstep(.030,.032,length(lunar-float2(.014,.009)));
                sky += float3(.75,.88,1) * (crescent*2 + .09*exp(-13*length(lunar)));
                sky += float3(.69,.83,1)*BigDipper(p) + Orion(p);
                float cycle=floor(_Time.y/21);
                float age=fmod(_Time.y,21)-5-4*Hash(float2(cycle,7));
                float2 origin=float2(lerp(-.27,.44,Hash(float2(cycle,11))),.455);
                float streak=Meteor(p,age,origin);
                if (fmod(cycle,3)==1) streak+=Meteor(p,age-1.05,origin+float2(.09,-.03));
                sky += float3(.75,.89,1)*streak*2;
                float farRidge = .067+.028*sin(az*8)+.018*sin(az*19+.6)+.009*sin(az*41);
                float nearRidge = .018+.017*sin(az*5+1)+.013*sin(az*13)+.005*sin(az*39);
                sky = lerp(float3(.036,.056,.094),sky,smoothstep(farRidge-.002,farRidge+.002,altitude));
                sky = lerp(float3(.017,.032,.052),sky,smoothstep(nearRidge-.002,nearRidge+.002,altitude));
                return half4(sky,1);
            }
            ENDHLSL
        }
    }
}
