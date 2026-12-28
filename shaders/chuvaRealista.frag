#pragma header

// Chuva realista do Rain Check: fios de chuva em varias distancias e gotas grandes e transparentes na lente.
uniform float iTime;
uniform float uForca;
uniform float uGotas;
uniform float uClarao;

const float ASP = 1.7777778;
const float VISIVEL = 0.66;   // o quanto as gotas aparecem (0 a 1)

float h1(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float ruido(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

// uma camada de fios. esc = colunas na altura da tela, alt = quantos fios cabem na vertical
float fios(vec2 p, float esc, float alt, float vel, float larg, float dens, float sem) {
    p.x += p.y * 0.13 + sin(iTime * 0.35 + sem) * 0.01 * p.y;
    float cx = p.x * esc;
    float col = floor(cx);
    float hc = h1(col + sem * 31.0);
    float cy = p.y * alt - iTime * vel * (0.85 + 0.3 * hc) + hc * 53.0;
    float lin = floor(cy);
    float r = h2(vec2(col + sem * 7.0, lin));
    float on = step(r, dens);
    float x = fract(cx) - 0.5 - (h2(vec2(lin, col + sem)) - 0.5) * 0.6;
    float y = fract(cy);
    float comp = 0.35 + 0.5 * h2(vec2(lin + 3.0, col));
    float corpo = smoothstep(0.0, comp * 0.8, y) * (1.0 - smoothstep(comp * 0.9, comp, y));
    return on * corpo * (1.0 - smoothstep(0.0, larg, abs(x))) * (0.5 + 0.5 * r / max(dens, 0.01));
}

// altura de uma gota (0 fora, 1 no meio), com a borda meio torta
float gota(vec2 d, float r, float sem) {
    float a = atan(d.y, d.x + 0.00001);
    float t = r * (1.0 + 0.10 * sin(a * 2.0 + sem * 40.0) + 0.06 * sin(a * 3.0 + sem * 90.0));
    float k = 1.0 - dot(d, d) / (t * t);
    return sqrt(max(k, 0.0));
}

// gotas paradas: x,y = de onde refrata, z = altura
vec3 paradas(vec2 p, float n, float rmin, float rmax, float lim, float sem) {
    vec3 o = vec3(0.0);
    vec2 id = floor(p * n);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 c = id + vec2(float(i), float(j));
            float r0 = h2(c + sem);
            float fase = iTime * (0.10 + 0.10 * h2(c + sem + 5.0)) + r0 * 9.0;
            float ciclo = floor(fase);
            float vida = fract(fase);
            float r1 = h2(c + ciclo * 1.7 + sem);
            if (r1 < lim) {
                vec2 pos = (c + 0.2 + 0.6 * vec2(h2(c + ciclo + 11.0 + sem), h2(c + ciclo + 23.0 + sem))) / n;
                float raio = mix(rmin, rmax, r1 / max(lim, 0.01) * h2(c + 41.0 + sem));
                raio *= smoothstep(0.0, 0.03, vida) * (1.0 - smoothstep(0.75, 1.0, vida)) * smoothstep(0.0, 0.25, lim - r1 + 0.08);
                if (raio > 0.001) {
                    vec2 d = p - pos;
                    d.y *= 0.86;
                    float h = gota(d, raio, r1);
                    if (h > o.z) o = vec3(d / raio, h);
                }
            }
        }
    }
    return o;
}

// gotas que escorrem: para, junta agua, desce de uma vez, e deixam rastro
vec3 correndo(vec2 p, float n, float lim, float sem) {
    vec3 o = vec3(0.0);
    float cx = p.x * n;
    for (int i = -1; i <= 1; i++) {
        float col = floor(cx) + float(i);
        float r0 = h1(col + sem * 13.0);
        float tt = iTime * (0.16 + 0.12 * h1(col + 7.0 + sem)) + r0 * 7.0;
        float ciclo = floor(tt);
        float v = fract(tt);
        float s = h2(vec2(col + sem, ciclo));
        if (s < lim) {
            float passo = v * 5.0;
            float desce = (floor(passo) + smoothstep(0.45, 1.0, fract(passo))) / 5.0;
            float y0 = -0.14 + 0.35 * h2(vec2(ciclo, col + 3.0));
            float yy = y0 + desce * (1.35 - y0);
            float base = (col + 0.5 + 0.5 * (h2(vec2(col, ciclo + 9.0)) - 0.5)) / n;
            float xg = base + 0.014 * sin(yy * 11.0 + s * 30.0) + 0.006 * sin(yy * 27.0 + s * 9.0);
            float raio = 0.032 + 0.024 * h2(vec2(ciclo + 2.0, col));
            raio *= smoothstep(0.0, 0.05, v);
            vec2 d = p - vec2(xg, yy);
            d.y *= d.y < 0.0 ? 0.62 : 0.92;
            float h = gota(d, raio, s);
            if (h > o.z) o = vec3(d / raio, h);
            // rastro: filete e gotinhas que sobram
            float xr = base + 0.014 * sin(p.y * 11.0 + s * 30.0) + 0.006 * sin(p.y * 27.0 + s * 9.0);
            float acima = yy - p.y;
            if (acima > 0.0 && p.y > y0) {
                float some = 1.0 - smoothstep(0.05, 0.60, acima);
                float cel = floor(p.y * 20.0);
                float rg = raio * (0.16 + 0.26 * h2(vec2(cel, col + ciclo))) * some;
                vec2 e = vec2(p.x - xr - (h2(vec2(cel + 4.0, col)) - 0.5) * raio * 0.8, p.y - (cel + 0.5) / 20.0);
                float hg = rg > 0.001 ? gota(e, rg, s) : 0.0;
                if (hg > o.z) o = vec3(e / rg, hg);
                float w = raio * 0.40 * (1.0 - smoothstep(0.0, 0.26, acima));
                if (w > 0.001) {
                    float dx = (p.x - xr) / w;
                    float hf = sqrt(max(1.0 - dx * dx, 0.0)) * 0.5;
                    if (hf > o.z) o = vec3(dx * 0.7, 0.0, hf);
                }
            }
        }
    }
    return o;
}

vec3 tela(vec2 uv) { return texture2D(bitmap, clamp(uv, vec2(0.001), vec2(0.999))).rgb; }

vec3 borrado(vec2 uv, float r) {
    vec2 k = vec2(r / ASP, r);
    return (tela(uv) * 2.0 + tela(uv + k * vec2(1.0, 0.3)) + tela(uv + k * vec2(-0.3, 1.0)) + tela(uv + k * vec2(-1.0, -0.3)) + tela(uv + k * vec2(0.3, -1.0))
        + tela(uv + k * vec2(0.6, 0.8) * 0.6) + tela(uv - k * vec2(0.6, 0.8) * 0.6)) / 8.0;
}

void main() {
    vec2 uv = openfl_TextureCoordv;
    vec4 orig = texture2D(bitmap, uv);
    vec2 p = vec2(uv.x * ASP, uv.y);
    vec3 cor = orig.rgb;

    if (uForca > 0.001) {
        vec3 bg = borrado(uv, 0.030);
        float lum = dot(bg, vec3(0.30, 0.59, 0.11));
        // nevoa fina de agua ao longe, passando em ondas
        float nev = ruido(vec2(p.x * 2.2 + iTime * 0.5, p.y * 1.4 - iTime * 1.6)) * 0.6 + ruido(vec2(p.x * 6.0 + iTime, p.y * 2.0 - iTime * 4.0)) * 0.4;
        cor = mix(cor, bg * 0.75 + vec3(0.17, 0.20, 0.25), uForca * (0.06 + 0.20 * nev));
        float d = 0.10 + 0.55 * uForca;
        float longe = fios(p, 95.0, 5.5, 9.0, 0.30, d, 1.0) * 0.55 + fios(p, 64.0, 3.8, 8.0, 0.24, d, 2.0) * 0.75;
        float meio = fios(p, 34.0, 2.3, 6.4, 0.115, d * 0.75, 3.0);
        float perto = fios(p, 11.0, 1.15, 4.6, 0.085, d * 0.42, 4.0);
        // o fio nao tem cor propria: ele pega a luz do que esta atras
        vec3 luz = bg * 1.15 + vec3(0.40, 0.45, 0.52) * (0.55 + lum);
        float a = clamp(longe * 0.55 + meio * 0.80 + perto * 0.42, 0.0, 0.85) * (0.45 + 0.55 * uForca);
        cor = mix(cor, max(cor, luz), a);
        cor += luz * a * 0.34 + vec3(0.8, 0.9, 1.0) * uClarao * (longe + meio) * 0.35;
    }

    if (uGotas > 0.001) {
        vec3 g = paradas(p, 3.4, 0.024, 0.100, uGotas * 0.60, 3.0);
        vec3 m = paradas(p + 0.37, 7.5, 0.007, 0.026, uGotas * 0.42, 8.0);
        if (m.z > g.z) g = m;
        vec3 c = correndo(p, 4.2, uGotas * 0.62, 2.0);
        if (c.z > g.z) g = c;
        if (g.z > 0.0) {
            // agua quase transparente: entorta de leve o que esta atras, mais perto da borda
            vec2 n = g.xy;
            float borda = 1.0 - g.z;
            vec2 desvio = -n * (0.012 + 0.075 * borda);
            vec3 ref = borrado(uv + vec2(desvio.x / ASP, desvio.y), 0.003);
            ref *= 1.05 - 0.30 * pow(borda, 3.0);
            ref *= 0.94 + 0.12 * smoothstep(-0.6, 0.9, n.y);
            ref += vec3(0.95, 0.98, 1.0) * smoothstep(0.24, 0.04, length((n - vec2(-0.36, -0.46)) * vec2(1.0, 1.5))) * 0.26;
            ref += vec3(0.80, 0.86, 1.0) * smoothstep(0.55, 0.95, n.y) * borda * 0.14;
            cor = mix(cor, ref, smoothstep(0.0, 0.32, g.z) * VISIVEL);
        }
    }
    gl_FragColor = vec4(cor, orig.a);
}
