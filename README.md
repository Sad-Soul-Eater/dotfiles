# Dotfiles

<table>
  <tr>
    <td>
      Personal shell and CLI configuration managed with
      <a href="https://www.gnu.org/software/stow/">GNU Stow</a>,
      <a href="https://mise.jdx.dev/">mise</a>, and
      <a href="https://github.com/zdharma-continuum/zinit">Zinit</a>.
      Built for macOS and Linux.
    </td>
    <td>
      <a href="https://asciinema.org/a/1277524">
        <img src="https://github.com/user-attachments/assets/0268bdfd-8c64-4921-a069-3eca065c98d5" alt="Installation demo" width="500">
      </a>
    </td>
  </tr>
</table>

## Stack

| Area           | Tool / Config                                                                                                                                                                                                                                 |
| -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Symlinks       | [GNU Stow](https://www.gnu.org/software/stow/) via [`stow.sh`](stow.sh) and [`.stow-local-ignore`](.stow-local-ignore)                                                                                                                        |
| Tool manager   | [mise](https://mise.jdx.dev/) ([`.config/mise/config.toml`](.config/mise/config.toml), [`.config/mise/conf.d/cli.toml`](.config/mise/conf.d/cli.toml))                                                                                        |
| Shell          | Zsh with Zinit ([`.zshrc`](.zshrc)); minimal Bash setup ([`.bashrc`](.bashrc))                                                                                                                                                                |
| Prompt         | [Powerlevel10k](https://github.com/romkatv/powerlevel10k) (active, [`.zsh/powerlevel10k-settings.zsh`](.zsh/powerlevel10k-settings.zsh)); [Starship](https://starship.rs/) config tracked in [`.config/starship.toml`](.config/starship.toml) |
| History        | [Atuin](https://atuin.sh/) with daemon fuzzy search ([`.config/atuin/config.toml`](.config/atuin/config.toml))                                                                                                                                |
| System updates | [Topgrade](https://github.com/topgrade-rs/topgrade) ([`.config/topgrade.toml`](.config/topgrade.toml))                                                                                                                                        |

## Prerequisites

- `git` and `zsh` (`>= 5.1`)
- [GNU Stow](https://www.gnu.org/software/stow/)
- [mise](https://mise.jdx.dev/getting-started.html)
- A [Nerd Font](https://www.nerdfonts.com/) (v3) for prompt and `lsd` icons

## Installation

1. Clone the repository:

   ```sh
   git clone https://github.com/Sad-Soul-Eater/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

2. Preview the symlinks Stow will create without modifying `$HOME`:

   ```sh
   ./stow.sh --simulate
   ```

3. Apply the symlinks:

   ```sh
   ./stow.sh
   ```

4. Open a new Zsh shell.

> [!NOTE]
> Stow will not overwrite existing files or directories - if a target already exists, it stops with an error so you can
> inspect or back it up first.

On first Zsh startup:

- Zinit clones itself to `~/.zinit/zinit.git` and installs configured plugins.
- `mise install --cd "$HOME"` installs all CLI tools declared in `.config/mise/conf.d/cli.toml`. Subsequent shells skip
  installation until that file's modification time changes.
- Tool init and completion scripts (see `_init_programs` in [`.zshrc`](.zshrc)) are cached and byte-compiled
  (`zcompile`) per resolved binary path under `~/.cache/zsh/`.

## Managed CLI Tools

Declared in [`.config/mise/conf.d/cli.toml`](.config/mise/conf.d/cli.toml):

| Category      | Tools                                                                                        |
| ------------- | -------------------------------------------------------------------------------------------- |
| Shell         | `atuin`, `direnv`, `fzf`, `zoxide`                                                           |
| Files & data  | `bat`, `dust`, `f2`, `fd`, `jq`, `lsd`, `ripgrep`, `sd`, `yq`                                |
| Git           | `delta`, `github-cli` (`gh`), `lazygit`                                                      |
| Kubernetes    | `cilium-cli`, `helm`, `k9s`, `krew`, `kubecolor`, `kubectl`, `kubeseal`, `sofka`, `talosctl` |
| IaC & secrets | `age`, `opentofu`, `sops`, `terraform`, `terragrunt`                                         |
| Python        | `uv`                                                                                         |
| System        | `fastfetch`, `topgrade`                                                                      |

## Shell Highlights

- **Zinit plugins (`.zshrc`)**: deferred loading (`wait`) for Oh My Zsh libs/plugins, `zsh-completions`, `fzf-tab`,
  `fast-syntax-highlighting`, `zsh-autosuggestions`, and conditional iTerm2 shell integration.
- **Conditional aliases**: enabled only when the backing command is installed:

  | Alias           | Expands to                               |
  | --------------- | ---------------------------------------- |
  | `cd`            | `z` (`zoxide`)                           |
  | `ls` / `lt`     | `lsd --size=short` / `ls --tree`         |
  | `cat`           | `bat --decorations never --paging never` |
  | `kubectl` / `k` | `kubecolor` / `kubectl`                  |
  | `v`             | `nvim` (also sets `EDITOR` and `VISUAL`) |
  | `h`             | `htop`                                   |

- **Bash (`.bashrc`)**: deduplicates `PATH` entries and activates `mise` interactively (`mise activate bash`) or with
  shims for non-interactive shells (`mise activate bash --shims`).

## Customization

### Local secrets

Create `~/.zsh/secrets.zsh` from the tracked example (`.zsh/secrets.zsh` is gitignored and sourced automatically by
`.zshrc` if readable):

```sh
cp .zsh/secrets-example.zsh ~/.zsh/secrets.zsh
```

### Adding or changing CLI tools

Edit [`.config/mise/conf.d/cli.toml`](.config/mise/conf.d/cli.toml) and start a new Zsh shell. `.zshrc` compares the
manifest's mtime against `~/.cache/mise/dotfiles-installed` and automatically runs `mise install --cd "$HOME"` when it
changes.

### Prompt

Powerlevel10k is enabled by default via `.zsh/powerlevel10k-generated.zsh` and `.zsh/powerlevel10k-settings.zsh` (using
a pinned prebuilt `gitstatusd` binary). A matching [`.config/starship.toml`](.config/starship.toml) is also maintained
if you prefer switching to Starship in `.zshrc`.

## Updating & Uninstalling

- **Everything at once**: run `topgrade` (configured in [`.config/topgrade.toml`](.config/topgrade.toml) to update
  Homebrew casks greedily and Zinit plugins, while skipping noisy/unwanted steps).
- **Zsh plugins & completions**: run `zup` (updates all Zinit plugins, prunes broken completion symlinks, clears
  `~/.zcompdump*`, and restarts Zsh).
- **CLI tools**: run `mise upgrade` (`mise` itself auto-updates via `self_update.auto = true`).
- **Uninstall symlinks**:

  ```sh
  ./stow.sh --delete
  ```

## Repository Layout

| Path                            | Contents                                        | Stow target               |
| ------------------------------- | ----------------------------------------------- | ------------------------- |
| `.zshrc`, `.bashrc`             | Zsh and Bash shell configs                      | `~/`                      |
| `.zsh/`                         | Powerlevel10k configs and `secrets-example.zsh` | `~/.zsh/`                 |
| `.config/atuin/`                | Atuin history & daemon settings                 | `~/.config/atuin/`        |
| `.config/htop/`                 | `htop` layout and CPU meter settings            | `~/.config/htop/`         |
| `.config/k9s/`                  | `k9s` config and resource aliases               | `~/.config/k9s/`          |
| `.config/mise/`                 | Global `mise` settings and CLI tool manifest    | `~/.config/mise/`         |
| `.config/sofka/`                | `sofka` TUI config                              | `~/.config/sofka/`        |
| `.config/starship.toml`         | Alternative Starship prompt config              | `~/.config/starship.toml` |
| `.config/topgrade.toml`         | Topgrade upgrade rules and Zinit hook           | `~/.config/topgrade.toml` |
| `stow.sh`, `.stow-local-ignore` | Stow wrapper and ignore rules                   | not symlinked             |
