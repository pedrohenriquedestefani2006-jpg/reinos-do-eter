# Reinos do Éter — núcleo jogável em evolução

RPG original de fantasia com estética pixel-art, interface em HTML/CSS/JavaScript e layout responsivo para navegador móvel.

## Executar localmente
Requer Node.js 20+. Execute `npm test` para validar os sistemas e `npm run check` para verificar sintaxe. Para jogar, sirva a pasta com um servidor estático (ex.: `npx serve .`) e abra o endereço no navegador. Módulos ES não devem ser abertos via `file://`.

## Sistemas implementados
- Catálogo de 100 heróis originais, distribuídos em sete raridades.
- Invocação x1/x10 com cristais e invocação com tickets.
- Garantia (*pity*): no máximo 50 invocações sem obter Mítico ou Secreto.
- Duplicatas evoluem estrelas até cinco; excedentes concedem cristais.
- Evolução por ouro, formação de equipe de quatro heróis e equipar melhores.
- Combate por turnos, história, torre e chefe.
- Salvamento local versionado, com validação/normalização de dados antigos e exportação JSON.
- CI no GitHub com verificação de sintaxe e testes automatizados.

## Em desenvolvimento / limitações conhecidas
- Habilidades ativas de heróis com efeitos de cura, proteção, enfraquecimento, drenagem e foco; cada uso consome um turno e permite contra-ataque inimigo.
- Sete mascotes com passivas de combate, desbloqueio e equipamento.
- Torre com escala por onda e recompensas progressivas; equipamentos forjáveis, três espaços por herói e sinergias de equipe por função implementados na v0.5.0. Ascensão de heróis até nível 3, desbloqueada com cinco estrelas e consumindo essência de chefes, adicionada na v0.6.0. Brasões e balanceamento avançado ainda precisam de expansão.
- O protótipo ainda não possui backend, contas ou multiplayer.
- Deploy GitHub Pages configurado para publicar automaticamente cada atualização integrada em `main`, além de permitir execução manual pelo GitHub Actions. O proprietário já habilitou a origem GitHub Actions nas configurações do repositório; a publicação precisa ser confirmada no primeiro workflow.

## Estrutura
`src/data.js` catálogo; `src/state.js` persistência e cálculos; `src/engine.js` regras do jogo; `src/main.js` interface; `tests/` testes unitários.
