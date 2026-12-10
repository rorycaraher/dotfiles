# PATH modifications go here, loaded early
# -U keeps first occurrence only, so re-sourcing (exec zsh) can't grow PATH
typeset -U path PATH
path=("$HOME/.cargo/bin"(N/) "$HOME/.local/bin"(N/) $path)
