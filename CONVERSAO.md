## Conversão para Flutter - Checklist e Probabilidade

### Escopo
- **Objetivo**: Reescrever a SPA React/Capacitor para Flutter, mantendo integrações (WooCommerce, n8n, Correios, Melhor Envio, Gemini) e fluxo PDV/Estoque.
- **Plataformas**: Web e Android (Flutter build nativo). 

### Mapeamento de Funcionalidades e Probabilidade
- **Cadastro de Produtos/Clientes/Vendas (CRUD)**
  - Estratégia: `Riverpod/Provider` + `Drift (SQLite)` ou `Hive`. UI com `Material 3`.
  - Dependências externas: mínimas (persistência local).
  - Probabilidade: 95% (baixo risco, padrão em Flutter).
- **Recibo de venda com temas**
  - Estratégia: `ThemeData`, `ThemeMode` e componentes customizados; exportação/print usando `printing` se necessário.
  - Probabilidade: 90% (componentização simples; atenção a impressão/preview se exigido).
- **Dashboard/Gráficos (resumo de vendas)**
  - Estratégia: `charts_flutter` ou `syncfusion_flutter_charts`.
  - Probabilidade: 90% (lib madura; exige adaptação do dataset).
- **Importação de catálogo de fornecedores**
  - Estratégia: parsing CSV/JSON (`csv`, `dart:convert`), upload HTTP com `dio` se remoto.
  - Probabilidade: 85% (variações de formato; tratar encoding/erros).
- **Cálculo de frete (Correios, Melhor Envio)**
  - Estratégia: REST via `dio`; abstrair chaves e endpoints; timeouts/retry.
  - Probabilidade: 80% (documentação e regras de negócio variáveis; exige testes reais).
- **Imagens e IA (BestPics/Gemini)**
  - Estratégia: `google_generative_ai` (texto/visão) + `cached_network_image`.
  - Probabilidade: 80% (quotas/latência; ajustes de payload e auth).
- **Sincronização WooCommerce (webhooks + n8n)**
  - Estratégia: manter webhooks/n8n no servidor; app consome REST com `dio`.
  - Probabilidade: 85% (depende de credenciais e fluxo no n8n/WordPress).
- **QR Code PIX (bancos)**
  - Estratégia: `qr_flutter` + payload EMV/PIX; assets existentes migrados.
  - Probabilidade: 95% (implementação direta).
- **Build Android**
  - Estratégia: Flutter toolchain (Gradle gerido); sem Capacitor.
  - Probabilidade: 90% (pipeline consolidado Flutter).
- **Integrações WordPress/Plugins auxiliares**
  - Estratégia: manter plugins atuais; app comunica via REST/n8n.
  - Probabilidade: 85% (depende do estado dos plugins e compatibilidade WP).

### Plano de Entrega (Marcos)
- **Sprint 1 (Fundação)**: Setup Flutter, `go_router`, tema, autenticação leve (se existir), modelos (Product/Client/Sale), storage local (Drift/Hive).
- **Sprint 2 (Vendas/Recibos)**: Fluxo PDV, carrinho, cálculo de totais/descontos, recibo temático, QR PIX.
- **Sprint 3 (Sync/Integrações)**: WooCommerce (REST), n8n endpoints, importação de catálogo, imagens/BestPics.
- **Sprint 4 (Fretes/Logística)**: Correios/Melhor Envio (cálculo, prazos), ajustes UI, timeout/retry.
- **Sprint 5 (Dash/Qualidade)**: Gráficos, auditoria de dados, testes de integração, otimizações e build Android.

### Riscos e Mitigações
- **Divergência de versões do código atual**: consolidar diretórios ativos e congelar escopo.
- **Dependência de serviços externos**: mocks para desenvolvimento; feature flags; retries e circuit breaker.
- **Armazenamento local**: escolher Drift para esquemas relacionais; migração planejada de dados legados.
- **Impressão/Compartilhamento de recibos**: validar requisitos (PDF/impressora térmica) cedo; usar `printing`/`esc_pos_utils` se necessário.

### Requisitos Técnicos
- Flutter 3.22+ / Dart 3+, Android SDK 34+, JDK 17.
- Pacotes sugeridos: `go_router`, `flutter_riverpod`/`provider`, `dio`, `retrofit`, `hive` ou `drift`, `shared_preferences`, `qr_flutter`, `cached_network_image`, `google_generative_ai`, `workmanager`, `charts_flutter` ou `syncfusion_flutter_charts`.
- `.env`/segredos: chaves WooCommerce, Melhor Envio, Gemini, endpoints n8n/WordPress.

### Links Úteis
- Flutter: https://flutter.dev | Docs: https://docs.flutter.dev | Pacotes: https://pub.dev
- go_router: https://pub.dev/packages/go_router
- Riverpod: https://pub.dev/packages/flutter_riverpod | Provider: https://pub.dev/packages/provider
- dio: https://pub.dev/packages/dio | retrofit: https://pub.dev/packages/retrofit
- hive: https://pub.dev/packages/hive | drift: https://pub.dev/packages/drift | shared_preferences: https://pub.dev/packages/shared_preferences
- qr_flutter: https://pub.dev/packages/qr_flutter | cached_network_image: https://pub.dev/packages/cached_network_image
- google_generative_ai: https://pub.dev/packages/google_generative_ai
- WooCommerce REST: https://woocommerce.github.io/woocommerce-rest-api-docs/
- Melhor Envio: https://docs.melhorenvio.com.br/
- n8n: https://docs.n8n.io/

### Checklist de Desenvolvimento
- [ ] Projeto Flutter criado e configurado (flavors, envs, CI opcional)
- [ ] Navegação `go_router` definida (rotas principais e aninhadas)
- [ ] ThemeData/M3 implementado (dark/light)
- [ ] Modelos e DAOs (Drift/Hive) para `Product`, `Client`, `Sale`
- [ ] Fluxo PDV (carrinho, totais, descontos, pagamento, recibo)
- [ ] QR PIX integrado (payload e visual)
- [ ] WooCommerce REST (auth, endpoints chave) com `dio`
- [ ] Integração n8n (webhooks/REST consumidos)
- [ ] Importação de catálogo (CSV/JSON)
- [ ] Fretes: Correios/Melhor Envio (cálculo e prazos)
- [ ] IA/Gemini (BestPics) integrada e parametrizada
- [ ] Dashboard/Gráficos implementados
- [ ] Testes de integração e2e de fluxos críticos
- [ ] Build Android (assinatura, versionamento) e publicação interna

### Critérios de Aceite (MVP)
- CRUD completo e funcional offline-first (local)
- Fluxo de venda com recibo e QR PIX
- Sync básico com WooCommerce (consulta e atualização essenciais)
- Cálculo de frete operacional com pelo menos um provedor
- Build Android instalável (release interno)

### Probabilidade Global por Fase
- Fundação/Armazenamento: 90–95%
- PDV/Recibos/PIX: 90–95%
- Integrações REST (Woo/n8n): 80–90%
- Fretes/Logística: 75–85%
- Dash/Qualidade/Build: 90–95%
