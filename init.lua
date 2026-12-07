-- UI — kit de widgets em espaço de mundo para LÖVR.
-- Licença MIT. Feito para ser compartilhado entre os apps do estúdio.
--
-- Uso:
--   local UI = require('libs.ui')
--   UI.definirTema(UI.Tema.new({ fontes = {...}, cores = {...} }))
--   local p = UI.Painel.new({ w = 1.0, h = 1.1, pos = vector(0, 1.5, -1.5) })
--   p:titulo('Olá')
--   p:texto('Um painel com widgets.')
--   p:botao('Fechar', function() end)
--   p:finalizar()

local UI = {}

UI.VERSION = '0.2.1'
-- Funciona tanto vendorizada em `libs/ui` (require('libs.ui')) quanto
-- como pacote isolado (require('ui')). O prefixo vem do nome do módulo.
local MOD = ...
local prefixo = MOD:match('^(.*)%.init$') or MOD

UI.Tema = require(prefixo .. '.tema')
UI.Painel = require(prefixo .. '.painel')
UI.util = require(prefixo .. '.util')

function UI.definirTema(tema)
  UI.tema = tema
  UI.Painel.definirTema(tema)
end

function UI.criarTema(opts)
  return UI.Tema.new(opts)
end

UI.cor = UI.util.cor
UI.distancia = UI.util.distanciaPainel

return UI
