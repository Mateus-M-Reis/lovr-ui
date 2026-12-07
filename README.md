# UI

[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)
[![LÖVR](https://img.shields.io/badge/L%C3%96VR-0.19-blue.svg)](https://lovr.org)

World-space widget kit for [LÖVR](https://lovr.org), built for Poder da Planta's
spirituality apps — and open for anyone to use.

Repository: <https://github.com/Mateus-M-Reis/lovr-ui>

**English** | [Português](README.pt-BR.md)

- Rounded panels drawn with an SDF shader
- Wrapped text, TTF fonts and alignment
- Buttons, −/+ controls, toggles, sliders, progress bars and tabs
- Vertical layout that grows with content
- Works with a mouse (desktop) and controller rays (VR)
- Configurable theme: colors, fonts, scales, radius and spacing
- No required assets: the default theme uses LÖVR's built-in font

MIT License. Version 0.2.1. Tested with LÖVR 0.19.

![UI example](docs/example.png)

## Installation

As a submodule, inside a LÖVR project:

```bash
git submodule add https://github.com/Mateus-M-Reis/lovr-ui.git libs/ui
```

Or copy/clone the folder into `libs/ui` and use:

```lua
local UI = require('libs.ui')
```

The library discovers its own prefix from the module name, so it also works as
a standalone folder:

```lua
local UI = require('ui')
```

Nothing is copied at runtime: LÖVR only sees the project folder, so `libs/ui`
(or `ui/`) must live inside it.

## Example

```bash
cd libs/ui/example
./setup.sh     # creates the libs/ui -> ../.. symlink
lovr .
```

The example uses only the default font and demonstrates a panel, buttons, a
control, a slider, tabs and mouse interaction. On Windows, copy the library
folder to `example/libs/ui` instead of using the symlink.

## Usage

```lua
local UI = require('libs.ui')

function lovr.load()
  UI.definirTema(UI.Tema.new({
    fontes = {
      titulo = lovr.graphics.newFont('assets/NotoSerif-Regular.ttf', 96),
      corpo = lovr.graphics.newFont('assets/NotoSans-Regular.ttf', 64),
      hebraico = lovr.graphics.newFont('assets/NotoSansHebrew-Regular.ttf', 64)
    },
    cores = { ouro = '#e6c47a', painel = '#0e0e19' }
  }))

  painel = UI.Painel.new({ w = 1.0, h = 1.0, pos = vector(0, 1.5, -1.6) })
  painel:titulo('UI')
  painel:subtitulo('world-space widgets')
  painel:texto('A panel with text, buttons and controls.')
  painel:botao('Do something', function() print('hi') end, { destaque = true })
  painel:finalizar()
end

function lovr.draw(pass)
  pass:setViewPose(1, mat4():translate(0, 1.5, 0))
  pass:setProjection('perspective', math.rad(55))
  painel:desenhar(pass)
end
```

## Interaction

```lua
-- every frame, with a world-space ray
local hit = painel:apontar(origin, direction)  -- updates hover
if hit and buttonPressed then
  painel:clicar()                             -- fires the action under the cursor
end
```

The panel also exposes `intersecao(origin, direction)` (returns x, y, t in local
space) and `atualizar(dt)` for the fade.

## Widgets

| Method | Description |
|---|---|
| `titulo(text, opts)` | title using the title font |
| `subtitulo(text, opts)` | highlight line |
| `texto(text, opts)` | wrapped paragraph |
| `rotulo(text, opts)` | small uppercase label |
| `hebraico(text, opts)` | text with the `hebraico` font, right-aligned |
| `hebraicoCanto(text, opts)` | same, anchored to the top-right corner |
| `divisor()` | horizontal rule |
| `espaco(height)` | vertical spacing |
| `botao(label, action, opts)` | button; `opts.destaque`, `opts.altura`, `opts.escala` |
| `controle(label, value, minus, plus)` | row with − / value / + |
| `alternar(label, value, onChange)` | toggle |
| `slider(label, value, min, max, onChange)` | clickable track |
| `barra(fraction, opts)` | progress bar |
| `abas(items, active, onChange)` | horizontal tabs |
| `campo(label, value, onChange, opts)` | text field (typed with the keyboard) |
| `grade(items, columns, onClick, opts)` | key/button grid; `opts.selecionado(item)` highlights |
| `botaoFechar(action)` | × in the top-right corner |
| `finalizar()` | fit the panel height to its content |
| `desenhar(pass)` | draw the panel |

## Text input

The field uses the system keyboard. Forward the LÖVR events:

```lua
function lovr.textinput(text)
  painel:textoDigitado(text)
end

function lovr.keypressed(key)
  if painel:tecla(key) then return end
  -- other shortcuts
end
```

Click a field to focus it; `Enter` confirms and `Backspace` deletes
(UTF-8 aware).

## Theme

```lua
UI.definirTema(UI.Tema.new({
  fontes = { titulo = titleFont, corpo = bodyFont, hebraico = hebrewFont },
  escala = { titulo = 0.066, texto = 0.026, rotulo = 0.02 },
  cores  = { painel = '#0e0e19', borda = '#4a3f6b', ouro = '#e6c47a' },
  raio = 0.045, pad = 0.055, gap = 0.008
}))
```

Colors can be hex (`'#rrggbb'`) or linear tables `{r, g, b, a}`.
`tema:cor(name, alpha)` returns a table ready for `pass:setColor` or `opts.cor`.

## Responsiveness

`UI.distancia(width, height, fov, margin)` returns the distance at which a panel
fits entirely on screen (taking the current aspect ratio into account). Use it
after `finalizar()`:

```lua
painel:finalizar()
local d = UI.distancia(painel.w, painel.h, 55, 0.05)
painel.pos = camera + forward * math.max(1.3, d)
```

## Limitations

- No scrolling: the panel grows to fit its content. Content larger than the
  screen must be split into pages or tabs.
- The slider responds to clicks (not continuous dragging) in this version.

## Compatibility

- Target: **LÖVR 0.19** (desktop and VR).
- LÖVR 0.18 is not drop-in: temporary vectors and the projection API differ.
- No external dependencies; LÖVR's default font is used when no font is
  configured.

## Contributing

Issues and pull requests are welcome. Keep the code style, run
`tools/check.sh` and describe the change in `CHANGELOG.md`.

## License

MIT. See [`LICENSE`](LICENSE).
