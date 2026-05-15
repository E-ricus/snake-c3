# C3 raylib snake port
Port from raylib's example [snake.c](https://github.com/raysan5/raylib-games/blob/master/classics/src/snake.c) to c3

## Setup
With nix and direnv all dependencies are ready just run with c3c run

c3c vendor-fetch get's the binary and the static library for raylib. However, doesn't bring the transitive dependencies from raylib.
flake.nix adds the c3 compiler, the lsp and all the needed libraries.
