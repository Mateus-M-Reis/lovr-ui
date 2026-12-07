# Changelog

## 0.2.1 — 2026-12-07

- Requires independentes de caminho: `require('libs.ui')` ou `require('ui')`.
- Repositório standalone com exemplo executável, `.gitignore` e script de teste.
- README com instalação, exemplo e compatibilidade.

## 0.2.0 — 2026-12-07

- Novo widget `campo`: entrada de texto com caret, placeholder e backspace UTF-8.
- `Painel:textoDigitado` e `Painel:tecla` para encaminhar eventos do teclado.
- `Painel:grade` para teclados virtuais e grades de teclas.
- `UI.distancia` para posicionar painéis conforme o aspecto da tela.
- `slider` com formatação customizada (`opts.formato`).
- `grade` com estado de seleção (`opts.selecionado`).

## 0.1.0 — 2026-12-07

- Extraído do app de Cabala (`kabbalah-vr`).
- Painel com layout vertical, Shader SDF e texto com quebra automática.
- Widgets: título, subtítulo, texto, rótulo, divisor, botão, controle −/+,
  alternador, slider, barra e abas.
- Tema configurável (cores, fontes, escalas, raio, espaçamento).
- Interação por raio (mouse ou controlador) com hover e clique.
