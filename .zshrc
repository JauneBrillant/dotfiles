# Neovim
alias nv='nvim'

# Startship
eval "$(starship init zsh)"

# Zoxide ( better cd )
eval "$(zoxide init zsh --hook prompt )"
alias cd='z'

# Eza ( better ls )
alias ls='eza'

# Bat ( better cat )
alias cat='bat'










# Rust
. "$HOME/.cargo/env"

# Volta
#export VOLTA_HOME="$HOME/.volta"
#export PATH="$VOLTA_HOME/bin:$PATH"

# /opt/homebrew/opt/llvm@16
alias clang="/opt/homebrew/opt/llvm@16/bin/clang"
export PATH="/opt/homebrew/opt/llvm@16/bin:$PATH"

[ -f "/Users/jb/.ghcup/env" ] && . "/Users/jb/.ghcup/env" # ghcup-env
# ghcup environment variables
if [ -f "$HOME/.ghcup/env" ]; then
  . "$HOME/.ghcup/env"
fi
export PATH="$HOME/.ghcup/hls/2.9.0.1/bin:$PATH"
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
