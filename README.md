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
- Salvamento local com normalização de dados e exportação JSON.
- CI no GitHub com verificação de sintaxe e testes automatizados.

## Em desenvolvimento / limitações conhecidas
- Habilidades ativas e passivas ainda não estão conectadas ao combate.
- Pets, equipamentos funcionais, brasões, ascensão e sinergias avançadas ainda não implementados.
- Torre infinita, progressão de chefes e balanceamento ainda precisam de expansão.
- O protótipo ainda não possui backend, contas ou multiplayer.
- Deploy GitHub Pages preparado, mas o repositório ainda precisa ser habilitado pelo proprietário em Settings → Pages → Build and deployment → Source: GitHub Actions. Depois, executar manualmente o workflow “Deploy to GitHub Pages” em Actions. O primeiro deploy automático falhou porque a integração não tem permissão para ativar Pages por API.

## Estrutura
`src/data.js` catálogo; `src/state.js` persistência e cálculos; `src/engine.js` regras do jogo; `src/main.js` interface; `tests/` testes unitários.
