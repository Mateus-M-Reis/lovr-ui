# Example

```bash
cd libs/ui/example
./setup.sh
lovr .
```

`setup.sh` creates the `example/libs/ui -> ../..` symlink; `main.lua` calls
`require('libs.ui')`. On Windows, copy the library into `example/libs/ui`
instead of using the symlink.
