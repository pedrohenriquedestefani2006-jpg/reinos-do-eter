# Migração nativa Android — Reinos do Éter

Data: 2026-12-06
Status: proposta técnica / início da migração

## Decisão de produto

O destino do projeto passa a ser um jogo Android instalável e distribuído pela Google Play Store. A experiência final não deve depender de navegador nem de uma WebView.

## Tecnologia proposta

Migrar a camada de jogo para Godot 4.x, com GDScript e cenas nativas da engine. O pacote de publicação será Android App Bundle (.aab), assinado para Google Play.

A versão HTML/CSS/JavaScript existente permanece preservada durante a migração como referência funcional e fonte de regras. Ela não será removida nem substituída até que a versão Godot alcance paridade validada.

## Escopo que deve ser preservado

- Identidade visual horizontal em pixel art: molduras roxas, detalhes dourados, painéis compactos e menus laterais.
- 100 heróis, raridades, invocação, pity/garantia, duplicatas, estrelas, níveis, ascensão e equipes de até quatro.
- Combate por turnos, habilidades, estados, chefes e recompensas.
- Campanha, Torre do Infinito (obrigatoriamente preservada), masmorra, chefes elementais e desafio mundial.
- Mascotes, equipamentos, inventário, progressão e saves.
- Contas, salas e incursão cooperativa via Supabase. O cliente nativo usará somente credenciais públicas apropriadas; segredos de servidor nunca serão embutidos no aplicativo.

## Plano por etapas

1. **Fundação Godot:** projeto, resolução lógica horizontal, escala pixel-perfect, navegação, suporte a toque, orientação, áudio e configurações.
2. **Conteúdo e dados:** portar catálogo, raridades, tabelas e assets; definir serialização versionada e migração segura dos saves existentes.
3. **Sistemas centrais:** invocação, pity, heróis, equipes, equipamentos, mascotes, combate e progressão.
4. **Modos:** campanha, Torre do Infinito, masmorra, chefes elementais e desafio mundial.
5. **Online:** autenticação, saves na nuvem, salas e cooperação Supabase; validar autorização, reconexão e conflitos.
6. **Qualidade mobile:** desempenho em aparelhos modestos, pausa/retomada, telas de proporções variadas, acessibilidade, áudio e testes de memória.
7. **Google Play:** ícone, screenshots, descrição, política de privacidade, formulário Data safety, classificação indicativa, assinatura, AAB, testes internos/fechados e publicação.

## Critérios de paridade antes de substituir a versão web

- Nenhum modo existente removido; Torre do Infinito incluída nos testes.
- Regras e probabilidades comparadas com a implementação JavaScript de referência.
- Saves antigos importáveis sem perda de progresso, com rollback/backup.
- Todos os botões e fluxos principais testados em dispositivo Android real.
- Multiplayer validado com duas contas e dois dispositivos.
- Build AAB assinado, instalado e testado por faixa interna do Google Play.
- Nenhuma publicação final sem aprovação explícita do proprietário da conta Play Console.

## Requisitos de publicação a confirmar no momento do envio

A documentação atual da Google Play consultada em 2026-12-06 informa que novos apps e atualizações devem mirar Android 16 (API 36) ou superior. A documentação oficial da Godot informa que envios novos à Google Play usam Android App Bundle (.aab). Conferir novamente esses requisitos no dia da submissão.

## Limitações e riscos conhecidos

- A versão atual é HTML/CSS/JavaScript modular, não um projeto Godot. Isso é uma migração de engine, não apenas uma exportação.
- O código de regras pode servir como especificação e referência de testes, mas UI, renderização, cenas, entrada e persistência precisam ser reimplementadas e testadas em Godot.
- A integração Supabase deve ser adaptada e auditada para o cliente Android; não assumir compatibilidade automática dos módulos atuais.
- Esta etapa cria o plano de migração. Ainda não produz um APK/AAB nem declara qualquer sistema portado.
