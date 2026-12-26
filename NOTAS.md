# Notas do mod (passagem de um chat pro outro) - 26/12/2026

Engine: P-Slice (fork do Psych 1.0). Danii = BF, Kin = Dad, irmãos.

## Já está na main (aprovado)
- Diálogos com visual novo: nomes na esquerda, New Super Mario Font Galaxy, caixa da June creme com luzinhas.
- Star Power (scripts/starpower.lua): cabeça do Danii enchendo de líquido (roxo 4C00A3 -> dourado) numa peça torta no canto, shader de raios de sol, quadradinhos amarelos, setas sempre cinzas. No tutorial liga sozinho depois do rebobinar.
- Tutorial Danii Mix (Danii vs Jade): música, chart e entrada na semana fest.
- Two Left Feet (Danii vs Kin, 128 BPM): chart e áudio novos. Ainda não está na semana.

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
