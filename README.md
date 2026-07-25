# Bootstrap Workstation Slackjeff

Script de pós-instalação para automatizar a configuração do meu ambiente de trabalho, com foco em sistemas **Fedora Atomic**, instalando ferramentas essenciais, dotfiles e realizando ajustes iniciais do sistema.

## Recursos

O script realiza automaticamente as seguintes tarefas:

* Instala meus **dotfiles** (`.bashrc`, `.gitconfig` e `.nanorc`);
* Configura o repositório **Flathub**, caso ainda não exista;
* Instala aplicações via **Flatpak**;
* Instala e configura o **Homebrew**;
* Instala ferramentas de linha de comando via Homebrew;
* Instala **Nerd Fonts** para melhor integração com o **Starship**;
* Configura automaticamente o prompt **Starship**;
* Remove pacotes padrão do Fedora Atomic que não fazem parte do meu fluxo de trabalho.

## Sistemas suportados

Atualmente o foco é em sistemas atômicos da família Fedora:

* Fedora Silverblue
* Fedora Kinoite

O script pode ser adaptado para outras distribuições futuramente.

## Aplicações instaladas

### Dotfiles

* `.bashrc`
* `.gitconfig`
* `.nanorc`

### Flatpaks

* Firefox
* Thunderbird ESR
* KeePassXC
* OBS Studio
* Joplin
* Geany
* Pods
* GNOME Boxes

### Homebrew

Ferramentas instaladas:

* bbrew
* btop
* fastfetch
* lazygit
* starship

### Nerd Fonts

São instaladas as seguintes fontes:

* Hack Nerd Font
* FiraCode Nerd Font
* JetBrains Mono Nerd Font
* Caskaydia Cove Nerd Font

## Ajustes realizados

Em sistemas Fedora Atomic (Silverblue/Kinoite), o script também remove alguns pacotes do sistema base utilizando `rpm-ostree`, como:

* firefox
* firefox-langpacks

A versão Flatpak do Firefox é utilizada em seu lugar.

## Requisitos

* Bash
* curl
* Flatpak
* sudo
* Conexão com a Internet

> **Importante:** execute o script como um usuário comum. **Não** utilize `root`.

## Como executar

```bash
chmod +x bootstrap_slackjeff.sh
./bootstrap_slackjeff.sh
```
