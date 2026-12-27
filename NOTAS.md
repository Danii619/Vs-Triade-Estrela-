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
- Modernão Sabadão (pausado): bar na feira, rap meio modão, João começa e Danii responde, batida de mesa, ~93 BPM. Falta o Danii renderizar as vozes; chart só depois de aprovar.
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
- Saideira (Danii x João, 98 BPM, pop rock sertanejo com banda gravada), One More Thing (Danii x Kin, refeita do zero, 94 BPM, C maior), Little Flag (Danii x Kin, antes se chamava Bricks).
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
- Loading: a barra segue o carregamento de verdade. Creditos: links "error" abriam pagina invalida. Falta o icone `soul`.
- `data/<musica>/metadata.json`: nota de dificuldade e previa no freeplay.

## Decisao do Danii (27/12/2026)
- A semana vai ser refeita: so 4 musicas, o tutorial e 3 na festa. Falta ele dizer quais 3. Por enquanto a fest.json segue com as 6.
