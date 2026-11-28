// SpaceCorp // shader CRT pour Windows Terminal (expérimental)
// Scanlines légères + halo phosphore + vignette.
// Activer/désactiver dans un panneau : Ctrl+Alt+R

Texture2D shaderTexture;
SamplerState samplerState;

cbuffer PixelShaderSettings
{
    float  Time;
    float  Scale;
    float2 Resolution;
    float4 Background;
};

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET
{
    float4 color = shaderTexture.Sample(samplerState, tex);
    float2 px = 1.0 / Resolution;

    // Halo phosphore : moyenne des voisins ajoutée en douceur
    float3 glow = 0;
    glow += shaderTexture.Sample(samplerState, tex + float2( 1.5 * px.x, 0)).rgb;
    glow += shaderTexture.Sample(samplerState, tex + float2(-1.5 * px.x, 0)).rgb;
    glow += shaderTexture.Sample(samplerState, tex + float2(0,  1.5 * px.y)).rgb;
    glow += shaderTexture.Sample(samplerState, tex + float2(0, -1.5 * px.y)).rgb;
    color.rgb += glow * 0.06;

    // Scanlines (une ligne sur deux, adaptée au DPI)
    float line = 0.90 + 0.10 * sin(pos.y * 3.14159 / max(Scale, 1.0));
    color.rgb *= line;

    // Vignette
    float2 uv = tex - 0.5;
    color.rgb *= 1.0 - dot(uv, uv) * 0.45;

    // Léger scintillement
    color.rgb *= 0.985 + 0.015 * sin(Time * 60.0);

    return color;
}
