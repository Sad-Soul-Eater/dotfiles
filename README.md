<h1 align="center"> ✨Dotfiles✨ </h1>

<h2 align="center"> Usage </h2>

* Clone the repo
* Install [GNU Stow](https://www.gnu.org/software/stow/) and [mise](https://mise.jdx.dev/getting-started.html)

* To see changes that stow would make: `./stow.sh --simulate`
* To install: `./stow.sh`
* Open a new Zsh shell. Mise installs missing tools on first startup and after `.config/mise/conf.d/cli.toml` changes.
* Run `zup` to update Zsh plugins.

> All safe, it won't kill your dotfiles, if a folder/file already exists, you'll see an error during the installation
> process

* To uninstall: `./stow.sh --delete`
