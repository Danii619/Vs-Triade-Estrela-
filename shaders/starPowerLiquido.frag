#pragma header

// Líquido da cabeça do Danii, em cores chapadas. A imagem é só o molde:
// vermelho = rosto, alfa = onde pode ter líquido
uniform float uTime;
uniform float uNivel;   // 0 vazia, 1 cheia
uniform float uAgito;   // sobe a cada nota acertada e balança o líquido
uniform float uOuro;    // 1 durante o Star Power
uniform float uGiro;    // inclinação da cabeça: o líquido continua reto
uniform float uR;
uniform float uG;
uniform float uB;

float onda(float x, float t)
{
    return sin(x * 10.0 + t * 2.6) * 0.7 + sin(x * 17.0 - t * 3.5) * 0.3;
}

float corte(float v)
{
    return smoothstep(-0.004, 0.004, v);
}

void main()
{
    vec2 uv = openfl_TextureCoordv;
    vec4 molde = flixel_texture2D(bitmap, uv);
    if (molde.a < 0.004 || uNivel < 0.004)
    {
        gl_FragColor = vec4(0.0);
        return;
    }
    float rosto = molde.r / molde.a;

    // desentorta: p.y é a altura de verdade na tela
    vec2 q = vec2((uv.x - 0.5) * 1.079, uv.y - 0.5);
    float s = sin(uGiro);
    float c = cos(uGiro);
    vec2 p = vec2(q.x * c - q.y * s, q.x * s + q.y * c) + 0.5;

    float pontas = smoothstep(0.0, 0.08, uNivel) * (1.0 - smoothstep(0.92, 1.0, uNivel));
    float amp = (0.018 + 0.020 * uAgito) * pontas;
    float balanco = (p.x - 0.5) * sin(uTime * 6.0) * 0.10 * uAgito * pontas;
    float base = mix(1.03, -0.06, uNivel);
    float frente = base + balanco + onda(p.x, uTime) * amp;
    float atras = base - 0.030 * pontas - balanco + onda(p.x + 0.45, -uTime * 0.8) * amp;

    vec3 cor = vec3(uR, uG, uB);
    // a sombra do dourado puxa pro laranja, senão fica com cara de mostarda
    vec3 escuro = cor * mix(vec3(0.74), vec3(1.0, 0.76, 0.40), smoothstep(0.35, 1.0, uR));
    vec3 claro = mix(cor, vec3(1.0, 0.97, 0.90), 0.58);

    // dois tons chapados, com a divisa também ondulando
    float divisa = frente + 0.30 + onda(p.x + 0.2, uTime * 0.6) * 0.022;
    vec3 tom = mix(cor, escuro, corte(p.y - divisa));
    tom = mix(tom, claro, 0.24 * rosto);

    // bolhas: bolinhas lisas subindo
    for (int i = 0; i < 6; i++)
    {
        float n = float(i);
        float bx = 0.16 + 0.70 * fract(n * 0.618 + 0.13);
        float vida = fract(uTime * (0.11 + 0.05 * fract(n * 0.37)) + n * 0.291);
        float by = 1.0 - vida * 1.05;
        float raio = 0.013 + 0.012 * fract(n * 0.731);
        float d = length(p - vec2(bx + 0.012 * sin(uTime * 2.0 + n * 2.0), by));
        tom = mix(tom, claro, corte(raio - d) * step(frente + 0.07, by) * 0.75);
    }

    // no Star Power, duas faixas de brilho atravessam por dentro
    float f = p.x + p.y * 0.6 - fract(uTime * 0.38) * 3.2 + 0.7;
    float faixas = corte(0.050 - abs(f)) + corte(0.018 - abs(f - 0.11));
    tom = mix(tom, vec3(1.0, 0.95, 0.68), clamp(faixas, 0.0, 1.0) * 0.70 * uOuro);

    // borda clara da superfície
    tom = mix(tom, claro, (1.0 - corte(p.y - frente - 0.030)) * step(0.001, pontas));

    float dentro = corte(p.y - frente);
    float tras = corte(p.y - atras);
    vec3 fim = mix(mix(cor, vec3(1.0), 0.32), tom, dentro);
    float a = max(dentro, tras) * molde.a;
    gl_FragColor = vec4(clamp(fim, 0.0, 1.0) * a, a);
}
