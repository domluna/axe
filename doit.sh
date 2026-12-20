#!/usr/bin/env bash

# remove old files
rm -rf $HOME/.config/nvim/
rm $HOME/.tmux.conf
rm $HOME/.gitconfig
rm $HOME/.bashrc
rm $HOME/.zshrc
rm $HOME/.config/kitty/kitty.conf
rm $HOME/.julia/config/startup.jl
rm $HOME/.config/ghostty/config
rm -f $HOME/.config/jj/config.toml
rm -f $HOME/.config/nix/nix.conf
rm -rf $HOME/.gemini/skills
rm -rf $HOME/.gemini/config/skills
rm -rf $HOME/.gemini/policies/
rm -f $HOME/.gemini/GEMINI.md
# rm $HOME/.claude/skills

# symlinks

mkdir -p $HOME/.config/nvim/lsp
mkdir -p $HOME/.julia/config
mkdir -p $HOME/.config/kitty
mkdir -p $HOME/.config/jj
mkdir -p $HOME/.config/nix
mkdir -p $HOME/.gemini/{policies,skills}
mkdir -p $HOME/.gemini/config/skills
# mkdir -p $HOME/.claude/skills/

if [ "$(uname -s)" == "Darwin" ]
then
	echo "On MacOS ..."
	ln -s $PWD/zshrc $HOME/.zshrc
else
	echo "On Linux ...?"
	ln -s $PWD/bashrc_linux $HOME/.bashrc
	ln -s $PWD/zshrc_linux $HOME/.zshrc
fi
ln -s $PWD/init.lua $HOME/.config/nvim/init.lua
ln -s $PWD/.stylua.toml $HOME/.config/nvim/stylua.toml
ln -s $PWD/tmux.conf $HOME/.tmux.conf
ln -s $PWD/gitconfig $HOME/.gitconfig
ln -s $PWD/startup.jl $HOME/.julia/config/startup.jl
ln -s $PWD/lsp/* $HOME/.config/nvim/lsp/
ln -s $PWD/kitty.conf $HOME/.config/kitty/kitty.conf
ln -s $PWD/ghostty_config $HOME/.config/ghostty/config
ln -s $PWD/jj_config.toml $HOME/.config/jj/config.toml
ln -s $PWD/nix.conf $HOME/.config/nix/nix.conf
# gemini
ln -s $PWD/skills/* $HOME/.gemini/skills
ln -s $PWD/skills/* $HOME/.gemini/config/skills
ln -s $PWD/policies/* $HOME/.gemini/policies
ln -s $PWD/AGENT.md $HOME/.gemini/GEMINI.md
