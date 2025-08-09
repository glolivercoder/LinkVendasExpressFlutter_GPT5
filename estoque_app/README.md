## Estoque & Vendas — Flutter (Windows + Android)

Interface moderna, clara e escura, para plataforma de e‑commerce com integração de estoque local, fornecedores e marketplaces. Projeto gerado a partir do plano em `../CONVERSAO.md` e estruturado para expansão por features.

### Como rodar
- Windows (desktop):
  - Requisitos: Flutter 3.22+, Dart 3+, Visual Studio com C++ Desktop.
  - Comandos:
    - `flutter pub get`
    - `flutter run -d windows`
- Android:
  - Requisitos: Android SDK 34+, emulador ou dispositivo físico, JDK 17.
  - Comandos:
    - `flutter pub get`
    - `flutter run -d android`

### Principais decisões
- Material 3, modo claro/escuro automático (`ThemeMode.system`).
- Navegação declarativa com `go_router` e shell adaptativo (`NavigationBar`/`NavigationRail`).
- Gerência de estado com Riverpod.
- Dependências: `go_router`, `flutter_riverpod`, `dio`, `cached_network_image`, `qr_flutter`.

### Estrutura inicial
- `lib/main.dart`: App, temas, rotas e scaffold adaptativo.
- `lib/core/theme/app_theme.dart`: Tema centralizado (extensível por tokens).

### Roadmap (com base em ../CONVERSAO.md)
- Fundação: modelos (Product/Client/Sale) + storage local (Drift/Hive) + rotas.
- PDV/Recibos/PIX: UI de carrinho, totais, QR e recibo temático.
- Sync/Integrações: WooCommerce REST via `dio` e endpoints n8n.
- Fretes: Correios/Melhor Envio.
- Dash: cards e gráficos (Syncfusion/Charts), testes e build.

### Documentação oficial
Consulte `../Flutterdocs.json` (índice de links oficiais do Flutter e pacotes recomendados).

# estoque_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
