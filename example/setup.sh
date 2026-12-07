#!/usr/bin/env bash
# Cria o link que faz o exemplo enxergar a biblioteca como libs/ui.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p libs
ln -sfn ../.. libs/ui
echo "pronto: example/libs/ui -> ../.."
