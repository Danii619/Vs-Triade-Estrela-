#pragma header

// Star Power: raios de sol entrando por cima da tela
uniform float uTime;
uniform float uIntensity;
uniform float uBatida;   // 1 na batida, descendo até 0

float sorteio(float n)
{
    return fract(sin(n * 12.9898) * 4375.8545);
}

// ruído suave de uma dimensão
float ruido(float x)
{
    float i = floor(x);
    float f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    return mix(sorteio(i), sorteio(i + 1.0), f);
}

// feixes: duas camadas andando devagar em sentidos opostos
float feixes(float ang, float escala, float vel)
{
    float a = ruido(ang * escala + uTime * vel + 40.0);
    float b = ruido(ang * escala * 1.7 - uTime * vel * 1.3 + 90.0);
    return a * b;
}

void main()
{
    vec2 uv = openfl_TextureCoordv;

    // o sol fica fora da tela, em cima e um pouco pra esquerda
    vec2 p = vec2((uv.x - 0.20) * 1.7778, uv.y + 0.42);
    float dist = length(p);
    float ang = atan(p.x, p.y);

    // raios largos e macios + raios finos por cima
    float largos = smoothstep(0.12, 0.75, feixes(ang, 5.0, 0.10));
    float finos = smoothstep(0.22, 0.85, feixes(ang, 17.0, 0.16));
    float raios = largos * 0.75 + finos * 0.55 * (0.35 + largos);

    // os raios crescem quando o Star Power liga e somem com a distância
    float alcance = mix(0.55, 2.25, uIntensity);
    float queda = 1.0 - smoothstep(0.30, alcance, dist);
    queda *= queda;

    // clarão em volta do sol, respirando devagar
    float clarao = exp(-dist * 2.6) * (0.95 + 0.10 * sin(uTime * 1.6));

    float luz = raios * queda * 1.15 + clarao * 0.55 + queda * 0.10;
    luz *= 1.0 + 0.45 * uBatida;

    // segura o brilho pra não estourar em cima das notas
    luz = 0.90 * (1.0 - exp(-luz * 1.45));

    // perto do sol é quase branco, longe vai pro laranja
    vec3 quente = vec3(1.0, 0.50, 0.14);
    vec3 ouro = vec3(1.0, 0.78, 0.36);
    vec3 branco = vec3(1.0, 0.95, 0.80);
    vec3 cor = mix(quente, ouro, smoothstep(0.05, 0.45, luz));
    cor = mix(cor, branco, smoothstep(0.45, 0.90, luz));

    // granulado bem leve pra não formar faixas no degradê
    float grao = (sorteio(dot(uv, vec2(91.7, 47.3)) + fract(uTime)) - 0.5) / 128.0;

    vec3 luzFinal = max(cor * luz + grao * step(0.01, luz), 0.0) * uIntensity;

    // alfa baixo = a luz soma com o cenário em vez de tampar
    float a = clamp(luz * 0.22, 0.0, 0.5) * uIntensity;
    gl_FragColor = vec4(min(luzFinal, 1.0), a);
}
