#pragma header

// Star Power: moldura dourada pulsando e brilhos subindo pelas laterais
uniform float uTime;
uniform float uIntensity;

float sorteio(vec2 p)
{
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float brilhos(vec2 uv, float colunas, float velocidade)
{
    vec2 g = vec2(uv.x * colunas, (uv.y + uTime * velocidade) * colunas * 0.5625);
    vec2 id = floor(g);
    vec2 f = fract(g) - 0.5;
    float s = sorteio(id);
    if (s < 0.72) return 0.0;
    f += vec2(sorteio(id + 3.1), sorteio(id + 7.7)) * 0.4 - 0.2;
    // estrelinha de quatro pontas
    float d = sqrt(abs(f.x)) + sqrt(abs(f.y));
    float pisca = 0.6 + 0.4 * sin(uTime * 6.0 + s * 40.0);
    return smoothstep(0.65, 0.25, d) * pisca;
}

void main()
{
    vec2 uv = openfl_TextureCoordv;
    vec2 c = uv - 0.5;

    // quanto mais perto da borda, mais forte (o meio fica limpo pras notas)
    float borda = smoothstep(0.30, 0.72, length(c * vec2(1.0, 1.1)));
    float lado = smoothstep(0.22, 0.48, abs(c.x));
    float pulso = 0.85 + 0.15 * sin(uTime * 5.0);

    float luz = brilhos(uv, 18.0, 0.12) + brilhos(uv + 0.37, 28.0, 0.20) * 0.7;
    luz *= lado;

    vec3 dourado = vec3(1.0, 0.72, 0.18);
    float aBorda = borda * 0.55 * pulso;
    float aLuz = clamp(luz, 0.0, 1.0);
    float a = clamp(aBorda + aLuz, 0.0, 1.0) * uIntensity;
    vec3 cor = mix(dourado, vec3(1.0, 0.97, 0.75), aLuz);

    gl_FragColor = vec4(cor * a, a);
}
