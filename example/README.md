# Exemplo

```bash
cd libs/ui/example
./setup.sh
lovr .
```

`setup.sh` cria o link `example/libs/ui -> ../..`; o `main.lua` faz
`require('libs.ui')`. Em Windows, copie a biblioteca para `example/libs/ui`
em vez de usar o link.
