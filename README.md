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
- Combate por turnos com golpes críticos (8% de chance e 1,75× de dano), habilidades, ataques devastadores telegrafados a cada três turnos e chefes com fase de fúria abaixo de 50% de vida.
- Salvamento local versionado, com validação/normalização de dados antigos e exportação/importação JSON para transferir o progresso entre aparelhos.
- Santuário de mascotes: sete companheiros com habilidades ativas e passivas, treinamento até nível 20 e evolução até cinco estrelas.
- Masmorra diária de cinco andares, com recompensas e essência para evolução dos mascotes.
- CI no GitHub com verificação de sintaxe e testes automatizados.

## Combate estratégico

Os inimigos anunciam o golpe devastador antes de executá-lo: ele ocorre a cada três ações do jogador e causa 1,6× o dano normal. Chefes entram em fúria ao chegar a 50% de vida, aumentando em 25% o dano dos ataques. Use habilidades de guarda e enfraquecimento no momento certo para sobreviver.

## Transferir o progresso entre aparelhos
1. No aparelho de origem, abra **Inventário** e toque em **Exportar Save**.
2. Envie o arquivo `reinos-do-eter-save.json` para o outro aparelho (por cabo, nuvem ou aplicativo de mensagens).
3. No aparelho de destino, abra o mesmo jogo, entre em **Inventário** e toque em **Importar Save**.
4. Escolha o arquivo JSON recebido. A importação substitui o progresso salvo naquele aparelho; exporte um backup antes se quiser preservá-lo.

O save fica no armazenamento local do navegador; limpar os dados do navegador pode apagá-lo. A importação valida e normaliza os dados antes de gravar.

## Em desenvolvimento / limitações conhecidas
- Habilidades ativas de heróis com efeitos de cura, proteção, enfraquecimento, drenagem e foco; cada uso consome um turno e permite contra-ataque inimigo.
- Sete mascotes com passivas de combate, desbloqueio e equipamento.
- Torre com escala por onda e recompensas progressivas; equipamentos forjáveis, três espaços por herói e sinergias de equipe por função implementados na v0.5.0. Ascensão de heróis até nível 3, desbloqueada com cinco estrelas e consumindo essência de chefes, adicionada na v0.6.0. Brasões e balanceamento avançado ainda precisam de expansão.
- O protótipo ainda não possui backend, contas ou multiplayer.
- Deploy GitHub Pages configurado para publicar automaticamente cada atualização integrada em `main`, além de permitir execução manual pelo GitHub Actions. O proprietário já habilitou a origem GitHub Actions nas configurações do repositório; a publicação precisa ser confirmada no primeiro workflow.

## Estrutura
`src/data.js` catálogo; `src/state.js` persistência e cálculos; `src/engine.js` regras do jogo; `src/main.js` interface; `tests/` testes unitários.


## Efeitos de chefes
Golpes devastadores dos chefes aplicam efeitos exclusivos: queimadura do Dragão Ancião, veneno da Matriarca do Vazio e maldição de Orynth. Os efeitos causam dano periódico, expiram após duração definida e a maldição também aumenta o dano recebido.


## Controle de inimigos
Storm aplica congelamento: inimigos comuns perdem a próxima ação, mas chefes resistem. Crimson aplica sangramento que causa dano percentual da vida máxima por turno; contra chefes, o efeito é reduzido para preservar o equilíbrio. Efeitos são temporários e existem apenas durante o encontro.


## Primeira etapa online (contas, presença e salas)
A base online usa Supabase Auth e Realtime Presence. O navegador nunca recebe a chave service_role. A primeira etapa suporta cadastro/login, presença de jogadores conectados, criação de salas de até quatro jogadores e entrada por código. A economia, os saves e o combate ainda permanecem locais nesta fase; a sincronização competitiva depende da próxima etapa de servidor autoritativo.

### Configurar o backend
1. Crie um projeto Supabase e configure os provedores de e-mail/senha.
2. Execute o SQL de `supabase/migrations/202612050001_online_lobby.sql` no SQL Editor do projeto.
3. Copie a Project URL e a chave pública anon (publishable/anon) para `src/online-config.js`. Nunca use a chave `service_role` no site.
4. Publique novamente o GitHub Pages. A página Online passa a aceitar cadastro, login, presença e salas.
5. Para produção, configure confirmação de e-mail, limites de autenticação e políticas de backup no painel Supabase.

Sem URL/chave e migração aplicadas, a interface permanece em modo não configurado e nenhum login é simulado. GitHub Pages publica apenas o cliente estático; o banco e autenticação são serviços separados.
