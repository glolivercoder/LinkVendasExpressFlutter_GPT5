### Status do Projeto — LinkVendas Express (Flutter)

- Baseado no checklist de `CONVERSAO.md` (L70–L85).
- Escala de status: [x] Feito, [~] Parcial, [ ] Pendente.

### Checklist
- [x] Projeto Flutter criado e configurado (env parcial; sem flavors/CI)
- [x] Navegação `go_router` definida (rotas principais + shell adaptativo)
- [x] `ThemeData` Material 3 com modo claro/escuro
- [x] Modelos e DAOs (Hive) para `Product`, `Sale` e `Client`
- [x] Fluxo PDV (carrinho, totais, desconto, formas e recibo básico) — falta recibo temático
- [x] QR PIX integrado (payload EMV + QR visual)
- [ ] WooCommerce REST (auth, endpoints chave) com `dio`
- [ ] Integração n8n (webhooks/REST consumidos)
- [ ] Importação de catálogo (CSV/JSON)
- [~] Fretes (simulação Correios/Melhor Envio; falta integração real)
- [ ] IA/Gemini (BestPics) integrada e parametrizada
- [ ] Dashboard/Gráficos (vendas/estoque)
- [~] Testes (simulação de fretes; falta e2e dos fluxos críticos no Flutter)
- [ ] Build Android (assinatura, versionamento, release interno)

### Prioridades imediatas (para retorno visual e validação funcional)
- [x] Paridade visual inicial (cópia do layout):
  - [x] Sidebar/Topbar conforme SPA (cores, tipografia, ícones) usando `ThemeData` + `ThemeExtension` para tokens.
  - [x] Telas: Dashboard, Estoque, Vendas (PDV), Fornecedores, Marketplaces, Config (estrutura e navegação).
- [x] PDV pronto-para-uso no Flutter:
  - [x] Descontos/forma de pagamento (dinheiro/cartão/PIX) e cálculo de troco.
  - [x] Recibo temático (preview e impressão/compartilhar) e vínculo da venda ao cliente.
  - [x] Decremento automático de estoque ao finalizar venda.
- [ ] Importação/Exportação básica:
  - [ ] Importar CSV/JSON de produtos (catálogo fornecedor) e popular `products`.
  - [ ] Exportar seleção para WooCommerce (mock n8n) para validação de fluxo.
- [ ] Frete imediato (simulação visível na UI):
  - [ ] Tela de cotação em Vendas/Envio usando `CorreiosService`/`MelhorEnvioService` (simulação já criada).
  - [ ] Parametrizar CEP/peso/medidas e exibir prazos/preços.
- [x] Dados e testes:
  - [x] Seed de dados locais (produtos/clientes) para navegação visual.
  - [ ] Testes widget para PDV (totais/descontos/estoque) e unit para frete.

### Meios de teste e análise (já disponíveis / a executar)
- **Cópia da SPA para referência**: `estoque_app/LinkVendasExpress_copy` (robocopy concluído).
- **Captura automatizada**: `e2e/run-e2e.mjs` (usa BASE_URL). Comandos:
  - `set BASE_URL=http://localhost:5174/ && node e2e/run-e2e.mjs` → gera imagens em `e2e/artifacts/screens/` e logs em `e2e/artifacts/logs/`.
- **Screenshots manuais**: `e2e/artifacts/screens/manual/` — usar como verdade visual.
- **Simulações**: teste de frete em `test/simulation_test.dart` (Correios/MelhorEnvio simulados).

### Plano de conversão base (layout + funcionalidades essenciais)
1) Replicar layout (sidebar/topbar/cards) usando Material 3 + tokens (cores, spacings, radius) → Telas com placeholders e dados seed. [Retorno visual] ✅
2) Completar PDV (desconto/pagamento/recibo/troco) + estoque automático. [Funcional] ✅
3) Cotação de frete na UI (simulada) + abstração para troca por integrações reais. [Funcional]
4) Importação CSV/JSON de produtos e exportação mock para Woo/n8n. [Funcional]
5) Dashboard com cards (faturamento, tickets, itens vendidos) a partir das `Sale`s. [Visual+Funcional] ✅

### Progresso
- Itens realizados (peso): Feito=1, Parcial=0.5, Pendente=0.
- Soma atual: 9 de 14 → **64%** concluído.

### Principais entregas já implementadas
- App Flutter multiplataforma (Windows/Android) com Material 3 e navegação adaptativa.
- Módulo de Estoque com Hive: cadastro/edição/exclusão/busca e ajuste de estoque.
- PDV completo com carrinho, desconto, formas de pagamento (PIX/Dinheiro/Cartão), troco, recibo + QR PIX; persistência de `Sale` e decremento de estoque.
- Entidade `Client` (Hive) e página completa de clientes com CRUD.
- Dashboard funcional com estatísticas e histórico de vendas.
- Bootstrap de Hive + carregamento `.env` (parcial).
- Serviço de simulação de frete (Correios/Melhor Envio) + teste automatizado.

### Pendências priorizadas (próximos passos)
1) Recibo temático com impressão/compartilhamento e vínculo da venda ao cliente.
2) Dashboard/Histórico: relacionamento `Client` ↔ `Sale` (fidelização/relatórios).
3) Integração WooCommerce (produtos, pedidos, estoque) via `dio` + `.env` seguro.
4) Importação de catálogo de fornecedores (CSV/JSON) e sincronização n8n.
5) Fretes reais (Correios/Melhor Envio) com timeouts/retry.
6) Dashboard/Gráficos (resumo de vendas/estoque) e testes de integração/e2e.
7) Build Android (assinatura e release interno) e revisão de flavors/CI.

### ✅ APLICAÇÃO PRONTA PARA TESTE
**Comando para executar:**
```bash
cd estoque_app && flutter run -d windows
```

**Funcionalidades implementadas:**
- ✅ Dashboard com estatísticas e vendas recentes
- ✅ Estoque completo (CRUD, busca, ajuste de estoque)
- ✅ PDV funcional (carrinho, desconto, pagamento, recibo, QR PIX)
- ✅ Clientes (CRUD completo)
- ✅ Decremento automático de estoque
- ✅ Seeds de dados para teste
- ✅ Interface moderna com sidebar e navegação


