#!/usr/bin/env bash
# Checagem estática da biblioteca (sem abrir janela do LÖVR).
set -euo pipefail
cd "$(dirname "$0")/.."

for arquivo in *.lua example/*.lua; do
  luajit -bl "$arquivo" /dev/null
  echo "ok: $arquivo"
done

# Confere que o pacote funciona como módulo isolado `ui`.
cd ..
luajit -e "
  package.path = './?.lua;./?/init.lua;' .. package.path
  local UI = require('ui')
  assert(UI.VERSION == '0.2.1', 'versão inesperada: ' .. tostring(UI.VERSION))
  print('require(ui) ok: ' .. UI.VERSION)
"
