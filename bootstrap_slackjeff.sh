#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#-------------------------------------------------------------------------------#
# Autor       : Jefferson Carneiro <slackjeff@slackjeff.com.br>
# Script      : bootstrap_slackjeff.sh
# Descrição   : Script de pós-instalação para configuração do ambiente de 
#               trabalho, incluindo dotfiles, Flatpaks, Homebrew e ferramentas.
# Criado      : 24/07/2026
# Modificado  : 25/07/2026
#
# Changelog   :
#   v1.2 (26/07/2026)
#     - Melhorado verificações com builtin do próprio bash.
#
#   v1.1.0 (25/07/2026)
#     - Adicionado suporte ao Homebrew.
#     - Adicionada instalação de Nerd Fonts para suporte ao Starship.
#
#-------------------------------------------------------------------------------#
set -euo pipefail

#--------------------------------#
# Variaveis
#--------------------------------#
export PRG="bootstrap_slackjeff"
export VERSION="1.2"

#-------------------------- LISTAS
#
# Listas do que vai ser instalado
# ou removido:
#
# + dotfiles
# + flatpaks
# + homebrew
# - pacotes fedora atomico


# lista instalação dotfiles
declare -A remote_dotfile
remote_dotfile[nanorc]="https://raw.githubusercontent.com/slackjeff/dotfiles/refs/heads/main/.nanorc"
remote_dotfile[bashrc]="https://raw.githubusercontent.com/slackjeff/dotfiles/refs/heads/main/.bashrc"
remote_dotfile[gitconfig]="https://raw.githubusercontent.com/slackjeff/dotfiles/refs/heads/main/.gitconfig"

# lista instalação flatpaks
declare -A flatpaks
flatpaks[Firefox]="org.mozilla.firefox"
flatpaks[Thunderbird]="org.mozilla.thunderbird_esr"
flatpaks[KeepassXC]="org.keepassxc.KeePassXC"
flatpaks[OBS-Studio]="com.obsproject.Studio"
flatpaks[Joplin]="net.cozic.joplin_desktop"
flatpaks[Geany]="org.geany.Geany"
flatpaks[Pods]="com.github.marhkb.Pods"
flatpaks[Boxes]="org.gnome.Boxes"

# lista instalação Homebrew
homebrew_pkgs=(
	'bbrew'
	'btop'
	'starship'
	'fastfetch'
	'lazygit'
)

# lista instalação Homebrew Cask
homebrew_pkgs_cask=(
  'font-hack-nerd-font'
  'font-fira-code-nerd-font'
  'font-jetbrains-mono-nerd-font'
  'font-caskaydia-cove-nerd-font'
)

# Lista pacotes para remoção fedora atomico
# Kinoite/Silverblue
fedora_atomic_remove_packages=(
	'firefox'
	'firefox-langpacks'
)

#------------------------ FIM LISTAS


#---------------------------------#
#  Funções
#---------------------------------#

##################################
# Die
##################################
function die()
{
	local msg
	msg="$@"
	echo -e "\n ERRO: $@"
	exit 1
}

##################################
# Banner
##################################
function banner()
{
	clear
	cat << "_BANNER_"

  ____              _       _                   
 | __ )  ___   ___ | |_ ___| |_ _ __ __ _ _ __  
 |  _ \ / _ \ / _ \| __/ __| __| '__/ _` | '_ \ 
 | |_) | (_) | (_) | |_\__ \ |_| | | (_| | |_) |
 |____/ \___/ \___/ \__|___/\__|_|  \__,_| .__/ 
  ____  _            _     _       __  __|_|    
 / ___|| | __ _  ___| | __(_) ___ / _|/ _|      
 \___ \| |/ _` |/ __| |/ /| |/ _ \ |_| |_       
  ___) | | (_| | (__|   < | |  __/  _|  _|      
 |____/|_|\__,_|\___|_|\_\/ |\___|_| |_|        
                        |__/                    
_BANNER_
	echo -e "\tVersão: $VERSION"
}

##################################
# Mensagem global
##################################
function msg()
{
	local msg
	msg="$@"
	
	echo -e "\e[35;1m $msg \e[m"
}

##################################
# Instalação de dotfiles.
##################################
function get_dotfiles()
{
	msg "\n:.:.:.:. Dotfile .:.:.:.:"
	cd $HOME
	for dotfile in ${!remote_dotfile[@]}; do
		msg "Download: $dotfile"
		curl -sO "${remote_dotfile[$dotfile]}"
	done
}

##################################
# Instalação de flatpaks
##################################
function flatpak_install()
{
	local flathub_repo="https://dl.flathub.org/repo/flathub.flatpakrepo"
	
	msg "\n:.:.:.:. Flatpaks .:.:.:.:"
	
	# Se o repositório do flathub não estiver setado
	# Faça o favor de setar =)
	if ! flatpak remotes | grep flathub &>/dev/null; then
		msg "Setando repositório do Flathub"
		flatpak remote-add flathub --user "$flathub_repo"
	fi

	# Vamos começar a instalação dos pacotes flathub.
	for flatinstall in "${!flatpaks[@]}"; do
		if ! flatpak info "${flatpaks[$flatinstall]}" &>/dev/null; then
			msg "Instalação Flatpak: $flatinstall"
			flatpak install "${flatpaks[$flatinstall]}" -y
		fi
	done
}

##################################
# Configuração Homebrew
##################################
function homebrew_configure()
{
	msg "\n:.:.:.:. HomeBrew Install .:.:.:.:"
	
	# Necessita de 'sudo' para criação do usuário/home em /home/linuxbrew.
	# Necessário sempre acompanhar este script.
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	
	# Ajustes para o comando brew já funcionar.
	echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"' >> "${HOME}/.bashrc"
	eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
}

##################################
# homebrew instalação pacotes
##################################
function homebrew_pkg_install()
{
	brew install "${homebrew_pkgs[@]}" --yes
	
	# Cask
	brew install --cask "${homebrew_pkgs_cask[@]}" --yes
	
	#########################################
	# Configurações extras caso necessario!
	# Pacotes que precisam de ajustes extras:
	#  - starship
	#########################################
	
	# Se o pacote starship for instalado, precisamos
	# fazer ajustes.
	if [[ "${homebrew_pkgs[@]}" =~ 'starship' ]] ; then
		echo 'eval "$(starship init bash)"' >> "${HOME}/.bashrc"
		# Configure o tema. Veja mais em:
		# https://starship.rs/guide/
		#  starship preset tokyo-night -o ~/.config/starship.toml
		#  starship preset pastel-powerline --force -o ~/.config/starship.toml
		starship preset catppuccin-powerline -o ~/.config/starship.toml
	fi
}

##################################
# Atomic remoção de pacotes
##################################
function atomic_remove_pkgs()
{
	msg "\n:.:.:.:. Fedora Atomic Packages Remove .:.:.:.:"
	rpm-ostree override remove "${fedora_atomic_remove_packages[@]}"
}


#---------------------------------#
#  Testes
#---------------------------------#
# Root?
[[ "$UID" -eq '0' ]] && die "Não execute como root, usamos sudo ;("

# Se for o fedora silverblue/kinoite ou variante atômica
# Vamos ativar um módulo extra.
atomic=""
grep -qE "(Silverblue|Kinoite)" < /etc/os-release && atomic="Silverblue"


#---------------------------------#
#  Inicio
#---------------------------------#
banner
get_dotfiles
flatpak_install
homebrew_configure
homebrew_pkg_install
# Usar um case pois essa lista pode aumentar no futuro.
case $atomic in
	Silverblue|Kinoite) atomic_remove_pkgs;;
esac
