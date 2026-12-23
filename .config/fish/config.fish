if status is-interactive
    # Aliases
    alias cat /run/current-system/sw/bin/bat
    alias ocat /bin/cat
    alias ls '/run/current-system/sw/bin/eza --icons always'
    alias ols /bin/ls
    alias kubectx 'kubectl config use-context'

    # Pay Respects (thefuck replacement)
    pay-respects fish --alias | source

    # Nix Darwin
    # alias nrs 'sudo darwin-rebuild switch --flake ~/Dotfiles/.config/nix#MacBook-Pro'
    alias nrs 'sudo darwin-rebuild switch --flake ~/Dotfiles/.config/nix#MacBook-Pro --log-format internal-json -v &| rom'
    alias update 'nix flake update --flake ~/Dotfiles/.config/nix'
    alias upgrade 'update && nrs'
    alias clean 'sudo nix-collect-garbage -d'
    alias check 'nix flake check ~/Dotfiles/.config/nix'

    # Nix In General
    abbr --add nixos-rebuild 'nix run nixpkgs#nixos-rebuild --'

    # Simple Aliases (Single Letter Commands)
    alias v nvim
    alias y yazi
    alias k kubectl
    alias aria aria2c
end

function fish_greeting
end

# Bun
set -gx BUN_INSTALL "$HOME/.bun"
fish_add_path "$BUN_INSTALL/bin"

# Local binaries
fish_add_path "$HOME/.local/bin"

# Bitwarden SSH Agent
set -gx SSH_AUTH_SOCK "/Users/Maaz/.bitwarden-ssh-agent.sock"

# GPG
set -gx GPG_TTY (tty)

# Hostname
set -gx HOSTNAME Macbook-Pro

# Rust
fish_add_path (brew --prefix rustup)/bin
fish_add_path "$HOME/.cargo/bin"

# Homebrew
fish_add_path /opt/homebrew/bin

# Editor
set -gx EDITOR nvim

# SSH Terminal
set -gx TERM xterm-256color

# Homebrew Environment
eval (/opt/homebrew/bin/brew shellenv fish)

# LM Studio
set -gx PATH $PATH /Users/Maaz/.lmstudio/bin

# Initializations (prompt, zoxide, etc.) — each file in init/ is sourced
if status is-interactive
    for file in $__fish_config_dir/init/*.fish
        source $file
    end
end

# tabtab source for packages
# uninstall by removing these lines
[ -f ~/.config/tabtab/fish/__tabtab.fish ]; and . ~/.config/tabtab/fish/__tabtab.fish; or true
