-- UI — tema (cores, fontes, escalas e espaçamentos).
-- Licença MIT.

local MOD = ...
local prefixo = MOD:match('^(.*)%.[^.]+$') or MOD
local util = require(prefixo .. '.util')

local Tema = {}
Tema.__index = Tema

Tema.coresPadrao = {
  painel = '#0e0e19',
  painelClaro = '#161627',
  borda = '#4a3f6b',
  ouro = '#e6c47a',
  ouroClaro = '#f7e6b8',
  violeta = '#8b6cf0',
  texto = '#eae7f5',
  textoSuave = '#a09bbd',
  textoFraco = '#6f6a8c',
  perigo = '#f08a8a',
  sucesso = '#7fe3b0',
  acento = '#8b6cf0'
}

Tema.escalaPadrao = {
  titulo = 0.066,
  subtitulo = 0.028,
  texto = 0.026,
  rotulo = 0.02,
  botao = 0.03,
  hebraico = 0.055
}

function Tema.new(opts)
  opts = opts or {}
  local t = setmetatable({}, Tema)
  t.cores = {}
  for k, v in pairs(Tema.coresPadrao) do t.cores[k] = v end
  for k, v in pairs(opts.cores or {}) do t.cores[k] = v end

  t.escala = {}
  for k, v in pairs(Tema.escalaPadrao) do t.escala[k] = v end
  for k, v in pairs(opts.escala or {}) do t.escala[k] = v end

  t.fontes = opts.fontes or {}
  t.raio = opts.raio or 0.045
  t.pad = opts.pad or 0.055
  t.gap = opts.gap or 0.008
  t.alfa = opts.alfa or 1
  return t
end

-- Carrega fontes TTF. `arquivos` = { titulo = '...', corpo = '...', hebraico = '...' }.
function Tema:carregarFontes(arquivos, tamanhos)
  tamanhos = tamanhos or {}
  for nome, caminho in pairs(arquivos) do
    if caminho then
      local ok, fonte = pcall(lovr.graphics.newFont, caminho, tamanhos[nome] or 64)
      if ok then self.fontes[nome] = fonte end
    end
  end
  return self
end

function Tema:cor(nome, alfa)
  local c = self.cores[nome] or nome
  if type(c) == 'table' then
    return { c[1], c[2], c[3], alfa or c[4] or 1 }
  end
  return util.cor(c, alfa or 1)
end

function Tema:fonte(nome)
  return self.fontes[nome] or self.fontes.corpo or lovr.graphics.getDefaultFont()
end

function Tema:misturar(nomeA, nomeB, t)
  return util.misturar(self:cor(nomeA), self:cor(nomeB), t)
end

return Tema
