-- UI — utilidades de cor, matemática e colisão.
-- Licença MIT. Parte do kit compartilhado entre os apps.

local util = {}

function util.clamp(x, a, b)
  if x < a then return a end
  if x > b then return b end
  return x
end

function util.lerp(a, b, t)
  return a + (b - a) * t
end

function util.aprox(atual, alvo, velocidade, dt)
  return atual + (alvo - atual) * (1 - math.exp(-velocidade * dt))
end

function util.suave(t)
  t = util.clamp(t, 0, 1)
  return t * t * (3 - 2 * t)
end

-- Converte "#rrggbb" (sRGB) para linear, o espaço esperado pelos shaders.
function util.cor(hex, alfa)
  local h = tostring(hex):gsub('#', '')
  local r = tonumber(h:sub(1, 2), 16) / 255
  local g = tonumber(h:sub(3, 4), 16) / 255
  local b = tonumber(h:sub(5, 6), 16) / 255
  local lr, lg, lb = lovr.math.gammaToLinear(r, g, b)
  return { lr, lg, lb, alfa or 1 }
end

function util.misturar(c1, c2, t)
  return {
    util.lerp(c1[1], c2[1], t),
    util.lerp(c1[2], c2[2], t),
    util.lerp(c1[3], c2[3], t),
    util.lerp(c1[4] or 1, c2[4] or 1, t)
  }
end

function util.comAlfa(c, a)
  return { c[1], c[2], c[3], a }
end

-- Remove o último caractere (respeitando UTF-8).
function util.removerUltimo(texto)
  local bytes = { texto:byte(1, -1) }
  local i = #bytes
  if i == 0 then return texto end
  while i >= 1 and bytes[i] >= 0x80 and bytes[i] < 0xC0 do i = i - 1 end
  return texto:sub(1, i - 1)
end

-- Distância para um painel caber na tela, dado o FOV vertical.
function util.distanciaPainel(largura, altura, fov, margem)
  local w, h = lovr.system.getWindowWidth(), lovr.system.getWindowHeight()
  local aspecto = w / math.max(h, 1)
  local tanV = math.tan(math.rad(fov or 55) / 2)
  local m = margem or 0.05
  local dw = (largura / 2 + m) / math.max(tanV * aspecto, 0.02)
  local dh = (altura / 2 + m) / math.max(tanV, 0.02)
  return math.max(dw, dh)
end

function util.dentro(area, x, y)
  return math.abs(x - area.x) <= area.w / 2 and math.abs(y - area.y) <= area.h / 2
end

-- Interseção de raio com o plano z=0 de um painel transformado.
function util.raioPainel(origem, direcao, pos, yaw, largura, altura)
  local m = mat4():translate(pos):rotate(yaw, 0, 1, 0)
  local inv = m:invert()
  local o = inv:mul(origem, 1)
  local d = inv:mul(direcao, 0)
  if math.abs(d.z) < 1e-7 then return nil end
  local t = -o.z / d.z
  if t <= 0 then return nil end
  local x = o.x + d.x * t
  local y = o.y + d.y * t
  if math.abs(x) > largura / 2 or math.abs(y) > altura / 2 then return nil end
  return x, y, t
end

return util
