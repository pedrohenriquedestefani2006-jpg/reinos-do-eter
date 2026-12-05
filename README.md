# Reinos do Éter — v0.1.0

RPG de fantasia em pixel-art (interface original em HTML/CSS/JavaScript), otimizado para navegador móvel.

## Executar localmente
Requer Node.js 20+. Execute `npm test` para validar os sistemas e `npm run check` para verificar sintaxe. Para jogar, sirva a pasta com um servidor estático (ex.: `npx serve .`) e abra o endereço no navegador. Módulos ES não devem ser abertos via `file://`.

## Sistemas nesta versão
- Invocação x1/x10, sete raridades e duplicatas que evoluem estrelas.
- Coleção de heróis, evolução por ouro e equipe de quatro slots.
- Equipar melhores por poder calculado.
- Combate por turnos, história, torre e chefe.
- Salvamento local e exportação JSON.

## Limitações conhecidas
- Elenco inicial é uma amostra de 12 heróis; a meta de 100 virá em versões seguintes.
- Pity, pets, equipamentos equipáveis, brasões, ascensão, habilidades e modos avançados ainda não implementados.
- Balanceamento é provisório; o protótipo não possui backend nem multiplayer.

## Estrutura
`src/data.js` catálogo; `src/state.js` persistência e cálculo; `src/engine.js` regras do jogo; `src/main.js` interface; `tests/` testes unitários.
