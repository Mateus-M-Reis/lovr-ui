# UI

[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-yellow.svg)](LICENSE)
[![LÖVR](https://img.shields.io/badge/L%C3%96VR-0.19-blue.svg)](https://lovr.org)

Kit de widgets em espaço de mundo para [LÖVR](https://lovr.org), feito para os
apps de espiritualidade do estúdio Poder da Planta — e aberto para quem quiser
usar.

Repositório: <https://github.com/Mateus-M-Reis/lovr-ui>

- Painéis com cantos arredondados desenhados por shader SDF
- Texto com quebra automática, fontes TTF e alinhamentos
- Botões, controles −/+, alternadores, sliders, barras e abas
- Layout vertical que cresce com o conteúdo
- Funciona com mouse (desktop) e com raios de controlador (VR)
- Tema configurável: cores, fontes, escalas, raio e espaçamentos
- Sem assets obrigatórios: com o tema padrão usa a fonte embutida do LÖVR

Licença MIT. Versão 0.2.1. Testado com LÖVR 0.19.

## English

World-space widget kit for LÖVR: SDF panels, wrapped text, buttons, sliders,
tabs, text fields, virtual keyboards and responsive panel distance. MIT.
Portuguese docs below; runnable example in `example/`.

![Exemplo da UI](docs/example.png)

## Instalação

Como submódulo, dentro de um projeto LÖVR:

```bash
git submodule add https://github.com/Mateus-M-Reis/lovr-ui.git libs/ui
```

Ou copie/clone a pasta para `libs/ui` e use:

```lua
local UI = require('libs.ui')
```

A biblioteca descobre o próprio prefixo a partir do nome do módulo, então
também funciona como pasta independente:

```lua
local UI = require('ui')
```

Nada é copiado em tempo de execução: o LÖVR enxerga apenas a pasta do projeto,
então `libs/ui` (ou `ui/`) precisa estar dentro dele.

## Exemplo

```bash
cd libs/ui/example
./setup.sh     # cria o link libs/ui -> ../..
lovr .
```

O exemplo usa apenas a fonte padrão e mostra painel, botões, controle, slider,
abas e interação por mouse. Em Windows, copie a pasta da biblioteca para
`example/libs/ui` em vez do link.

## Uso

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
  painel:subtitulo('widgets em espaço de mundo')
  painel:texto('Um painel com texto, botões e controles.')
  painel:botao('Fazer algo', function() print('oi') end, { destaque = true })
  painel:finalizar()
end

function lovr.draw(pass)
  pass:setViewPose(1, mat4():translate(0, 1.5, 0))
  pass:setProjection('perspective', math.rad(55))
  painel:desenhar(pass)
end
```

## Interação

```lua
-- a cada frame, com um raio em espaço de mundo
local acertou = painel:apontar(origem, direcao)  -- define o hover
if acertou and botaoPressionado then
  painel:clicar()                                 -- dispara a ação sob o cursor
end
```

O painel também expõe `intersecao(origem, direcao)` (retorna x, y, t no espaço local)
e `atualizar(dt)` para o fade.

## Widgets

| Método | Descrição |
|---|---|
| `titulo(texto, opts)` | título com a fonte de título |
| `subtitulo(texto, opts)` | linha de destaque |
| `texto(texto, opts)` | parágrafo com quebra automática |
| `rotulo(texto, opts)` | rótulo pequeno em caixa alta |
| `hebraico(texto, opts)` | texto com a fonte `hebraico`, alinhado à direita |
| `hebraicoCanto(texto, opts)` | o mesmo, ancorado no canto superior direito |
| `divisor()` | linha horizontal |
| `espaco(altura)` | respiro vertical |
| `botao(rotulo, acao, opts)` | botão; `opts.destaque`, `opts.altura`, `opts.escala` |
| `controle(rotulo, valor, menos, mais)` | linha com − / valor / + |
| `alternar(rotulo, valor, aoMudar)` | interruptor |
| `slider(rotulo, valor, min, max, aoMudar)` | trilha clicável |
| `barra(fracao, opts)` | barra de progresso |
| `abas(itens, ativo, aoMudar)` | abas horizontais |
| `campo(rotulo, valor, aoMudar, opts)` | campo de texto (digitado pelo teclado) |
| `grade(itens, colunas, aoClicar, opts)` | grade de teclas/botões; `opts.selecionado(item)` destaca |
| `botaoFechar(acao)` | × no canto superior direito |
| `finalizar()` | ajusta a altura ao conteúdo |
| `desenhar(pass)` | desenha o painel |

## Entrada de texto

O campo usa o teclado do sistema. Encaminhe os eventos do LÖVR:

```lua
function lovr.textinput(texto)
  painel:textoDigitado(texto)
end

function lovr.keypressed(tecla)
  if painel:tecla(tecla) then return end
  -- demais atalhos
end
```

Clique num campo para ativá-lo; `Enter` confirma e `Backspace` apaga
(respeitando UTF-8).

## Tema

```lua
UI.definirTema(UI.Tema.new({
  fontes = { titulo = fonteTitulo, corpo = fonteCorpo, hebraico = fonteHebraico },
  escala = { titulo = 0.066, texto = 0.026, rotulo = 0.02 },
  cores  = { painel = '#0e0e19', borda = '#4a3f6b', ouro = '#e6c47a' },
  raio = 0.045, pad = 0.055, gap = 0.008
}))
```

Cores podem ser hex (`'#rrggbb'`) ou tabelas lineares `{r, g, b, a}`.
`tema:cor(nome, alfa)` devolve uma tabela pronta para `pass:setColor` ou `opts.cor`.

## Responsividade

`UI.distancia(largura, altura, fov, margem)` devolve a distância em que um painel
cabe inteiro na tela (considerando o aspecto atual). Use depois de `finalizar()`:

```lua
painel:finalizar()
local d = UI.distancia(painel.w, painel.h, 55, 0.05)
painel.pos = camera + forward * math.max(1.3, d)
```

## Limitações

- Sem rolagem: o painel cresce para caber no conteúdo. Conteúdo maior que a tela
  precisa ser dividido em páginas/abas.
- O slider responde a clique (não a arraste contínuo) nesta versão.

## Compatibilidade

- Alvo: **LÖVR 0.19** (desktop e VR).
- O LÖVR 0.18 não é drop-in: vetores temporários e a API de projeção mudam.
- Sem dependências externas; a fonte padrão do LÖVR é usada quando nenhuma
  fonte é configurada.

## Contribuições

Issues e pull requests são bem-vindos. Mantenha o estilo do código, rode
`tools/check.sh` e descreva a mudança no `CHANGELOG.md`.

## Licença

MIT. Veja [`LICENSE`](LICENSE).
