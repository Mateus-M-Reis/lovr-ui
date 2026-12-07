-- UI — painel em espaço de mundo com layout vertical, texto, botões,
-- controles, alternadores, sliders, barras e abas.
-- Licença MIT.

local MOD = ...
local prefixo = MOD:match('^(.*)%.[^.]+$') or MOD
local Tema = require(prefixo .. '.tema')
local util = require(prefixo .. '.util')

local Painel = {}
Painel.__index = Painel

local shader
local temaPadrao = Tema.new({})

local function obterShader()
  if not shader then
    shader = lovr.graphics.newShader([[
      vec4 lovrmain() {
        return DefaultPosition;
      }
    ]], [[
      uniform vec2 uSize;
      uniform float uRadius;
      uniform float uBorderWidth;
      uniform vec4 uFill;
      uniform vec4 uBorder;

      float sdRoundRect(vec2 p, vec2 b, float r) {
        vec2 q = abs(p) - b + vec2(r);
        return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r;
      }

      vec4 lovrmain() {
        vec2 p = (UV - 0.5) * uSize;
        float d = sdRoundRect(p, uSize * 0.5, uRadius);
        float aa = max(fwidth(d) * 1.2, 0.0004);
        float dentro = 1.0 - smoothstep(-aa, aa, d);
        float interno = 1.0 - smoothstep(-aa, aa, d + uBorderWidth);
        vec3 rgb = mix(uBorder.rgb, uFill.rgb, interno);
        float alfa = mix(uBorder.a, uFill.a, interno);
        return vec4(rgb, alfa * dentro);
      }
    ]])
  end
  return shader
end

local function corComOpacidade(c, op)
  return { c[1], c[2], c[3], (c[4] or 1) * op }
end

local function linhasDe(texto, fonte, largura, escala)
  if largura <= 0 then return { texto } end
  return fonte:getLines(texto, largura / escala)
end

function Painel.definirTema(t)
  temaPadrao = t
end

function Painel.temaPadrao()
  return temaPadrao
end

function Painel.new(o)
  o = o or {}
  local p = setmetatable({}, Painel)
  p.tema = o.tema or temaPadrao
  p.w = o.w or 1.1
  p.h = o.h or 1.3
  p.pos = o.pos or vector(0, 1.5, -1.6)
  p.yaw = o.yaw or 0
  p.pad = o.pad or p.tema.pad
  p.gap = o.gap or p.tema.gap
  p.elementos = {}
  p.hover = nil
  p.areaHover = nil
  p.opacidade = 0
  p.visivel = true
  p.cy = p.h / 2 - p.pad
  return p
end

function Painel:limpar()
  self.elementos = {}
  self.hover = nil
  self.areaHover = nil
  self.cy = self.h / 2 - self.pad
  return self
end

function Painel:larguraTexto()
  return self.w - self.pad * 2
end

function Painel:_empilhar(el)
  el.topo = self.cy
  el.altura = el.altura or 0
  el.gap = el.gap or self.gap
  self.cy = self.cy - el.altura - el.gap
  self.elementos[#self.elementos + 1] = el
  return el
end

-- Widgets ----------------------------------------------------------------

function Painel:titulo(texto, opts)
  opts = opts or {}
  local fonte = self.tema:fonte('titulo')
  local escala = opts.escala or self.tema.escala.titulo
  local largura = self:larguraTexto()
  local linhas = linhasDe(texto, fonte, largura, escala)
  local altura = #linhas * fonte:getHeight() * escala * 1.08
  return self:_empilhar({
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('texto'), wrap = largura / escala,
    altura = altura, gap = 0.018, linhas = linhas
  })
end

function Painel:subtitulo(texto, opts)
  opts = opts or {}
  local fonte = self.tema:fonte('corpo')
  local escala = opts.escala or self.tema.escala.subtitulo
  local largura = self:larguraTexto()
  local linhas = linhasDe(texto, fonte, largura, escala)
  local altura = #linhas * fonte:getHeight() * escala * 1.15
  return self:_empilhar({
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('ouro'), wrap = largura / escala,
    altura = altura, gap = 0.006, linhas = linhas
  })
end

function Painel:texto(texto, opts)
  opts = opts or {}
  local fonte = opts.fonte or self.tema:fonte('corpo')
  local escala = opts.escala or self.tema.escala.texto
  local largura = self:larguraTexto()
  local linhas = linhasDe(texto, fonte, largura, escala)
  local altura = #linhas * fonte:getHeight() * escala * 1.18
  return self:_empilhar({
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('textoSuave'), wrap = largura / escala,
    altura = altura, gap = opts.gap or 0.008, linhas = linhas
  })
end

function Painel:rotulo(texto, opts)
  opts = opts or {}
  local fonte = self.tema:fonte('corpo')
  local escala = opts.escala or self.tema.escala.rotulo
  local largura = self:larguraTexto()
  local linhas = linhasDe(texto, fonte, largura, escala)
  local altura = #linhas * fonte:getHeight() * escala * 1.15
  return self:_empilhar({
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('textoSuave'), wrap = largura / escala,
    altura = altura, gap = 0.004, linhas = linhas
  })
end

function Painel:hebraico(texto, opts)
  opts = opts or {}
  local fonte = self.tema:fonte('hebraico')
  local escala = opts.escala or self.tema.escala.hebraico
  return self:_empilhar({
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('ouroClaro'), wrap = 0,
    altura = fonte:getHeight() * escala * 1.1, gap = 0.004,
    halign = 'right'
  })
end

-- Texto alinhado à direita, ancorado no canto superior direito do painel.
function Painel:hebraicoCanto(texto, opts)
  opts = opts or {}
  local fonte = self.tema:fonte('hebraico')
  local escala = opts.escala or 0.075
  local el = {
    tipo = 'texto', texto = texto, fonte = fonte, escala = escala,
    cor = opts.cor or self.tema:cor('ouroClaro'), wrap = 0,
    altura = fonte:getHeight() * escala,
    topo = self.h / 2 - self.pad + (opts.deslocar or 0.012),
    gap = 0, halign = 'right'
  }
  self.elementos[#self.elementos + 1] = el
  return el
end

function Painel:espaco(altura)
  return self:_empilhar({ tipo = 'espaco', altura = altura or 0.01, gap = 0 })
end

function Painel:divisor()
  return self:_empilhar({ tipo = 'divisor', altura = 0.012, gap = 0.008 })
end

function Painel:botao(rotulo, acao, opts)
  opts = opts or {}
  local altura = opts.altura or 0.062
  local el = {
    tipo = 'botao', texto = rotulo, acao = acao, altura = altura,
    destaque = opts.destaque, gap = opts.gap or 0.01,
    escala = opts.escala or self.tema.escala.botao
  }
  self:_empilhar(el)
  el.rect = { x = 0, y = el.topo - altura / 2, w = self:larguraTexto(), h = altura }
  return el
end

function Painel:controle(rotulo, valor, aoMenos, aoMais)
  local altura = 0.062
  local el = {
    tipo = 'controle', rotulo = rotulo, valor = tostring(valor), altura = altura,
    gap = 0.006, areas = {}
  }
  self:_empilhar(el)
  local meia = self:larguraTexto() / 2
  el.areas[1] = { x = meia - 0.115, y = el.topo - altura / 2, w = 0.055, h = 0.05, acao = aoMenos, rotulo = '−' }
  el.areas[2] = { x = meia - 0.045, y = el.topo - altura / 2, w = 0.055, h = 0.05, acao = aoMais, rotulo = '+' }
  el.valorX = meia - 0.08
  return el
end

-- Interruptor de liga/desliga.
function Painel:alternar(rotulo, valor, aoMudar)
  local altura = 0.058
  local el = {
    tipo = 'alternar', rotulo = rotulo, valor = valor and true or false,
    altura = altura, gap = 0.006
  }
  self:_empilhar(el)
  el.area = {
    x = 0, y = el.topo - altura / 2, w = self:larguraTexto(), h = altura,
    acao = function() aoMudar(not el.valor) end
  }
  return el
end

-- Slider clicável (clique na trilha define o valor).
function Painel:slider(rotulo, valor, minimo, maximo, aoMudar, opts)
  opts = opts or {}
  local altura = 0.058
  local el = {
    tipo = 'slider', rotulo = rotulo, valor = valor, minimo = minimo or 0,
    maximo = maximo or 1, altura = altura, gap = 0.006, formato = opts.formato
  }
  self:_empilhar(el)
  local meia = self:larguraTexto() / 2
  el.track = { x = meia - 0.16, y = el.topo - altura / 2, w = 0.24, h = 0.02 }
  el.area = {
    x = el.track.x, y = el.track.y, w = el.track.w, h = 0.05,
    acao = function(x)
      local t = util.clamp((x - (el.track.x - el.track.w / 2)) / el.track.w, 0, 1)
      aoMudar(el.minimo + (el.maximo - el.minimo) * t)
    end
  }
  return el
end

function Painel:barra(fracao, opts)
  opts = opts or {}
  local altura = opts.altura or 0.018
  return self:_empilhar({
    tipo = 'barra', fracao = util.clamp(fracao or 0, 0, 1), altura = altura,
    gap = 0.01, cor = opts.cor
  })
end

-- Campo de texto (digitado pelo teclado do sistema).
function Painel:campo(rotulo, valor, aoMudar, opts)
  opts = opts or {}
  local altura = opts.altura or 0.062
  local el = {
    tipo = 'campo', rotulo = rotulo, valor = valor or '',
    aoMudar = aoMudar, altura = altura, gap = 0.006,
    multilinha = opts.multilinha, placeholder = opts.placeholder or rotulo
  }
  self:_empilhar(el)
  el.rect = { x = 0, y = el.topo - altura / 2, w = self:larguraTexto(), h = altura }
  return el
end

-- Grade de teclas/botões (teclado virtual, tiles).
function Painel:grade(itens, colunas, aoClicar, opts)
  opts = opts or {}
  local gap = opts.gap or 0.005
  local teclaH = opts.altura or 0.045
  local largura = self:larguraTexto()
  colunas = math.max(colunas or 6, 1)
  local colW = (largura - gap * (colunas - 1)) / colunas
  local linhas = math.ceil(#itens / colunas)
  local altura = linhas * teclaH + (linhas - 1) * gap
  local el = {
    tipo = 'grade', itens = itens, colunas = colunas, colW = colW,
    teclaH = teclaH, gap = gap, altura = altura, areas = {},
    escala = opts.escala or 0.02, selecionado = opts.selecionado
  }
  self:_empilhar(el)
  for i, item in ipairs(itens) do
    local col = (i - 1) % colunas
    local row = math.floor((i - 1) / colunas)
    local x = -largura / 2 + col * (colW + gap) + colW / 2
    local y = el.topo - row * (teclaH + gap) - teclaH / 2
    el.areas[i] = {
      x = x, y = y, w = colW, h = teclaH,
      acao = function() aoClicar(item) end,
      rotulo = item
    }
  end
  return el
end

function Painel:abas(itens, ativo, aoMudar)
  local altura = 0.05
  local el = { tipo = 'abas', itens = itens, ativo = ativo, altura = altura, gap = 0.008, areas = {} }
  self:_empilhar(el)
  local largura = self:larguraTexto()
  local passo = largura / #itens
  for i, item in ipairs(itens) do
    el.areas[i] = {
      x = -largura / 2 + passo * (i - 0.5),
      y = el.topo - altura / 2,
      w = passo - 0.006,
      h = altura,
      acao = function() aoMudar(i) end,
      indice = i
    }
  end
  return el
end

function Painel:botaoFechar(acao)
  self.fechar = { acao = acao }
  return self
end

-- Ajusta a altura ao conteúdo e re-centraliza os elementos.
function Painel:finalizar()
  local topoAntigo = self.h / 2 - self.pad
  local usado = (topoAntigo - self.cy) + self.pad
  local novoH = math.max(usado + 0.030, 0.18)
  local desloc = (novoH / 2 - self.pad) - topoAntigo
  for _, el in ipairs(self.elementos) do
    el.topo = el.topo + desloc
    if el.rect then el.rect.y = el.rect.y + desloc end
    if el.area then el.area.y = el.area.y + desloc end
    if el.track then el.track.y = el.track.y + desloc end
    if el.areas then
      for _, a in ipairs(el.areas) do a.y = a.y + desloc end
    end
  end
  self.h = novoH
  return self
end

-- Interação --------------------------------------------------------------

function Painel:intersecao(origem, direcao)
  return util.raioPainel(origem, direcao, self.pos, self.yaw, self.w, self.h)
end

function Painel:apontar(origem, direcao)
  local x, y = self:intersecao(origem, direcao)
  if not x then
    self.areaHover = nil
    self.hover = nil
    return false
  end
  self.hover = { x = x, y = y }
  self.areaHover = nil

  local fecharArea = { x = self.w / 2 - self.pad * 0.6, y = self.h / 2 - self.pad * 0.6, w = 0.05, h = 0.05 }
  if self.fechar and util.dentro(fecharArea, x, y) then
    self.areaHover = self.fechar
    return true
  end

  for i = #self.elementos, 1, -1 do
    local el = self.elementos[i]
    if el.tipo == 'botao' and util.dentro(el.rect, x, y) then
      self.areaHover = el
      return true
    elseif el.tipo == 'controle' then
      for _, area in ipairs(el.areas) do
        if util.dentro(area, x, y) then
          self.areaHover = area
          return true
        end
      end
    elseif el.tipo == 'alternar' then
      if util.dentro(el.area, x, y) then
        self.areaHover = el.area
        return true
      end
    elseif el.tipo == 'slider' then
      if util.dentro(el.area, x, y) then
        self.areaHover = el.area
        return true
      end
    elseif el.tipo == 'abas' then
      for _, area in ipairs(el.areas) do
        if util.dentro(area, x, y) then
          self.areaHover = area
          return true
        end
      end
    elseif el.tipo == 'campo' then
      if util.dentro(el.rect, x, y) then
        self.areaHover = el
        return true
      end
    elseif el.tipo == 'grade' then
      for _, area in ipairs(el.areas) do
        if util.dentro(area, x, y) then
          self.areaHover = area
          return true
        end
      end
    end
  end

  return true
end

function Painel:clicar()
  local alvo = self.areaHover
  if not alvo then
    self.campoAtivo = nil
    return false
  end
  if alvo.tipo == 'campo' then
    self.campoAtivo = alvo
    return true
  end
  if alvo.acao then
    alvo.acao(self.hover and self.hover.x, self.hover and self.hover.y)
  end
  return true
end

function Painel:textoDigitado(texto)
  local el = self.campoAtivo
  if not el then return false end
  texto = texto:gsub('[\r\n]', ' ')
  el.valor = el.valor .. texto
  if el.aoMudar then el.aoMudar(el.valor) end
  return true
end

function Painel:tecla(tecla)
  local el = self.campoAtivo
  if not el then return false end
  if tecla == 'backspace' then
    el.valor = util.removerUltimo(el.valor)
    if el.aoMudar then el.aoMudar(el.valor) end
    return true
  elseif tecla == 'return' or tecla == 'kpenter' then
    self.campoAtivo = nil
    return true
  end
  return false
end

function Painel:atualizar(dt)
  local alvo = self.visivel and 1 or 0
  self.opacidade = util.aprox(self.opacidade, alvo, 14, dt)
end

-- Desenho ----------------------------------------------------------------

function Painel:desenhar(pass)
  if self.opacidade < 0.01 then return end
  local op = self.opacidade
  local t = self.tema
  local sh = obterShader()

  pass:push()
  pass:translate(self.pos)
  pass:rotate(self.yaw, 0, 1, 0)

  -- Halo
  pass:setShader(sh)
  pass:setBlendMode('add')
  pass:setDepthWrite(false)
  pass:send('uSize', { self.w + 0.05, self.h + 0.05 })
  pass:send('uRadius', 0.055)
  pass:send('uBorderWidth', 0.008)
  pass:send('uFill', { 0, 0, 0, 0 })
  pass:send('uBorder', corComOpacidade(t:cor('violeta'), 0.07 * op))
  pass:plane(0, 0, -0.002, self.w + 0.05, self.h + 0.05)
  pass:setBlendMode('alpha')
  pass:setDepthWrite(true)

  -- Fundo
  pass:send('uSize', { self.w, self.h })
  pass:send('uRadius', t.raio)
  pass:send('uBorderWidth', 0.0025)
  pass:send('uFill', corComOpacidade(t:cor('painel'), 1.0 * op))
  pass:send('uBorder', corComOpacidade(t:cor('borda'), 0.95 * op))
  pass:plane(0, 0, 0, self.w, self.h)

  -- Formas dos widgets
  for _, el in ipairs(self.elementos) do
    if el.tipo == 'botao' then
      local hov = (self.areaHover == el) or el.destaque
      pass:send('uSize', { el.rect.w, el.rect.h })
      pass:send('uRadius', 0.012)
      pass:send('uBorderWidth', 0.0018)
      pass:send('uFill', corComOpacidade(t:cor('painelClaro'), 0.9 * op))
      pass:send('uBorder', corComOpacidade(hov and t:cor('ouro') or t:cor('borda'), (hov and 1 or 0.7) * op))
      pass:plane(el.rect.x, el.rect.y, 0.0015, el.rect.w, el.rect.h)
    elseif el.tipo == 'controle' then
      pass:send('uSize', { self:larguraTexto(), el.altura })
      pass:send('uRadius', 0.010)
      pass:send('uBorderWidth', 0.001)
      pass:send('uFill', corComOpacidade(t:cor('painelClaro'), 0.55 * op))
      pass:send('uBorder', corComOpacidade(t:cor('borda'), 0.35 * op))
      pass:plane(0, el.topo - el.altura / 2, 0.0012, self:larguraTexto(), el.altura)
      for _, area in ipairs(el.areas) do
        local hov = (self.areaHover == area)
        pass:send('uSize', { area.w, area.h })
        pass:send('uRadius', 0.008)
        pass:send('uBorderWidth', 0.0012)
        pass:send('uFill', corComOpacidade(t:cor('painel'), 0.9 * op))
        pass:send('uBorder', corComOpacidade(hov and t:cor('ouro') or t:cor('borda'), (hov and 1 or 0.6) * op))
        pass:plane(area.x, area.y, 0.0018, area.w, area.h)
      end
    elseif el.tipo == 'alternar' then
      local y = el.topo - el.altura / 2
      local px = self:larguraTexto() / 2 - 0.045
      pass:send('uSize', { 0.09, 0.04 })
      pass:send('uRadius', 0.02)
      pass:send('uBorderWidth', 0.0015)
      pass:send('uFill', corComOpacidade(el.valor and t:cor('sucesso') or t:cor('painel'), 0.85 * op))
      pass:send('uBorder', corComOpacidade(t:cor('borda'), 0.8 * op))
      pass:plane(px, y, 0.0015, 0.09, 0.04)
      pass:send('uSize', { 0.03, 0.03 })
      pass:send('uRadius', 0.015)
      pass:send('uFill', corComOpacidade(t:cor('texto'), 0.95 * op))
      pass:send('uBorder', { 0, 0, 0, 0 })
      pass:plane(px + (el.valor and 0.022 or -0.022), y, 0.002, 0.03, 0.03)
    elseif el.tipo == 'slider' then
      local y = el.topo - el.altura / 2
      pass:send('uSize', { el.track.w, el.track.h })
      pass:send('uRadius', 0.009)
      pass:send('uBorderWidth', 0.001)
      pass:send('uFill', corComOpacidade(t:cor('painelClaro'), 0.9 * op))
      pass:send('uBorder', corComOpacidade(t:cor('borda'), 0.7 * op))
      pass:plane(el.track.x, y, 0.0015, el.track.w, el.track.h)
      local frac = (el.maximo > el.minimo)
        and util.clamp((el.valor - el.minimo) / (el.maximo - el.minimo), 0, 1) or 0
      local cheio = math.max(el.track.w * frac, 0.001)
      pass:send('uSize', { cheio, el.track.h })
      pass:send('uFill', corComOpacidade(t:cor('ouro'), 0.9 * op))
      pass:send('uBorder', { 0, 0, 0, 0 })
      pass:plane(el.track.x - el.track.w / 2 + cheio / 2, y, 0.0018, cheio, el.track.h)
      pass:send('uSize', { 0.028, 0.028 })
      pass:send('uRadius', 0.014)
      pass:send('uFill', corComOpacidade(t:cor('ouroClaro'), 0.95 * op))
      pass:plane(el.track.x - el.track.w / 2 + el.track.w * frac, y, 0.0022, 0.028, 0.028)
    elseif el.tipo == 'barra' then
      local y = el.topo - el.altura / 2
      local largura = self:larguraTexto()
      pass:send('uSize', { largura, el.altura })
      pass:send('uRadius', el.altura / 2)
      pass:send('uBorderWidth', 0.001)
      pass:send('uFill', corComOpacidade(t:cor('painelClaro'), 0.8 * op))
      pass:send('uBorder', corComOpacidade(t:cor('borda'), 0.5 * op))
      pass:plane(0, y, 0.0015, largura, el.altura)
      local cheio = math.max(largura * el.fracao, 0.001)
      pass:send('uSize', { cheio, el.altura })
      pass:send('uFill', corComOpacidade(el.cor or t:cor('ouro'), 0.9 * op))
      pass:send('uBorder', { 0, 0, 0, 0 })
      pass:plane(-largura / 2 + cheio / 2, y, 0.0018, cheio, el.altura)
    elseif el.tipo == 'campo' then
      local ativo = (self.campoAtivo == el)
      pass:send('uSize', { el.rect.w, el.rect.h })
      pass:send('uRadius', 0.010)
      pass:send('uBorderWidth', 0.0015)
      pass:send('uFill', corComOpacidade(t:cor('painelClaro'), 0.85 * op))
      pass:send('uBorder', corComOpacidade(ativo and t:cor('ouro') or t:cor('borda'), (ativo and 1 or 0.6) * op))
      pass:plane(el.rect.x, el.rect.y, 0.0015, el.rect.w, el.rect.h)
    elseif el.tipo == 'grade' then
      for _, area in ipairs(el.areas) do
        local hov = (self.areaHover == area)
        local sel = el.selecionado and el.selecionado(area.rotulo)
        local preenchimento = (hov or sel) and t:cor('painelClaro') or t:cor('painel')
        pass:send('uSize', { area.w, area.h })
        pass:send('uRadius', 0.007)
        pass:send('uBorderWidth', sel and 0.002 or 0.0012)
        pass:send('uFill', corComOpacidade(preenchimento, 0.92 * op))
        pass:send('uBorder', corComOpacidade((hov or sel) and t:cor('ouro') or t:cor('borda'),
          ((hov or sel) and 1 or 0.55) * op))
        pass:plane(area.x, area.y, 0.0015, area.w, area.h)
      end
    elseif el.tipo == 'abas' then
      for _, area in ipairs(el.areas) do
        local ativo = (area.indice == el.ativo)
        pass:send('uSize', { area.w, area.h })
        pass:send('uRadius', 0.010)
        pass:send('uBorderWidth', 0.0015)
        pass:send('uFill', corComOpacidade(ativo and t:cor('painelClaro') or t:cor('painel'), 0.9 * op))
        pass:send('uBorder', corComOpacidade(ativo and t:cor('ouro') or t:cor('borda'), (ativo and 1 or 0.5) * op))
        pass:plane(area.x, area.y, 0.0015, area.w, area.h)
      end
    end
  end

  pass:setShader()

  -- Textos
  local x0 = -self.w / 2 + self.pad
  pass:setColor(1, 1, 1, 1)
  for _, el in ipairs(self.elementos) do
    if el.tipo == 'texto' then
      local c = corComOpacidade(el.cor, op)
      pass:setFont(el.fonte)
      pass:setColor(c[1], c[2], c[3], c[4])
      local x = x0
      local halign = 'left'
      if el.halign == 'right' then
        x = self.w / 2 - self.pad
        halign = 'right'
      end
      pass:text(el.texto, x, el.topo, 0.003, el.escala, 0, 0, 1, 0, el.wrap, halign, 'top')
    elseif el.tipo == 'botao' then
      local cor = el.destaque and t:cor('ouroClaro') or t:cor('texto')
      local c = corComOpacidade(cor, op)
      pass:setFont(t:fonte("corpo"))
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(el.texto, el.rect.x, el.rect.y, 0.004, el.escala, 0, 0, 1, 0, 0, 'center', 'middle')
    elseif el.tipo == 'controle' then
      local c = corComOpacidade(t:cor('texto'), op)
      pass:setFont(t:fonte("corpo"))
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(el.rotulo, x0, el.topo - el.altura / 2, 0.004, t.escala.subtitulo, 0, 0, 1, 0, 0, 'left', 'middle')
      pass:text(el.valor, el.valorX, el.topo - el.altura / 2, 0.004, t.escala.subtitulo, 0, 0, 1, 0, 0, 'right', 'middle')
      for _, area in ipairs(el.areas) do
        local ch = corComOpacidade(t:cor(self.areaHover == area and 'ouroClaro' or 'textoSuave'), op)
        pass:setColor(ch[1], ch[2], ch[3], ch[4])
        pass:text(area.rotulo, area.x, area.y, 0.004, 0.032, 0, 0, 1, 0, 0, 'center', 'middle')
      end
    elseif el.tipo == 'alternar' then
      local c = corComOpacidade(t:cor('texto'), op)
      pass:setFont(t:fonte("corpo"))
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(el.rotulo, x0, el.topo - el.altura / 2, 0.004, t.escala.subtitulo, 0, 0, 1, 0, 0, 'left', 'middle')
    elseif el.tipo == 'slider' then
      local c = corComOpacidade(t:cor('texto'), op)
      pass:setFont(t:fonte("corpo"))
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(el.rotulo, x0, el.topo - el.altura / 2, 0.004, t.escala.subtitulo, 0, 0, 1, 0, 0, 'left', 'middle')
      local frac = (el.maximo > el.minimo)
        and util.clamp((el.valor - el.minimo) / (el.maximo - el.minimo), 0, 1) or 0
      local textoValor = el.formato and el.formato(el.valor)
        or string.format('%d%%', math.floor(frac * 100 + 0.5))
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(textoValor,
        self:larguraTexto() / 2 - 0.02, el.topo - el.altura / 2, 0.004,
        t.escala.rotulo, 0, 0, 1, 0, 0, 'right', 'middle')
    elseif el.tipo == 'campo' then
      local x0campo = el.rect.x - el.rect.w / 2 + 0.012
      local y0campo = el.rect.y + el.rect.h / 2 - 0.010
      local larguraCampo = el.rect.w - 0.024
      local escala = t.escala.texto
      local fonte = t:fonte('corpo')
      local vazio = (el.valor == '')
      local texto = vazio and (el.placeholder or '') or el.valor
      local c = corComOpacidade(vazio and t:cor('textoFraco') or t:cor('texto'), op)
      local valign = el.multilinha and 'top' or 'middle'
      local yTexto = el.multilinha and y0campo or el.rect.y
      pass:setFont(fonte)
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:text(texto, x0campo, yTexto, 0.004, escala, 0, 0, 1, 0,
        larguraCampo / escala, 'left', valign)

      if self.campoAtivo == el and math.sin(lovr.timer.getTime() * 5) > -0.3 then
        local linhas = fonte:getLines(el.valor, larguraCampo / escala)
        local ultima = linhas[#linhas] or ''
        local larguraUltima = fonte:getWidth(ultima) * escala
        local alturaLinha = fonte:getHeight() * escala * 1.05
        local yLinha = el.multilinha and (y0campo - (#linhas - 1) * alturaLinha) or el.rect.y
        local xCaret = x0campo + larguraUltima
        local ouro = t:cor('ouroClaro')
        pass:setColor(ouro[1], ouro[2], ouro[3], 0.9 * op)
        pass:plane(xCaret, yLinha - escala * 0.55, 0.0045, 0.0015, escala * 1.1)
      end
    elseif el.tipo == 'grade' then
      pass:setFont(t:fonte('corpo'))
      for _, area in ipairs(el.areas) do
        local sel = el.selecionado and el.selecionado(area.rotulo)
        local c = corComOpacidade(sel and t:cor('ouroClaro') or t:cor('texto'), op)
        pass:setColor(c[1], c[2], c[3], c[4])
        pass:text(area.rotulo, area.x, area.y, 0.004, el.escala, 0, 0, 1, 0, 0, 'center', 'middle')
      end
    elseif el.tipo == 'abas' then
      for i, area in ipairs(el.areas) do
        local ativo = (area.indice == el.ativo)
        local c = corComOpacidade(ativo and t:cor('ouroClaro') or t:cor('textoSuave'), op)
        pass:setFont(t:fonte("corpo"))
        pass:setColor(c[1], c[2], c[3], c[4])
        pass:text(el.itens[i], area.x, area.y, 0.004, t.escala.rotulo * 1.2, 0, 0, 1, 0, 0, 'center', 'middle')
      end
    elseif el.tipo == 'divisor' then
      local c = corComOpacidade(t:cor('borda'), 0.8 * op)
      pass:setColor(c[1], c[2], c[3], c[4])
      pass:plane(0, el.topo - el.altura / 2, 0.002, self:larguraTexto(), 0.0012)
    end
  end

  if self.fechar then
    local c = corComOpacidade(self.areaHover == self.fechar and t:cor('ouro') or t:cor('textoSuave'), op)
    pass:setColor(c[1], c[2], c[3], c[4])
    pass:setFont(t:fonte("corpo"))
    pass:text('×', self.w / 2 - self.pad * 0.6, self.h / 2 - self.pad * 0.6, 0.004, 0.04, 0, 0, 1, 0, 0, 'center', 'middle')
  end

  pass:pop()
end

return Painel
