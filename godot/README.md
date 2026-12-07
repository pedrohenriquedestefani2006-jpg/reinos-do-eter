# Reinos do Éter — Godot nativo

Esta pasta contém a migração Android nativa em Godot 4.7.2. A versão web na raiz do repositório continua preservada e é a referência de regras, dados e comportamento.

## O que já está migrado

- Projeto horizontal com viewport lógico 640×360, orientação Android landscape, escala inteira e filtro nearest para pixel art.
- Shell nativo de jogo em tela horizontal: HUD superior compacto de recursos, navegação lateral estreita e área principal ampla.
- Apresentação de combate em estilo gameplay: onda e integridade no topo, campo de batalha com inimigo pixel art em destaque, barra de vida, ações de combate e quatro cards de equipe na faixa inferior.
- Navegação nativa: Início, Torre, Heróis, Mascotes, Inventário/Forja e Configurações.
- Catálogo completo dos 100 heróis e 7 mascotes, sincronizado com `src/data.js`.
- Save schema v7 com migração de saves nativos v1–v6, ownership de heróis/mascotes, equipamentos, espaços equipados, inventário, garantia e recuperação do último backup válido.
- Primeira fatia jogável da Torre: inimigos e progressão de ondas, ataque/crítico, passivas, sinergias de equipe, nove tipos de habilidade de herói, sete habilidades de mascote, cooldowns, efeitos de sangramento/congelamento, vitória, derrota, recuo e recompensas.
- Doze artes pixel originais distintas para os inimigos da Torre, exibidas tanto na prévia da onda quanto no combate.
- Gestão nativa de heróis: equipe até quatro guardiões, remover/equipar heróis possuídos e evoluir nível.
- Gestão nativa de mascotes: desbloquear, equipar, evoluir nível e estrelas, com custos e bônus correspondentes à referência web.
- Botões de habilidades na batalha exibem os nomes do herói e do mascote atualmente equipados.
- Campanha nativa com mapa de 12 fases em três capítulos, desbloqueio sequencial, encontros usando o sistema de combate existente, recompensas únicas e salvamento do estágio após vitória.
- Masmorra nativa com cinco andares, três entradas por dia local, progresso de andar persistente, recompensas de ouro/cristais/XP/essência e cinco sprites pixel art exclusivos.

## Direção visual

A tela nativa agora usa a segunda referência enviada pelo usuário como direção de composição, não como arte a copiar: orientação horizontal, campo de batalha dominante, HUD compacto, navegação lateral, ações acessíveis e equipe em cards no rodapé. A identidade original de Reinos do Éter continua usando roxo, dourado e monstros/heróis próprios. Esta etapa é uma fundação de layout e hierarquia; ainda não equivale a uma arte final completa de cenário ou a animações de combate.

## Paridade e validação

A equipe inicial, fórmulas de poder, dano, crítico, sinergias, passivas, crescimento de mascotes, custos de evolução, recompensas e progressão são comparados com as regras da versão web. A suíte headless inclui casos para todos os tipos de habilidade e persistência/migração.

Comandos:

    godot --headless --editor --path godot --quit
    godot --headless --path godot --quit-after 3
    godot --headless --path godot --script res://tests/tower_regression.gd

O CI fixa Godot 4.7.2 e executa importação, inicialização da cena e testes headless. O smoke visual estrutural também exige HUD de batalha, campo de batalha, quatro slots de equipe e os quatro comandos de combate.

## Ainda não migrado

- Bosses especiais e Chefe Mundial.
- Integrações Supabase, sincronização online/cloud saves e paridade completa de todos os sistemas de campanha.
- Áudio, animações completas e conteúdo visual de todas as 100 cartas e 7 mascotes.
- Export APK/AAB e testes em aparelho Android físico.

Inventário/Forja já é funcional para os nove equipamentos catalogados; Configurações permite importar o save JSON da versão web. Campanha principal e masmorra de cinco andares já possuem progressão nativa jogável; bosses especiais e Chefe Mundial ainda aguardam migração jogável. A Torre permanece preservada; esta etapa não declara paridade total ou release Android.


## Native hero summons (Godot 4.7.2)

- Native summon rules live in `scripts/gacha_rules.gd` and mirror `src/engine.js`.
- Single/ten pulls cost 100/900 crystals; ticket pulls consume one ticket per hero.
- Rarity weights: Common 48%, Uncommon 25%, Rare 15%, Epic 8%, Legendary 3%, Mythic 0.9%, Secret 0.1%.
- After 49 consecutive pulls without Mythic or Secret, the next pull uses 90% Mythic / 10% Secret; either result resets pity.
- Duplicates add one star until five stars; further duplicates grant 50 crystals and one essence.
- Native save schema v7 persists pity, campaign stage, dungeon daily progress, equipment, equipped slots, inventory and the exact imported web-save snapshot; it continues to normalize earlier v1–v6 saves.
- Regression tests cover single/ten pulls, currency validation, pity, duplicates, max-star compensation and save/reload. UI smoke checks the landscape summon portal.


## Web save migration

- Export the current web save from **Inventário & Forja → EXPORTAR SAVE**.
- In the native Godot app, open **Opções → IMPORTAR ARQUIVO JSON DA VERSÃO WEB**. On Android, Godot 4.7's native Storage Access Framework picker is used.
- The importer accepts the current web schema v9 and validates currencies, hero IDs, team ownership/uniqueness, pets, active pet, campaign stage and pity before changing state.
- Supported native fields are mapped to native schema v7. The exact original JSON is also preserved in `web_import_snapshot_json`, so systems not yet migrated (including special bosses and World Boss) are not discarded.
- Import writes through the existing backup-aware save path and restores the previous in-memory state if saving fails.
- The import does not claim that not-yet-ported systems are playable in Godot; their data remains available in the preserved snapshot.
- Regression coverage includes malformed/unsupported files, unknown IDs, duplicate team slots, mapped progression, snapshot preservation and save/reload.


## Native boss challenges

- Three original 16×16 pixel-art boss sprites are rendered in the challenge cards and battle view.
- Three native boss encounters now mirror the web catalog: Elder Dragon, Void Matriarch and Orynth, with matching base HP, attack and reward values.
- Bosses unlock sequentially; defeating the previous boss persists the clear and unlocks the next challenge.
- Boss combat uses the shared native combat engine, including a 50% HP enrage phase (+25% attack), special attacks every third turn and boss-specific persistent effects (burn, poison or curse).
- Boss victories grant the catalog gold multiplier, crystals, XP and essence. Reward claims are single-use and update the persistent boss clear/win record.
- Native save schema v8 adds boss wins and cleared IDs while migrating earlier v1–v7 saves without discarding existing progress.
- Regression tests cover all three boss signatures, enrage, unlock order, reward validation, duplicate claims and save normalization. UI smoke covers challenge selection, locked bosses, battle entry and retreat.
- The web Chefe Mundial remains a separate feature and is not claimed as migrated in this slice.

## Native equipment, inventory and forge

- Native equipment catalog in `scripts/equipment_catalog.gd` mirrors all nine definitions in `src/data.js`: three weapons, three armors and three relics, with matching stats, rarities and gold costs.
- `scripts/equipment_rules.gd` implements forge, duplicate prevention, upgrade costs, level cap 20, equip/unequip, and the rule that one gear instance cannot be equipped by multiple heroes.
- Hero/team power now includes gear stats and the same level scaling formula as web `src/state.js`: `(base ATK + HP + gear bonus) × hero level × stars × ascension`.
- Inventory screen is a scrollable landscape panel with owned gear, hero selector, three gear slots, equip/unequip actions, upgrade controls and the complete forge catalog.
- Native save schema v7 validates and persists campaign stage, daily dungeon progress, equipment, equipped slots and inventory. Existing v1–v6 saves migrate without losing previous fields.
- Web schema v9 import now validates gear IDs, unique UIDs, unique catalog pieces, levels, owner IDs, slot compatibility and duplicate equipment assignments; it maps valid equipment/inventory into the native save while retaining the exact original JSON snapshot.
- Regression tests cover all nine catalog entries, forge cost, duplicate/unknown item rejection, insufficient gold, upgrade cost, level cap, power parity, single-owner equip, unequip and import/save roundtrip.


## Native campaign progression

- `scripts/campaign_rules.gd` ports the 12-stage story encounter progression and the three chapter labels from the web reference.
- Stage HP and attack scaling follow the web `startEncounter(kind="story")` formula; combat actions reuse the tested native battle rules rather than introducing a second combat engine.
- The current stage alone is playable; previous stages are marked complete and future stages remain locked. The 12th stage completes the main campaign and advances the save marker to stage 13.
- Victory rewards follow the web campaign formula (gold progression bonus plus team reward passive, 30 gems, 50 XP), are guarded against duplicate claims and persist through the existing backup-aware save system.
- Native save schema v7 adds daily dungeon progress and migrates v1–v6 saves. Web schema v9 import maps campaign stage and dungeon progress while retaining the exact source snapshot.
- Regression coverage includes stage unlocks, enemy scaling, empty-team rejection, stale/duplicate reward protection, final completion, import and save/reload. UI smoke enters and retreats from the current campaign stage and checks locked future stages.


## Native dungeon progression

- `scripts/dungeon_rules.gd` mirrors the five web dungeon floors and their HP, attack, gold and gem values.
- Three entries are available per local calendar day. The entry is consumed and saved when a battle starts, including if the player retreats or loses. The floor marker persists across day changes while the daily entry counter resets.
- Victory reward formula matches the web implementation: floor gold × (1 + floor × 0.12) × team reward passive, floor gems, `35 + floor × 10` XP and `1 + floor` pet essence. Reward claims are single-use and advance one floor.
- Five dedicated pixel-art sprites are used in the dungeon battlefield; the Tower enemy art remains unchanged.
- Native save schema v7 stores the dungeon day, entries and floor. Web schema v9 import validates and maps these fields while preserving the exact source JSON.
- Regression covers daily reset, entry consumption, floor progression, rewards, duplicate/stale claims, final floor, save/reload and invalid imports. UI smoke enters and retreats from a dungeon battle and verifies the unique pixel art and consumed entry.
