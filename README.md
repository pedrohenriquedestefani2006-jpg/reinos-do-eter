# Reinos do Éter

RPG original de fantasia em pixel-art, construído com HTML, CSS e JavaScript modular. Interface responsiva para navegador de desktop e celular.

## Executar e validar

Requer Node.js 20 ou superior.

```bash
npm run check
npm test
npx serve .
```

Abra o endereço informado pelo servidor estático. Não abra `index.html` via `file://`, pois o jogo utiliza módulos ES.

## Sistemas de jogo

- Catálogo com 100 entradas de heróis: 12 definições individuais e 88 entradas geradas programaticamente. Sete raridades, invocação x1/x10, tickets e sistema de garantia.
- Duplicatas, evolução de estrelas até 5, melhoria de nível e ascensão.
- Formação de equipe com até quatro heróis e opção de equipar os melhores.
- Nove tipos de habilidades ativas, quatro famílias de passivas e efeitos de status.
- Combate por turnos, críticos, ataques inimigos telegrafados e fúria dos chefes.
- Campanha com 12 etapas em três capítulos, Torre do Infinito com ondas progressivas e três chefes em progressão.
- Sete mascotes com habilidades e passivas, treinamento e evolução.
- Arte integrada: 12 sprites pixel art originais para os 12 heróis definidos individualmente; as outras 88 entradas ainda usam o fallback visual até receberem arte própria.
- Interface atualizada com hub horizontal, arquivo de heróis com painel de detalhes, portal de invocação, Santuário dos Mascotes e páginas de campanha/chefes no estilo RPG pixel art.
- Atlases SVG originais em `assets/sprites/`: 12 heróis, 7 mascotes, 15 inimigos/chefes e 9 equipamentos; cenário do Santuário de Wisteria em `assets/scenes/wisteria-sanctuary.svg`.
- Forja de equipamentos, três espaços por herói e sinergias por função.
- Masmorra de cinco andares, três tentativas diárias e recompensas próprias.\n- Desafio Mundial contra o Colosso da Fenda, com três tentativas diárias, recorde pessoal de dano e recompensas proporcionais ao desempenho.
- Save local versionado, normalização de dados, exportação e importação JSON.

## Contas e recursos online

O backend Supabase está provisionado na região de São Paulo. A página **Online** inclui:

- Cadastro e login por e-mail/senha.
- Presença global em tempo real.
- Criação de salas de até quatro jogadores e entrada por código.
- Incursão cooperativa sincronizada em tempo real: chefe, vida da equipe, rodadas e ações validadas no banco.
- Envio manual do progresso para a nuvem e recuperação em outro aparelho.

O progresso enviado é associado ao ID da conta. A tabela de saves possui RLS e políticas de propriedade por `auth.uid()`. O navegador recebe apenas a chave pública publishable; nunca coloque `service_role` ou chave secreta no código do site.

### Configuração de autenticação para GitHub Pages

No Supabase Dashboard, abra **Authentication → URL Configuration** e configure:

- **Site URL:** `https://pedrohenriquedestefani2006-jpg.github.io/reinos-do-eter/`
- **Redirect URLs:** adicione `https://pedrohenriquedestefani2006-jpg.github.io/reinos-do-eter/**`

Confirme que o provedor **Email** está habilitado. Se a confirmação de e-mail estiver ativa, o jogador precisa confirmar a mensagem recebida antes de entrar. A aplicação solicita que o link de confirmação retorne à URL atual do jogo.

A configuração pública do cliente está em `src/online-config.js`. As migrações versionadas ficam em `supabase/migrations/`; elas devem ser aplicadas em ordem em um projeto novo. Neste projeto Supabase, as migrações de lobby, reforço de segurança e saves já foram aplicadas.

### Limites atuais do multiplayer

Contas, presença, salas, saves na nuvem e uma incursão cooperativa básica já têm implementação. A incursão usa estado autoritativo no banco: o servidor limita a uma ação por jogador por rodada, calcula o dano permitido, ajusta a vida do chefe ao tamanho do grupo e resolve a rodada quando todos os integrantes agem. A defesa reduz o contra-ataque quando parte da equipe escolhe proteger. A lista de participantes fica congelada no início da batalha; jogadores ausentes recebem defesa automática após 60 segundos sem ação, com verificação periódica pelo cliente. Ela exige pelo menos dois membros e só o anfitrião pode iniciá-la. A campanha, masmorra e o Chefe Mundial continuam com combate local; a incursão ainda não distribui recompensas, não altera progressão e não possui ranking global. PvP, chat e matchmaking também ainda não existem. Não considere uma sala criada como uma partida multiplayer funcional.

## Segurança e dados

- RLS ativado nas tabelas expostas.
- Os saves só permitem SELECT, INSERT e UPDATE para o próprio usuário autenticado.
- A tabela de saves não concede DELETE ou TRUNCATE aos jogadores.
- As funções RPC das salas validam a sessão e têm permissões explícitas.
- O payload de save é limitado e validado antes do envio e no banco.

## Testes e publicação

O GitHub Actions executa `npm run check` e `npm test`. O GitHub Pages publica a versão integrada em `main`.

Jogo publicado: https://pedrohenriquedestefani2006-jpg.github.io/reinos-do-eter/

## Estrutura

- `src/data.js`: catálogo de heróis, inimigos, mascotes, equipamentos e chefes.
- `src/state.js`: estado, normalização e persistência local.
- `src/engine.js`: regras de invocação, combate, progressão e recompensas.
- `src/online.js`: autenticação, presença, salas e saves na nuvem.
- `src/online-config.js`: URL e chave pública Supabase.
- `src/main.js`: interface e interação.
- `supabase/migrations/`: schema e políticas de banco.
- `tests/`: testes automatizados.
