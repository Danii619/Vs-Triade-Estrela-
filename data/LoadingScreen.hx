var bg:FlxSprite;
var text:FlxText;
var loadingBarBg:FlxSprite;
var loadingBar:FlxSprite;
var vinil:FlxSprite;

// Configurações de tamanho da barra
var barWidth:Int = 800;
var barHeight:Int = 16;
var barX:Float = 0;
var barY:Float = 650;

function onCreate() {
    // 1. Imagem de fundo
    bg = new FlxSprite().loadGraphic(Paths.image('loading/loading_bg'));
    bg.screenCenter();
    add(bg);

    // Centraliza a barra horizontalmente
    barX = (FlxG.width - barWidth) / 2;

    // 2. Fundo da Barra (Borda Preta fina para dar destaque)
    loadingBarBg = new FlxSprite(barX - 3, barY - 3).makeGraphic(barWidth + 6, barHeight + 6, 0xFF000000);
    add(loadingBarBg);

    // 3. Barra de Carregamento Ativa (Branca: 0xFFFFFFFF)
    loadingBar = new FlxSprite(barX, barY).makeGraphic(barWidth, barHeight, 0xFFFFFFFF);
    loadingBar.scale.x = 0; 
    loadingBar.origin.x = 0; 
    add(loadingBar);

    // 4. Imagem do Vinil (Aumentado para 90x90)
    vinil = new FlxSprite().loadGraphic(Paths.image('loading/vinil'));
    vinil.setGraphicSize(90, 90);
    vinil.updateHitbox();
    vinil.antialiasing = true; // Mantém as bordas do vinil lisinhas ao girar
    
    // Posiciona o vinil centralizado verticalmente na barra
    vinil.x = barX - (vinil.width / 2);
    vinil.y = barY + (barHeight / 2) - (vinil.height / 2);
    add(vinil);

    // 5. Texto de Carregamento
    text = new FlxText(0, barY - 60, FlxG.width, "CARREGANDO...", 28); // Subiu um pouco o texto por causa do vinil maior
    text.setFormat(Paths.font("vcr.ttf"), 28, 0xFFFFFFFF, "center");
    add(text);
}

function onUpdate(elapsed:Float) {
    // Gira o vinil continuamente
    if (vinil != null) {
        vinil.angle += 200 * elapsed;
    }

    // Enche a barra suavemente até 95%
    if (loadingBar != null && loadingBar.scale.x < 0.95) {
        loadingBar.scale.x += 0.4 * elapsed; 
        
        // Segue a ponta da barra branca em tempo real
        vinil.x = barX + (barWidth * loadingBar.scale.x) - (vinil.width / 2);
    }
}

function onSongStart() {
    // Completa a barra e move o vinil para o final quando o jogo inicia
    loadingBar.scale.x = 1;
    vinil.x = barX + barWidth - (vinil.width / 2);
}
