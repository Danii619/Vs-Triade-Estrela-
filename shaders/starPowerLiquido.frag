#pragma header

// Líquido da cabeça do Danii. A imagem é só o molde:
// vermelho = rosto, verde = distância da borda, alfa = onde pode ter líquido
uniform float uTime;
uniform float uNivel;   // 0 vazia, 1 cheia
uniform float uAgito;   // sobe a cada nota acertada e balança o líquido
uniform float uOuro;    // 1 durante o Star Power
uniform float uR;
uniform float uG;
uniform float uB;

float onda(float x, float t, float amp)
{
    return amp * (sin(x * 11.0 + t * 2.6) * 0.65 + sin(x * 19.0 - t * 3.7) * 0.35);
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
    float borda = molde.g / molde.a;

    // superfície: a da frente e a de trás, balançando de um lado pro outro
    float pontas = smoothstep(0.0, 0.08, uNivel) * (1.0 - smoothstep(0.93, 1.0, uNivel));
    float amp = (0.013 + 0.022 * uAgito) * pontas;
    float balanco = (uv.x - 0.5) * sin(uTime * 6.0) * 0.10 * uAgito * pontas;
    float base = mix(0.985, 0.0, uNivel);
    float frente = base + balanco + onda(uv.x, uTime, amp);
    float atras = base - 0.018 * pontas - balanco + onda(uv.x + 0.4, -uTime * 0.8, amp);

    float suave = 0.004;
    float f = smoothstep(-suave, suave, uv.y - frente);
    float t = smoothstep(-suave, suave, uv.y - atras);

    vec3 cor = vec3(uR, uG, uB);
    float fundo = clamp((uv.y - frente) / 0.9, 0.0, 1.0);

    // corpo: mais claro perto da superfície, mais fechado no fundo
    vec3 c = cor * mix(1.14, 0.90, fundo);
    c = mix(c, vec3(1.0), 0.13 * rosto);

    // reflexos de água passeando devagar
    float r1 = sin(uv.x * 17.0 + sin(uv.y * 9.0 + uTime * 1.1) * 1.6 + uTime * 0.7);
    float r2 = sin(uv.y * 15.0 - sin(uv.x * 8.0 - uTime * 0.9) * 1.8);
    c += (cor * 0.55 + 0.10) * pow(clamp(r1 * r2, 0.0, 1.0), 3.0) * 0.45;

    // volume: beirada escura e uma luz por dentro
    c *= mix(0.78, 1.0, smoothstep(0.0, 0.55, borda));

    // bolhas subindo
    float bolhas = 0.0;
    for (int i = 0; i < 8; i++)
    {
        float n = float(i);
        float bx = 0.14 + 0.74 * fract(n * 0.618 + 0.13);
        float vida = fract(uTime * (0.10 + 0.05 * fract(n * 0.37)) + n * 0.291);
        float by = 1.0 - vida * 1.05;
        vec2 d = vec2((uv.x - bx - 0.012 * sin(uTime * 2.0 + n * 2.0)) * 1.076, uv.y - by);
        float raio = 0.009 + 0.012 * fract(n * 0.731);
        float dist = length(d);
        float anel = 1.0 - smoothstep(0.0, 0.0045, abs(dist - raio));
        float brilho = 1.0 - smoothstep(0.0, raio * 0.45, length(d - vec2(-raio, -raio) * 0.35));
        bolhas += (anel * 0.55 + brilho * 0.7) * smoothstep(0.02, 0.06, by - base);
    }
    c = mix(c, vec3(1.0), clamp(bolhas, 0.0, 1.0) * 0.55);

    // linha clara da superfície
    float linha = 1.0 - smoothstep(0.0, 0.013, uv.y - frente);
    c = mix(c, cor * 0.35 + 0.65, linha * pontas * 0.90);

    // dourado cheio: faixa de brilho atravessando
    float faixa = uv.x + uv.y * 0.55 - fract(uTime * 0.42) * 2.6 + 0.4;
    c += vec3(1.0, 0.95, 0.70) * uOuro * 0.50 * exp(-faixa * faixa * 90.0);

    vec3 costas = mix(cor, vec3(1.0), 0.42);
    vec3 fim = mix(costas, c, f);
    float a = max(f, t * 0.70) * molde.a;
    gl_FragColor = vec4(clamp(fim, 0.0, 1.0) * a, a);
}
