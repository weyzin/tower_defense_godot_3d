# Grid Garden Defense

Protótipo 2D tower defense para Godot 4.x, inspirado em Plants vs Zombies.

## Como executar

1. Abra o Godot 4.x.
2. Clique em **Importar**.
3. Selecione o arquivo `project.godot` desta pasta.
4. Abra o projeto e pressione **F5** para rodar.

O jogo usa apenas GDScript, cenas Godot e placeholders geométricos. Nao ha plugins nem assets pagos.

## Controles

- Clique em **Nave Laser** ou **Nave Escudo** para escolher o defensor.
- Clique em uma celula livre do campo para posicionar o defensor.
- A nave laser dispara automaticamente contra inimigos na mesma linha.
- A nave escudo nao atira; ela bloqueia inimigos com mais vida.
- Sobreviva a todas as 5 ondas para vencer.

## Estrutura

- `project.godot`: configuracao do projeto e cena inicial.
- `scenes/Main.tscn`: cena principal do jogo.
- `scenes/GridCell.tscn`: celula clicavel do grid.
- `scenes/Defender.tscn`: defensor basico.
- `scenes/TankDefender.tscn`: defensor tanque.
- `scenes/Enemy.tscn`: inimigo basico.
- `scenes/FastEnemy.tscn`: inimigo rapido.
- `scenes/Projectile.tscn`: projetil do defensor basico.
- `scenes/UI.tscn`: interface do jogo.
- `scenes/WaveManager.tscn`: gerenciador de ondas.
- `assets/sprites/`: sprites PNG locais para fundo espacial, tiles, naves, ETs, projetil e icones.
- `tools/generate_assets.ps1`: gerador dos sprites atuais, util para recriar ou ajustar a arte.
- `scripts/Balance.gd`: constantes de balanceamento.
- `scripts/Game.gd`: fluxo principal, grid, recursos, vitoria e derrota.
- `scripts/WaveManager.gd`: sequencia das ondas.

## Implementado

- Grid fixo de 5 linhas por 9 colunas.
- Energia inicial de 100 e ganho automatico periodico.
- Defensor basico com custo, dano e cooldown configuraveis.
- Defensor tanque com custo e vida maior.
- Inimigo basico e inimigo rapido.
- Inimigos surgem pela direita e andam para a esquerda.
- Bloqueio e dano em defensores.
- Projeteis com colisao simples por linha.
- 5 ondas com dificuldade crescente.
- UI com energia, vida, onda atual, selecao de defensor e mensagens de fim.
- Bloqueio para energia insuficiente e celula ocupada.
- Sprites simples com transparencia para personagens, projetil, botoes e tiles do mapa.

## Melhorias futuras

- Adicionar sprites pixel art e animacoes.
- Adicionar sons, musica e feedback de impacto.
- Criar mais tipos de defensores e inimigos.
- Adicionar cartas/cooldown de plantio.
- Melhorar balanceamento das ondas.
- Adicionar tela inicial, pausa e configuracoes.
- Salvar pontuacao ou progresso.
