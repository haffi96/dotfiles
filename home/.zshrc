# Shared cross-platform zsh config managed by dotfiles.

# Keep PATH entries unique (several files add the same dirs).
typeset -U path PATH

# Shared environment and history settings from the dotfiles repo.
# zsh never reads ~/.profile, so load them here. Resolve the repo via the ~/.zshrc symlink.
DOTFILES_REPO="${${:-$HOME/.zshrc}:A:h:h}"
if [[ ! -f "$DOTFILES_REPO/custom/environment" ]]; then
  DOTFILES_REPO="${DOTFILES_INSTALL_DIR:-$HOME/.local/share/haffi-dotfiles}"
fi
export DOTFILES_REPO
for _dotfiles_part in environment history; do
  [[ -f "$DOTFILES_REPO/custom/$_dotfiles_part" ]] && source "$DOTFILES_REPO/custom/$_dotfiles_part"
done
unset _dotfiles_part

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="bira"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting history kubectl)

if [[ -d "$ZSH" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

alias vi=nvim
alias t=tms
alias tf=terraform

if command -v bat >/dev/null 2>&1; then
  alias cat='bat --plain --paging=never'
fi

if command -v fzf >/dev/null 2>&1; then
  # fzf >= 0.48 supports native zsh integration.
  source <(fzf --zsh)
elif [[ -f "$HOME/.fzf.zsh" ]]; then
  # Fallback for git-based fzf installer layouts.
  source "$HOME/.fzf.zsh"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if [[ -d "$HOME/.local/bin" ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

if [[ -d "$HOME/.cargo/bin" ]]; then
  export PATH="$HOME/.cargo/bin:$PATH"
fi

if [[ -d "$HOME/.bun/bin" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
fi

if [[ -d "/opt/homebrew/bin" ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
  export NVM_DIR="$HOME/.nvm"
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"
  if [[ -s "$NVM_DIR/bash_completion" ]]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/bash_completion"
  fi
fi

# pnpm
if [[ "$OSTYPE" == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
fi
if [[ -d "$PNPM_HOME" ]]; then
  case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
  esac
fi
# pnpm end

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv >/dev/null 2>&1; then
  eval "$(pyenv init - zsh)"
fi

# env pretty
alias envpretty='printenv | sort | bat -l dotenv --paging=never'

# Machine-specific config (not tracked in dotfiles).
if [[ -f "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
