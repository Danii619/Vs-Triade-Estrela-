# Notas do mod (passagem de um chat pro outro) - 26/12/2026

Engine: P-Slice (fork do Psych 1.0). Danii = BF, Kin = Dad, irmãos.

## Já está na main (aprovado)
- Diálogos com visual novo: nomes na esquerda, New Super Mario Font Galaxy, caixa da June creme com luzinhas.
- Star Power (scripts/starpower.lua): cabeça do Danii enchendo de líquido (roxo 4C00A3 -> dourado) numa peça torta no canto, shader de raios de sol, quadradinhos amarelos, setas sempre cinzas. No tutorial liga sozinho depois do rebobinar.
- Tutorial Danii Mix (Danii vs Jade): música, chart e entrada na semana fest.
- Two Left Feet (Danii vs Kin, 128 BPM): chart e áudio novos. Agora em weeks/extras.json (só freeplay).

## Ainda não testado no jogo
- Última versão do Star Power (só simulada) e o conjunto todo depois de juntar na main.

## Pendente
- Tela de título: o Danii vai mandar o rabisco. Aproveitar pra mover images/intro/introText.txt para data/introText.txt.
- Modernão Sabadão virou Saideira e depois Last Drink (ver embaixo).
- Voz do João em .dwp (v3) sem confirmação.
- Sprites novos das caixas de diálogo.

## Preferências
- Conversa em português informal e curta. Não gerar nada quando ele disser pra não gerar.
- Não reduzir qualidade de áudio sem perguntar.
- Telas: nada com cara de Mario (a fonte Mario fica só nas caixas de diálogo).

## Game over (aprovado em 26/12/2026)
- `scripts/gameover.lua` troca os sons do game over em todas as músicas do mod (vale por cima do `gameOverLoop` do chart).
- `sounds/fnf_loss_sfx-danii.ogg`: morte, com o João gritando "DANIIYEL!" ao longe e o Kin "Danii?" perto (3,75 s).
- `music/gameOver-danii.ogg`: loop de 40 s, 96 BPM, Dó menor, sem voz. `music/gameOverEnd-danii.ogg`: tentar de novo.
- `newdaniidies` e `Danii-Dies` seguram o último quadro do `firstDeath` até 3,75 s, pra música não entrar em cima dos gritos. Se trocar a duração da morte, ajustar os `indices`.
- Música sem `gameOverChar` usa `newdaniidies` em vez do BF.
- Instrumentos: FluidR3 GM (Frank Wen, licença MIT).
- Testado só em simulação, falta testar no jogo.

## Correções da noite de 26/12/2026 (branch correcoes-noite, falta testar no jogo)
- Cenários JunePartyNew1 e 2: tinham um erro em todo quadro (camFollowPos não existe). Linha removida, o visual fica igual.
- 2hot: a morte falsa nunca era criada, agora é (conferir a posição). rebobinar.lua desligado: cada clique dava erro.
- Star Mess: inst.ogg virou Inst.ogg (não abria no Android) e 4 notas repetidas saíram; 2hot tinha 1.
- Two Left Feet: faltava o "-hard" no nome do chart.
- introtriade.lua mexia nos diálogos das outras músicas; diálogos sem arquivo não são mais chamados.
- pack.json, pasta JuneParty com maiúscula errada, créditos do tutorial.
- Faltam os arquivos de diálogo: apresentacao2/3/4, kin, danii-happy-dialogue, agradecimento-dialogue.

## Músicas novas (26/12/2026, só freeplay em weeks/extras.json, Easy/Normal/Hard)
- One More Thing (Danii x Kin, refeita do zero, 94 BPM, C maior), Little Flag (Danii x Kin, antes se chamava Bricks).
- Relogio Parado, Cafe das Tres e Quase Manha: Kin x voz de dentro. Game over delas é o `KinDorme` (usa a folha do NewKin), sem os gritos.
- `data/<musica>/clima.lua`: luz, escurecimento e zoom por parte. Também na Two Left Feet.
- `JoaoProvisorio`: João recortado do `partners`, com bocas novas e balcão. Trocar quando o Danii desenhar.
- Star Power só carrega quando o jogador é o Danii.
- `NewDanii.png` tinha 8246 px de largura (passa do limite de muita placa de vídeo). Reorganizada pra 6290, mesmos quadros. Folhas novas: manter abaixo de 8192, melhor 4096 no celular.
- Instrumentos: Virtuosity Drums, Karoryfer (Growlybass, Emilyguitar, Shinyguitar) CC0; Splendid Grand Piano domínio público; jRhodes3c; MuseScore General (MIT).
- Testado só em simulação.

## Semana e telas (27/12/2026, branch correcoes-noite, falta testar no jogo)
- Semana Fest Day: mesma ordem, agora com Easy e Normal (tirados do Hard). Two Left Feet e One More Thing seguem so no freeplay.
- Dialogos: a mesma conversa tocava na tutorialdanii e na gohigh. Agora um arquivo so, `scripts/dialogo.lua`, so no modo historia e sem repetir no retry: casa > tutorial > saida; carro1 e carro2 > gohigh > estrada e chegada; starmess > final. Sons porta, motor e carro_saindo nao existem (pulados).
- Menu da historia: `menu_fest.png` + `menucharacters/danii_fest` (o danii_menu e a hand do Danii, animados).
- Resultado: `registry/players/bf.json` troca o BF pelo Danii no fim da semana (`images/resultScreen/results-danii`). No freeplay continua o BF. Refazer com os sprites novos.
- Stickers: o pacote se chamava "alt" e o script pede "all"; faltava o jade.png (feito com o icone dela).
- Loading: a barra segue o carregamento de verdade. Creditos: links "error" abriam pagina invalida.
- `data/<musica>/metadata.json`: nota de dificuldade e previa no freeplay.

## Decisao do Danii (27/12/2026)
- A semana vai ser refeita: so 4 musicas, o tutorial e 3 na festa. Falta ele dizer quais 3. Por enquanto a fest.json segue com as 6.

## Visual novo do jogo (27/12/2026, falta testar no jogo de verdade)
- Notas: `images/noteSkins/NOTE_assets` + `scripts/notas.lua` (cores por seta, luz andando no vidro, pulso de gelatina). So age com a skin "Default".
- Barra: `scripts/minhaBarra.lua`. Pulso bem leve e raro. No Star Power cada lado doura puxando pra cor do icone dele (`minhaBarraOuro_danii/kin/bf/joao`; a Jade usa a do bf).
- Maquina de poker: `scripts/julgamento.lua` + `images/julgamento`. Letras girando, combo, SCORE, MISS e porcentagem. So cinza e branco; dourada no Star Power. Os popups e o texto de score da engine ficam desligados.
- Star Power: luz do sol desenhada so no fundo (`starpower/luz_faixas`), lasquinhas, texto `STARPOWERtext.png` (roxo do Danii, a estrela do olho no lugar do O). O shader de raios realistas saiu.
- Respingo do Sick: lascas angulares em `images/noteSplashes/noteSplashes` (troca o padrao da engine). Pega a cor da seta e doura no Star Power.
- Tocando Agora: `scripts/songCredit.lua` usa `images/tocandoAgora/<pasta da musica>.png` com o disco girando. Musica nova sem placa cai na caixinha com texto.
- Camera: `scripts/camera.lua` limita a vista pra nao aparecer borda.
- Last Drink (106 BPM desde 29/12, Re menor) no lugar da Saideira. A GF dela e `partners-jade`: a Jade recortada do `partners`, porque o Joao e o oponente.

## Cuidados com a engine (P-Slice 3.4.2)
- `addAnimation` NAO funciona em folha de quadros aberta com `loadGraphic(tag, img, w, h)`: ela chama `addByIndices` sem prefixo, a animacao nao e criada e pode dar erro. Usar `setProperty(tag .. '.animation.frameIndex', n)`.
- `runHaxeCode` le o codigo de novo toda vez. Pra algo que roda todo quadro, criar a funcao uma vez e chamar com `runHaxeFunction`.
- Pra por algo atras das notas e dos icones: `setObjectOrder(tag, getObjectOrder('uiGroup'))`.

## Falta o Danii decidir
- GF da Two Left Feet: o chart usa a GF normal; as outras da festa usam `partners`.
- Quais 3 musicas da festa ficam na semana.

## Rain Check (28/12/2026)
- Rain Check (122 BPM, Do menor, fusao Garcello + Ugh, autoral) entrou na semana no lugar da Junkyard. A Junkyard saiu do mod (ta no historico do git, commit 25587a6).
- Vozes: render do Danii num arquivo so (`Voices.ogg`), so volume, sem efeito. O trovao ja vem no instrumental.
- `data/rain-check/chuva.lua`: a chuva cresce com a musica e o clarao vem na batida 124. Sem a animacao `rain-intro` (o Danii nao quis).

## 28/12/2026 (fim do dia)
- Tutorial Danii Mix: o BF agora e `car-danii`, velocidade 2 nas tres dificuldades. Saiu o evento "Change Scroll Speed" (1.25x), senao a velocidade ia pra 2.5 no fim. O `car-danii` nao tem animacao de erro nem de "Hey!".
- Rain Check: chuva por shader (`shaders/chuvaRealista.frag`), com gotas grandes e fracas na tela durante o Star Power. Sem shaders, usa os desenhos de `images/chuva/`. Falta testar no jogo.
- Tutorial, montagem nova (`stages/Danii House.lua`): Danii encostado no carro, os dois com os pes na mesma linha e altura 1,71 / 1,62. O fundo anda junto com a camera (scroll 1), senao o Danii descola do carro.
- Tutorial, camera: comeca aberta (0.86), fecha em 1.05 e anda ate quem canta (`onMoveCamera`). No Star Power recua so 0.15 pra nao mostrar a borda do fundo.
- `data/tutorialdanii/contagem.lua`: pulinhos e escurecida no "1, 2, 3, Vai!" (72,0s a 74,4s).
- Icone da Jade 18% menor. Falta testar tudo isso no jogo.

## Semanas (decisao do Danii, 28/12/2026) - vale por cima do que ta escrito antes
- Fest Day: TutorialDanii, Two Left Feet, Rain Check, Last Drink, Little Flag, One More Thing.
- Late Night (`weeks/latenight.json`): Stopped Clock (era Relogio Parado), 3 AM Coffee (era Cafe das Tres), Almost Morning (era Quase Manha). So aparece depois de zerar a Fest Day no modo historia (sem botplay nem practice). Nome da semana ainda provisorio.
- Extras (so freeplay): StarMess, 2Hot-Danii (GoHigh e DaniiBattle sairam em 29/12, com os creditos do Dislamp e do Soultlezz).
- `weeks/weekList.txt` da a ordem. Dialogos: carro1, carro2, estrada e chegada agora abrem a Two Left Feet; o final fecha a One More Thing.
- `stages/Danii House.lua`: com o Kin de jogador, os dois Kins ficam do mesmo tamanho e dentro da tela.

## Late Night punk e Overthinking (28/12/2026, falta testar no jogo)
- As 3 musicas do Kin foram refeitas em punk: Stopped Clock 108 BPM, 3 AM Coffee 160, Almost Morning 176. Charts novos nas 3 dificuldades.
- Historia: na June Party o Kin canta com a voz do Garcello, que ele copiou. Em casa canta com a dele (voz do dublador, tirada dos videos); a voz de dentro segue com a do Garcello e some no fim da Almost Morning.
- PENDENTE: confirmar com o dublador que ele topa virar chromatic, antes de publicar.
- `scripts/barulho.lua`: o "Star Power" do Kin. A barra enche com a voz de dentro e com erros, esvazia com acertos. Na parte pesada comeca o Overthinking (notas falsas que nao se aperta); quem aguenta ganha o silencio. Ajustes por musica na tabela MUSICAS.

## Layout do Kin (Late Night)

- **Barra** (`scripts/minhaBarra.lua`): com o Kin de jogador aparece um ícone só, no meio do encontro. O lado esquerdo é o barulho (`images/barulho/barra.png`, 3 desenhos de 750x117). A cor do lado direito vem do `healthbar_colors` do personagem.
- **Relógio** (`scripts/relogio.lua`): fica no lugar da barra de tempo. Mesma máquina do SICK (janelinhas e números que giram). Stopped Clock 1:00 a 2:59, 3 AM Coffee 3:00 a 4:29, Almost Morning 4:30 a 6:00. Pira no Overthinking.
- **Overthinking** (`scripts/barulho.lua`): só tinta e rabisco. Casa em preto e roxo (`casa1/2.png`, mesmo tamanho e lugar do fundo da casa), riscos fechando os cantos, texto riscado à mão e nota falsa cinza rabiscada. Sem pensamentos e sem nada de papel.
- Ícone: `images/icons/icon-kin.png`, 300x150, dois quadros de 150x150 (normal e perdendo).
- **Cabeça do Kin** (`cabeca.png` 28 alturas de água x 8 quadros, `cabeca_estranha.png` 24 quadros, 200x200 cada): enche de água como se afogasse; a cara estranha pisca antes de lotar e fica no Overthinking. Desenhos do Danii.
- Placa do Kin (`placa.png`, `placa_over.png`): a mesma do Star Power, linha roxa que fica vermelha no Overthinking.
- **Voz do Kin v3**: T, K e D tirados da fala do dublador antes das vogais; Garcello (voz de dentro) mais alto. Charts iguais.

## Last Drink no bar (branch last-drink)

- Danii do bar (`characters/DaniiBar.json`, atlas `images/characters/DaniiBar.png`): sprite do Danii, com o guaraná simulado em cima do rosa. Poses: idle, singX e `brinde`.
- João do bar (`characters/JoaoBar.json`): sprite do Danii com o mesmo guaraná, nos quadros originais (sem deformar).
- `data/last-drink/brinde.lua`: quando o Star Power liga os dois esticam o copo e brindam. Cenário `LastDrinkBar`, com a mesa de frente (`mesa.png`), no estilo da mureta do cenário. Kin e Jade na mesa são provisórios (`LUGARES` no lua do cenário).

## Créditos do fim

- `data/one-more-thing/creditos.lua`: tela de créditos por equipe, só no modo história, depois do diálogo final da One More Thing. Não aparece no Freeplay. O `scripts/dialogo.lua` avisa com `setVar('dialogoFim', 1)`.
- Música: `sounds/creditos.ogg` ("One More Lap", lofi feliz original em loop, 102 BPM).
- Imagens em `images/creditos/` e lista em `data/creditos_tela.lua`, geradas do `data/credits.txt`. Mudou a lista: tem que gerar de novo. O botão CRÉDITOS do menu continua a lista normal da engine.

## Last Drink: musica nova e Jade (29/12/2026, branch last-drink, so testado em simulacao)
- 106 BPM, banda nova. Danii: render dele de 30/12 (Last Drink Danii.flm), so volume. Joao sem eco e sem dobra. Charts refeitos do zero em 30/12: a seta acompanha a melodia, 18 seguradas, Hard 240 / Normal 159 / Easy 85; camera no meio nas partes em que os dois se revezam rapido (evento Camera Follow Pos).
- `images/characters/JadeBar`: os 9 desenhos do Danii (GIF dele de 30/12, com a pinta no rosto), 11 fps com o mesmo tranco de 25% do Danii. `idle` (5 quadros) e `star` (4, mao no rosto, fica o Star Power inteiro), uma vez por batida, quadro 0 = copo na mesa. O dela e quentao (roxo), os outros tomam guarana. Posicao no `JADE` do `stages/LastDrinkBar.lua`. Falta o Kin.
- Camadas: `getObjectOrder('dadGroup')` direto no `setObjectOrder` deixa o sprite NA FRENTE do oponente, porque tirar da lista puxa os outros. Usar a funcao `logoAtras(tag, alvo)`. Corrigido em 30/12 em todos os `clima.lua`, no `barulho.lua` (casa e redemoinho) e no `starpower.lua` (luz). Ordem conferida simulando a lista da engine, falta ver no jogo.
- Camera na vez do Danii (x 1000, abre pro lado da Jade): aprovada em 30/12.
- Brinde: o Danii tem duas versoes, `brinde` e `brindeCanta` (boca aberta, desenho dele de 30/12). O `brinde.lua` abre a boca quando ele acerta nota e fecha na pausa. Falta gravar com o Kin.

## Last Drink: cenario vivo (30/12, ainda nao subiu)
Bandeirinhas, balao verde, confete parado (Danii nao gostou dele voando), 4 varais que acendem na batida 136 e tremor de 4 px na mesa (stages/LastDrinkBar.lua). corredor.png sem as bandeirinhas (original no historico do git). Sem por do sol.
Lampadas sao as facetadas do Claude (Danii preferiu essas). Ele vai desenhar pessoas paradas e o atendente; sem cachorro e sem gente andando.

## Last Drink: Kin no bar (30/12, ainda nao subiu)
images/characters/KinBar.png/.xml: desenhos 1-5 = idle, 6-9 = star. KIN = {x 256, y 155} em stages/LastDrinkBar.lua (substitui o Kin provisorio). Video completo com os quatro enviado; falta o Danii aprovar pra subir.
Sem GF nessa musica (hide_girlfriend no stage, gfVersion vazio). Icone cansado do Joao: no jogo aparece com a vida do jogador acima de 80%; o simulador que nao mostrava. Aprovado e no GitHub (30/12).
- Last Drink tem game over proprio: `characters/DaniiBarMorte.json` (16 fps; `firstDeath` com 60 quadros = 3,75 s dos gritos; `deathLoop` com 20 = 2 batidas de 96 BPM).

## Back Seat e os 3 blocos (31/12/2026, branch back-seat, falta testar no jogo)
- Semanas: Early Morning (`weeks/morning.json`: TutorialDanii, Back Seat), Fest Day (Two Left Feet, Rain Check, Last Drink, Little Flag, One More Thing) e Late Night. Early Morning e Fest Day ja abrem liberadas; a Late Night segue pedindo a Fest Day.
- Back Seat (124 BPM, Sol maior, 1:43): Danii x Joao, Jade e Kin dentro da Meriva. Voz do Danii ainda provisoria (ele vai renderizar do FLM) e sprites provisorios (os da Last Drink).
- `stages/Meriva.lua`: camadas em `images/Meriva` (1920x1080), paisagem andando em perspectiva, volante e retrovisor. `data/back-seat/carro.lua`: quem canta (lista VOZES), camera, cor da barra e a bronca da Jade em 1:13. As notas dos oponentes sao "No Animation": quem mexe os tres e a lista VOZES, em ms.
- A gravacao da Jade (bronca) ja vem dentro do `Voices-Opponent.ogg`.
- `scripts/minhaBarra.lua`: `setVar('barraOponente', 'joao'|'jade'|'kin'|'trio')` troca a cor e o icone do lado esquerdo. Sem essa variavel nada muda.
- `scripts/julgamento.lua`: tabela TAMANHO encolhe o placar por musica (Back Seat 0.68). `scripts/starpower.lua`: `setVar('cortaStarPower', 1)` apaga o Star Power na hora.
- Dialogos: carro1 e carro2 antes da Back Seat, chegada depois dela. A secao 'estrada' nao toca mais: virou a bronca no meio da musica. Secao nova 'bar' antes da Last Drink (sem audio, falas pra aprovar/gravar).
- Last Drink: voz do Joao refeita, a boca fechava tempo demais nas notas rapidas (91 notas com buraco, agora 0).

## Dialogos com caixa nova (31/12/2026, falta testar no jogo)
- `images/dialogo`: `caixa_<quem>`, `nome_<quem>`, `seta_<quem>` (danii, kin, joao, jade) e `lugar_<casa|carro|june|varanda>` (silhueta branca, pintada na cor de quem fala). O fundo escurece na conversa. O Danii quer minimalista: uma silhueta so por lugar.
- Retratos novos: 1080x1920, um GIF com 6 quadros por expressao. Joao pronto (serio, indignado, zoando). Na fala: `exp = "zoando"`. Lista em EXPRESSOES, em `scripts/dialogo.lua`. Faltam Danii, Jade e Kin (o Kin nunca teve retrato).

## Star Power improviso (aprovado em 31/12/2026, falta testar no jogo)
- O Danii quer que o Star Power mude a experiencia, nao que ajude o jogador. `scripts/improviso.lua`: com ele ligado, apertar seta sem nota faz o Danii cantar no tom do acorde (`sounds/improviso/danii_<midi>.ogg`). Sem ponto, vida ou erro.
- Liga sempre sozinho (ele nao quer botao). Nas musicas com improviso, se encher na vez do Danii, espera a vez do oponente (no maximo 32 batidas), pra sobrar espaco pra improvisar. Pra por numa musica nova: acordes dela na tabela MUSICAS.
- Vale em todas as musicas em que o jogador e o Danii, menos a 2hot (sem acordes ainda: la liga sozinho). StarMess toca com `tom = 1.0157` porque a gravacao e 27 centesimos mais alta.
- Ritmo: a voz encaixa na semicolcheia (IMA = 45 ms) e sai no maximo uma nota por semicolcheia.
- Tutorial: enche no rebobinar, a tela escurece e uma plaquinha mostra as setas com CANTA LIVRE (`images/starpower/tutorial.png`, 4 quadros de 480x232, um por batida), liga sozinho em 50,25 s. Letreiro grande, FREESTYLE! e botao foram reprovados.

## Arrumacao (31/12/2026)
- README.md e leiame.txt refeitos (P-Slice 3.4.2, as 3 semanas). Musica nova ou trocada: atualizar os dois.
- Creditos: Olevi01 virou DUBLA SOZINHO (LEVI); Jade e Joao agora tambem "nas musicas". Cartas de `images/creditos` geradas de novo.
- Sons da secao 'saida': `sounds/porta.ogg`, `motor.ogg`, `carro_saindo.ogg`. Do pacote Car Sound Effects do GGBotNet, CC0 (https://ggbot.itch.io/psx-style-cars), so com volume e fade ajustados. CC0 nao exige credito.
- Saiu o que nada usava: `songs/StarMess.ogg`, `songs/Voices.ogg`, `images/NewKin.png` (a certa e a de `images/characters`) e os `images/star*.png` do medidor antigo.
- Falta pro mod ficar pronto: teste no jogo, cena e voz do Danii da Back Seat, retratos (Danii, Jade, Kin), sprites novos de Danii e Kin, banners, tela de titulo e as falas sem audio do `data/falas.lua`.
