Shader "Hidden/SparkleParticle"
{
    // キラキラの粒。画像のどこを「粒」として見せるかを選べる
    // _Mode 0：透過PNGのまま（画像の透明度をそのまま使う）
    // _Mode 1：黒い（暗い）ところを粒にする（白い背景の画像向け）
    // _Mode 2：白い（明るい）ところを粒にする（黒い背景の画像向け）
    // 粒の色は Sparkle Color（_Mode 1, 2 のときは、画像の明るさに関係なく Sparkle Color で塗る）
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _Mode ("Mode", Float) = 0
        _Contrast ("Contrast", Range(0.5, 4)) = 1.5
    }
    SubShader
    {
        Tags { "Queue" = "Transparent" "RenderType" = "Transparent" "IgnoreProjector" = "True" }
        Cull Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            sampler2D _MainTex;
            float _Mode, _Contrast;

            struct appdata { float4 vertex : POSITION; float4 color : COLOR; float2 uv : TEXCOORD0; };
            struct v2f { float4 pos : SV_POSITION; float4 color : COLOR; float2 uv : TEXCOORD0; };

            v2f vert (appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.color = v.color;
                o.uv = v.uv;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float4 c = tex2D(_MainTex, i.uv);
                float lum = dot(c.rgb, float3(0.299, 0.587, 0.114));
                if (_Mode < 0.5)
                    return c * i.color;
                float a = _Mode < 1.5 ? (1.0 - lum) : lum;
                a = saturate(pow(saturate(a), 1.0 / _Contrast) * 1.0) * c.a;
                return float4(i.color.rgb, a * i.color.a);
            }
            ENDCG
        }
    }
}
