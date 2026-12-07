-- Exemplo autônomo da UI. Rode a partir desta pasta:
--   lovr .
-- `libs/ui` é um link simbólico para a raiz da biblioteca; em Windows,
-- copie a pasta ou crie um junction equivalente.

local UI = require('libs.ui')

local painel

function lovr.load()
  UI.definirTema(UI.Tema.new({}))
  painel = UI.Painel.new({ w = 0.82, h = 0.9, pos = vector(0, 1.5, -1.35) })
  painel:titulo('UI')
  painel:subtitulo('widgets em espaço de mundo')
  painel:texto('Um painel com título, texto, botões, slider e abas. Use o mouse para interagir.')
  painel:divisor()
  painel:botao('Botão de exemplo', function() print('clique') end, { destaque = true })
  painel:controle('Controle', '3', function() end, function() end)
  painel:slider('Slider', 0.5, 0, 1, function() end)
  painel:abas({ 'Um', 'Dois', 'Três' }, 1, function() end)
  painel:finalizar()
  painel.pos = vector(0, 1.5, -math.max(1.35, UI.distancia(painel.w, painel.h, 55, 0.05)))
end

function lovr.update(dt)
  painel:atualizar(dt)
end

function lovr.draw(pass)
  lovr.graphics.setBackgroundColor(0.04, 0.04, 0.08)
  pass:setViewPose(1, mat4():translate(0, 1.5, 0))
  pass:setProjection('perspective', math.rad(55))
  painel:desenhar(pass)
end

function lovr.mousepressed()
  local mx = lovr.system.getMouseX()
  local my = lovr.system.getMouseY()
  local w = lovr.system.getWindowWidth()
  local h = lovr.system.getWindowHeight()
  local nx = (mx / w) * 2 - 1
  local ny = 1 - (my / h) * 2
  local tan = math.tan(math.rad(55) / 2)
  local origem = vector(0, 1.5, 0)
  local dir = vector(nx * tan * (w / h), ny * tan, -1):normalize()
  if painel:apontar(origem, dir) then painel:clicar() end
end
