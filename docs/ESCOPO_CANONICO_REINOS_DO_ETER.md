# Escopo canônico — Reinos do Éter

**Consolidado em:** 2026-12-05  
**Repositório:** https://github.com/pedrohenriquedestefani2006-jpg/reinos-do-eter  
**Base auditada:** `main`, commit `85a8ad9194e491b4a661910bc6a1aaab846418d7`, README, código-fonte, migrações, testes e workflows.

## 1. Regra de identidade e separação

Reinos do Éter é um RPG original de fantasia/anime em **pixel art**, independente. Não compartilhar escopo, mecânicas, assets, documentação ou estrutura com FPS Arena nem com o projeto separado Jogo da Torre e Gacha.

A correção mais recente do usuário prevalece sobre qualquer resumo antigo ou implementação anterior. A **Torre do Infinito** já existe no código e deve ser preservada. A instrução do usuário é explícita: não apagar essa funcionalidade. Ela pertence ao escopo atual do repositório e deve ser revisada quanto à integração, progressão e equilíbrio, sem confundi-la com o projeto separado Jogo da Torre e Gacha. Não remover nem reclassificar a funcionalidade sem autorização explícita.

## 2. Direção visual e plataforma

- RPG de fantasia/anime com identidade visual própria em pixel art.
- Interface roxa e dourada, com leitura clara, hierarquia visual e acabamento de jogo completo.
- Navegador desktop e celular, com prioridade para uso confortável em telas móveis.
- Arquitetura modular em HTML, CSS e JavaScript.
- Salvamento local automático e possibilidade de exportar/importar o progresso.
- Arte deve ser integrada ao jogo e aos componentes reais; emojis e placeholders não contam como pixel art final.

## 3. Sistemas de jogo que pertencem ao Éter

### 3.1 Heróis, invocação e formação

- Catálogo-alvo atual: 100 heróis originais.
- Sete raridades presentes no código: Comum, Incomum, Raro, Épico, Lendário, Mítico e Secreto.
- Taxas-base atuais no código: 48%, 25%, 15%, 8%, 3%, 0,9% e 0,1%, respectivamente.
- Invocação individual e múltipla, tickets e garantia: o contador atual garante Mítico ou superior até a 50ª invocação sem obter essa raridade.
- Duplicatas aumentam estrelas; evolução até cinco estrelas.
- Evolução de nível e ascensão em até três etapas.
- Formação de até quatro heróis e função de equipar os melhores.
- Heróis têm atributos, função, habilidade ativa e passiva; sinergias de equipe devem ter efeito real no combate.

**Auditoria do catálogo:** há 100 entradas em `src/data.js`, mas a lista atual tem 12 heróis definidos individualmente e 88 heróis derivados por geração programática de nomes, atributos e emojis. Isso não equivale a 100 personagens finalizados, balanceados e ilustrados individualmente.

### 3.2 Combate e campanha

- Combate por turnos com equipe de até quatro heróis.
- Acertos críticos, habilidades, passivas, efeitos de estado e ações inimigas telegrafadas.
- Chefes com fases/estado de fúria e efeitos próprios.
- Campanha atual: três capítulos, quatro etapas por capítulo (12 etapas).
- Capítulos cadastrados: **As Brumas de Wisteria**, **O Reino das Cinzas** e **O Abismo do Éter**.
- Inimigos cadastrados incluem Lobo do Crepúsculo, Cavaleiro Oco, Bruxa das Cinzas, Dragão de Wisteria, Sentinela das Cinzas, Aracnídea Carmesim, Colosso de Cristal, Guardião Abissal, Rainha das Geadas, Leviatã Sombrio, Arauto do Vazio e Orynth.
- Chefes cadastrados: Dragão Ancião, Matriarca do Vazio e Orynth, Último dos Deuses.
- Desafio Mundial atual: Colosso da Fenda, com três tentativas diárias, recorde pessoal e dano acumulado.

### 3.3 Mascotes

- Sete mascotes cadastrados, cada um com habilidade ativa e bônus passivo.
- Treinamento até nível 20 e evolução até cinco estrelas.
- Mascote ativo escolhido pelo jogador; habilidades precisam respeitar cooldowns e regras de combate.

### 3.4 Equipamentos e progressão

- Forja de armas, armaduras e relíquias.
- Três espaços por herói: arma, armadura e relíquia.
- Aprimoramento de equipamento até nível 20.
- Equipamentos afetam o poder real do herói; uma peça não pode estar equipada em dois heróis.
- Sinergias por função da equipe.

### 3.5 Masmorra

- Masmorra das Relíquias com cinco andares.
- Três entradas diárias.
- Recompensas próprias e progressão de dificuldade.

## 4. Sistemas online: estado real e limites

### Implementado no repositório

- Cadastro e login por e-mail/senha via Supabase.
- Presença online e lobby.
- Salas para até quatro jogadores, com entrada por código.
- Save na nuvem associado à conta e protegido por RLS; envio e recuperação são ações manuais na interface atual.
- Incursão cooperativa básica contra o Colosso da Fenda, com estado autoritativo no banco, ações por rodada, lista de participantes fixada no início, atualização em tempo real e defesa automática após 60 segundos de inatividade.

### Ainda não implementado ou não validado ponta a ponta

- Recompensas cooperativas persistidas e validadas pelo servidor.
- Ranking global confiável.
- PvP, chat e matchmaking.
- Partida real validada com duas contas autenticadas em dispositivos diferentes.
- Progressão completa de campanha, masmorra e Chefe Mundial autoritativa no servidor.

Não anunciar esses itens como concluídos antes de implementação e testes reais.

## 5. Auditoria visual do estado atual

No commit auditado:

- Não existe diretório dedicado de assets/sprites no tree de `main`.
- Cartas de heróis renderizam `h.emoji` em `src/main.js`; inimigos, mascotes, equipamentos e chefes também usam emojis nos dados.
- A interface usa painéis, gradientes e CSS responsivo, mas não possui ainda uma biblioteca integrada de sprites pixel art.
- Não há arte individual integrada para os 100 heróis, os sete mascotes, os 12 inimigos, os chefes, cenários, ícones e efeitos.
- Portanto, a identidade pixel art solicitada ainda está **pendente**, apesar da existência de sistemas de jogo e backend.

## 6. Itens fora do escopo / contaminações a não expandir

- FPS Arena / TURNO ZERO: projeto separado.
- Jogo da Torre e Gacha: projeto separado.
- Torre do Infinito presente no código atual: preservar e revisar como funcionalidade do próprio Reinos do Éter. Não confundir com o projeto separado Jogo da Torre e Gacha.

## 7. Inconsistências que precisam ser resolvidas durante a revisão

1. A tela inicial fala em “quatro reinos”, mas o catálogo de história tem três capítulos; falta uma bíblia de mundo aprovada que explique a relação.
2. O README descreve quatro chefes em progressão; o array `BOSSES` contém três chefes de campanha e há um chefe mundial separado. Confirmar a contagem final pela narrativa, não por inferência.
3. O catálogo de 100 heróis existe numericamente, mas 88 entradas são geradas automaticamente e não possuem identidade visual individual.
4. O README descreve a experiência como RPG pixel art, mas a implementação atual usa emojis e não possui assets pixel art integrados.
5. A Torre do Infinito deve permanecer; revisar seus fluxos, integração com estado, recompensas e combate sem removê-la.

## 8. Ordem de execução recomendada

1. **Congelar o escopo:** manter somente Reinos do Éter, preservar a Torre do Infinito existente e não puxar requisitos dos outros projetos.
2. **Auditar e corrigir a estrutura:** separar claramente telas, dados, engine, estado, assets e integração online; remover inconsistências sem quebrar saves.
3. **Construir a identidade visual:** definir uma bíblia visual e pipeline de pixel art; produzir sprites originais consistentes para heróis, inimigos, chefes, mascotes, cenários, efeitos e ícones; integrar cada asset na tela e validar em celular.
4. **Completar conteúdo:** revisar identidade, história, habilidades, atributos, raridades e balanceamento de cada personagem; não tratar nomes gerados como conteúdo final.
5. **Revisar jogabilidade:** testar invocação, duplicatas, estrelas, ascensão, equipe, mascotes, equipamentos, campanha, chefes, masmorra e saves.
6. **Concluir o online com segurança:** recompensas e ranking validados no servidor; testar contas reais em aparelhos distintos antes de declarar o multiplayer pronto.
7. **A cada versão:** executar checagem de sintaxe, testes automatizados, revisão de regressão, CI, implantação do Pages e verificação da URL publicada. Registrar falhas e correções.

## 9. Fontes e confiança

- Registro Notion **Projeto Reinos do Éter**, consultado em 2026-12-05: decisões duráveis de separação de projetos, continuidade e qualidade; é um resumo, não prova de conclusão.
- Repositório GitHub, branch `main`, commit `85a8ad9`, consultado em 2026-12-05: fonte para o que realmente existe no código.
- `README.md`, `src/data.js`, `src/main.js`, `src/engine.js`, `src/state.js`, `styles.css`, migrações, testes e workflows do repositório.
- Correção explícita mais recente do usuário: preservar a Torre do Infinito existente no Reinos do Éter; não misturar o projeto com Jogo da Torre e Gacha.
- Últimos workflows consultados para `main` em `85a8ad9`: CI concluído com sucesso e Deploy to GitHub Pages concluído com sucesso. Isso confirma os workflows, não uma partida real multiplayer nem a conclusão da pixel art.
