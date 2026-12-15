#!/usr/bin/env bash
echo "==> Installing vim-plug for Neovim..."
PLUG_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/plug.vim"
if [ ! -f "$PLUG_PATH" ]; then
    curl -fLo "$PLUG_PATH" --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    echo "==> vim-plug installed successfully."
else
    echo "==> vim-plug is already installed."
fi

echo "==> Stowing dotfiles..."
cd "$HOME/dotfiles"
stow */

echo "==> Installing Neovim plugins via vim-plug..."
nvim --headless +PlugInstall +qall

echo "==> Setup complete!"
