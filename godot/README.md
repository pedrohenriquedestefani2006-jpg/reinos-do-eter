# Reinos do Éter — Godot nativo

Esta pasta contém a migração Android nativa em Godot 4.7.2. A versão web na raiz do repositório continua preservada e é a referência de regras, dados e comportamento.

## O que já está migrado

- Projeto horizontal com viewport lógico 640×360, orientação Android landscape, escala inteira e filtro nearest para pixel art.
- Navegação nativa: Início, Torre, Heróis, Mascotes, Inventário e Configurações.
- Catálogo completo dos 100 heróis e 7 mascotes, sincronizado com `src/data.js`.
- Save schema v2 com migração de saves nativos v1, ownership de heróis/mascotes, níveis, estrelas e recuperação do último backup válido.
- Primeira fatia jogável da Torre: inimigos e progressão de ondas, ataque/crítico, passivas, sinergias de equipe, nove tipos de habilidade de herói, sete habilidades de mascote, cooldowns, efeitos de sangramento/congelamento, vitória, derrota, recuo e recompensas.
- Doze artes pixel originais distintas para os inimigos da Torre, exibidas tanto na prévia da onda quanto no combate.
- Gestão nativa de heróis: equipe até quatro guardiões, remover/equipar heróis possuídos e evoluir nível.
- Gestão nativa de mascotes: desbloquear, equipar, evoluir nível e estrelas, com custos e bônus correspondentes à referência web.
- Botões de habilidades na batalha exibem os nomes do herói e do mascote atualmente equipados.

## Paridade e validação

A equipe inicial, fórmulas de poder, dano, crítico, sinergias, passivas, crescimento de mascotes, custos de evolução, recompensas e progressão são comparados com as regras da versão web. A suíte headless inclui casos para todos os tipos de habilidade e persistência/migração.

Comandos:

    godot --headless --editor --path godot --quit
    godot --headless --path godot --quit-after 3
    godot --headless --path godot --script res://tests/tower_regression.gd

O CI fixa Godot 4.7.2 e executa importação, inicialização da cena e testes headless.

## Ainda não migrado

- Invocação/gacha de heróis e pity; catálogo e regras já estão disponíveis, mas não há fluxo nativo de aquisição de heróis.
- Inventário/equipamentos e seus aprimoramentos.
- Campanha, masmorras, bosses especiais e Chefe Mundial.
- Integrações Supabase, sincronização online/cloud saves e importação direta do save web.
- Áudio, animações completas e conteúdo visual de todas as 100 cartas e 7 mascotes.
- Export APK/AAB e testes em aparelho Android físico.

As telas de Inventário e Configurações continuam explicitamente como placeholders. Esta entrega amplia a Torre e a gestão de equipe/mascotes, mas ainda não é paridade total nem release Android.
