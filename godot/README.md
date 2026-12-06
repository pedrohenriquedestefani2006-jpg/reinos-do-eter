# Reinos do Éter — Godot nativo

Esta pasta contém a fundação Android nativa em Godot 4.7.2. A versão web na raiz do repositório continua sendo a referência de regras e permanece preservada.

## Estado desta primeira fatia

- Projeto horizontal com viewport lógico 640×360, orientação Android landscape e escala inteira para pixel art.
- Navegação nativa entre Início, Torre, Heróis, Mascotes, Inventário e Configurações.
- Primeira fatia jogável da Torre: entrada, inimigo, ataque básico, habilidade do herói inicial, habilidade do mascote inicial, vitória, derrota, recuo e recompensas.
- Save local versionado, backup do último estado válido e recuperação de save corrompido.
- Testes headless para regras e recuperação.

## Paridade coberta nesta fatia

A equipe inicial (Golem, Cavaleiro Carmesim e Monge de Jade), Fagulha Etérea e as 12 entradas de inimigos foram transcritas da referência web. A fórmula inicial de poder, dano, crítico, resposta inimiga, habilidades iniciais, cooldowns, recompensa e progressão da Torre são comparadas por testes de regressão.

Ainda não migrados: catálogo completo de 100 heróis, seleção/equipamento de heróis e mascotes, todos os tipos de habilidades e efeitos, bosses especiais a cada marco, integrações Supabase, sincronização de nuvem, telas restantes e importação de saves do formato web. Esta fatia não é paridade total nem um APK/AAB.

## Executar

Abra godot/project.godot no Godot 4.7.2 ou superior. Para testes, execute os comandos abaixo:

    godot --headless --editor --path godot --quit
    godot --headless --path godot --script res://tests/tower_regression.gd

O CI baixa Godot 4.7.2 estável e executa os mesmos comandos headless.