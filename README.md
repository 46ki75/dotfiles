# dotfiles

Personal configuration files for macOS, Linux, WSL, and native Windows, deployed with [mise](https://mise.jdx.dev/dotfiles.html). Before making changes, read [Contributing](#contributing).

## Setup

Install Git, then [install mise](https://mise.jdx.dev/installing-mise.html) if needed. On native Windows, enable [Developer Mode](https://mise.jdx.dev/dotfiles/managed.html#windows) so mise can create symlinks without elevation.

**macOS, Linux, or WSL** (run inside WSL if using it):

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
```

**Native Windows (PowerShell):**

```powershell
irm https://mise.run/powershell | iex
```

Check that `mise --version` meets the minimum in [`mise.toml`](mise.toml). If you already cloned the repository, skip to [Deploy from an existing checkout](#deploy-from-an-existing-checkout).

### Bootstrap a clean host

Review `mise.toml` first. [`mise bootstrap`](https://mise.jdx.dev/bootstrap/from-repository.html) trusts the repository for this run, clones it into `~/dotfiles`, and links your platform's dotfiles without installing applications. Run the same command in PowerShell or a Unix shell:

```sh
mise bootstrap --from https://github.com/46ki75/dotfiles.git --from-dir "$HOME/dotfiles" --only dotfiles
```

Trust the checkout for subsequent commands and verify the deployment:

```sh
cd "$HOME/dotfiles"
mise trust
mise dot status --missing
```

To update later, rerun the bootstrap command with `--update` to fast-forward the checkout before applying the dotfiles.

### Deploy from an existing checkout

From the repository root, review `mise.toml`, trust it, and preview the changes:

```sh
mise trust
mise dot apply --dry-run --verbose
```

Back up and reconcile conflicting files or unrelated links before applying. Avoid `--force`.

```sh
mise dot apply
mise dot status --missing
```

To update manually, run `git pull --ff-only` and repeat the preview and apply steps. `mise dot apply` only uses local files.

Keep the checkout in place. Mise links individual files, so editing a linked file changes the checkout, but newly generated files stay outside it.

### Migrating from GNU Stow

No need to unstow first. Mise recognizes links to the same sources. Check the verbose preview for stale links that mise would remove inside managed directories. The old `deploy.sh` is retired. Existing links under `~/tests/` from `nvim/tests/` are no longer managed, and the [Termux theme](#termux-theme) is opt-in.

### Platform differences

| Application               | macOS, Linux, WSL                   | Native Windows        |
| ------------------------- | ----------------------------------- | --------------------- |
| Neovim                    | `~/.config/nvim`                    | `%LOCALAPPDATA%\nvim` |
| Neovide                   | `~/.config/neovide`                 | `%APPDATA%\neovide`   |
| Herdr TUI                 | `~/.config/herdr`                   | `%APPDATA%\herdr`     |
| Ghostty and shell scripts | `~/.config/ghostty`, `~/.local/bin` | Not deployed          |

Starship, Herdr desktop themes, and agent instructions use the same home-relative paths on both platforms. Mise links Claude Code, Codex, OpenCode, and Pi directly to [`agents/AGENTS.md`](agents/AGENTS.md), even when Git checks out repository symlinks as text on Windows.

## Starship prompts and Claude Code

### Shell prompts

`~/.config/starship.toml` keeps the full default prompt. Three standalone configurations provide smaller prompts with the same module styling:

| Configuration                             | Prompt modules                   |
| ----------------------------------------- | -------------------------------- |
| `~/.config/starship-minimal.toml`         | Character                        |
| `~/.config/starship-minimal-dir.toml`     | Directory, character             |
| `~/.config/starship-minimal-dir-git.toml` | Directory, Git branch, character |

Setup links all four files. To link just the default prompt, run `mise dot apply ~/.config/starship.toml`. Select a configuration using Starship's documented [`STARSHIP_CONFIG`](https://starship.rs/config/#config-file-location) environment variable. For example, in `~/.zshrc`:

```zsh
export STARSHIP_CONFIG="$HOME/.config/starship-minimal-dir-git.toml"
eval "$(starship init zsh)"
```

Changing the exported variable also switches configurations in an existing shell; no reinitialization is needed. Run `unset STARSHIP_CONFIG` to restore the default configuration. Each standalone file owns its module settings; edits to `starship.toml` do not update the other files.

### Claude Code status line

For a POSIX shell, merge the following into `~/.claude/settings.json` after deployment, preserving any existing settings. The command pins the status line to `starship.toml` so it is unaffected by your shell's `STARSHIP_CONFIG` selection:

```json
{
  "statusLine": {
    "type": "command",
    "command": "STARSHIP_CONFIG=\"$HOME/.config/starship.toml\" starship statusline claude-code"
  }
}
```

Restart Claude Code to enable the status line. If Claude Code cannot find `starship`, replace `starship` in the command with the absolute path reported by `command -v starship`.

## Neovim / LazyVim

The configuration lives in `nvim/.config/nvim/`. After deployment, run `nvim` to let `lazy.nvim` install LazyVim and its plugins.

- Edit options, keymaps, and autocommands in `lua/config/` and plugin overrides in `lua/plugins/`.
- Keep `lazyvim.json` (enabled extras) and `lazy-lock.json` (plugin versions) in version control. Review their changes after using `:LazyExtras` or updating plugins with `:Lazy update`; use `:Lazy restore` to restore the versions in the lockfile.
- Create new files in `nvim/.config/nvim/`, stage them with `git add`, then run `mise dot apply`. Mise links only files in the Git index and skips `.gitignore`.
- Plugin installations, caches, and editor state live outside this repository.

## Pi themes

Install Pi themes separately from [`@ikuma.cloud/pix-theme-elmethis`](https://github.com/46ki75/pix/tree/main/packages/pix-theme-elmethis):

```bash
pi install npm:@ikuma.cloud/pix-theme-elmethis
```

Run `/reload` in Pi, then select `elmethis-dark` or `elmethis-light` through `/settings`. To preview without changing the saved theme, start Pi with `pi --use-theme elmethis-dark`. For automatic switching on compatible terminals, set `"theme": "elmethis-light/elmethis-dark"` in `~/.pi/agent/settings.json`, preserving its other settings.

When migrating an existing deployment, remove the obsolete `ikuma-dark.json` and `ikuma-light.json` symlinks from `~/.pi/agent/themes/`.

Match the terminal's background to the selected variant; Pi themes do not set the terminal-wide background, font, or opacity.

## Termux theme

`termux/.termux/colors.properties` adapts **Ikuma Dark** from `~/org/46ki75/elmethis/packages/ikuma-theme/scripts/colors.ts` and the terminal mappings in `helper.ts`. It is a standalone snapshot, not automatically synchronized with Elmethis. Its background, foreground, cursor, and 16 ANSI colors match the Ghostty Ikuma Dark theme in this repository.

From the trusted repository, select the `termux` profile and target only the palette. This leaves `~/.termux/font.ttf` and other Termux settings untouched.

```sh
mise -E termux dot apply ~/.termux/colors.properties
termux-reload-settings
```

Termux loads the palette from [`~/.termux/colors.properties`](https://wiki.termux.com/wiki/Termux:Styling). After editing the symlinked file, run `termux-reload-settings` again. Indexed colors 16–255 and explicit true-color output are unchanged; application themes may need separate configuration.

## Herdr desktop themes

`herdr-app/.config/herdr-app/themes/` contains `ikuma-dark.json` and `ikuma-light.json`, standalone snapshots of the Ghostty **Ikuma Dark** and **Ikuma Light** themes in this repository. Their background, foreground, cursor, selection background, and 16 ANSI colors match the Ghostty variants. The UI accent, including the focused pane outline in the main layout, uses each variant's primary color (the Ghostty cursor color). Herdr derives the remaining app UI colors from the palette; its documented theme format has no separate fields for Ghostty's cursor text and selection foreground colors.

To deploy only the desktop themes, run `mise dot apply ~/.config/herdr-app/themes`. Select `ikuma-dark` or `ikuma-light` in Herdr's Settings theme picker. This leaves Herdr's settings, layouts, mods, and runtime data untouched. The `herdr/` directory configures the separate Herdr TUI.

## Contributing

Keep deployment rules in `mise.toml`. Use [target variants](https://mise.jdx.dev/dotfiles/managed.html#platform-specific-destinations) rather than duplicating files when only the destination differs. Stage new files in directories with `manifest = "git"` before checking the deployment plan.

Run `mise run --silent fmt` to format `mise.toml` and `mise run --silent check` to check formatting, lint GitHub Actions, and preview deployment without writing dotfiles. The preview includes the Termux profile on Unix. For Neovim changes, run the relevant headless tests using the commands at the top of `nvim/tests/*.lua`.

The [bootstrap workflow](.github/workflows/bootstrap.yml) runs these mise checks on Linux, macOS, and Windows, then bootstraps the commit under test twice in a temporary home to verify link destinations and repeatability.
