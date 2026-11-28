---
name: bootstrapping-dots
description: Bootstrap this dotfiles repo onto a fresh (often company-managed) macOS laptop - install only the packages the rice needs, stow the configs, start the services, and re-theme every component to a colorscheme the user picks. Use when the user says they are setting up a new machine, onboarding a laptop, "bootstrap", "rice", or wants to change the colorscheme across the whole setup.
---

# Bootstrapping the dots

Goal: the user has just cloned this repo onto a new Mac, made a branch, and
opened Claude Code. Get the rice working end to end, in the colorscheme they
choose, without dragging over everything installed on their personal machine.

**Install the rice, not the machine.** No Brewfile dump, no `brew bundle`.
Install only what the configs in this repo actually reference (the list
below). Everything else (language toolchains, random CLIs, apps) is opt-in:
ask, don't assume. Company laptops are managed; the less you install, the
fewer conflicts with MDM and IT.

## 0. Before touching anything

1. Confirm you're on a non-`main` branch (`git branch --show-current`). If
   not, ask for a branch name and create it. All theme edits are committed
   there so the user can diff them against `main`.
2. Ask the user (one `AskUserQuestion` call) for:
   - **Colorscheme**: e.g. Tokyo Night (current), Catppuccin Mocha, Gruvbox
     Dark, Rose Pine, Kanagawa, Nord, Everforest, or anything else they name.
     Also ask variant if relevant (e.g. tokyonight night/storm/moon).
   - **Optional extras** (multiSelect): asdf + Go/Python/Node, `tmuxs`,
     Firefox, SSH key generation. (Caps lock -> Escape and Korean input
     are not optional; see step 3.)
3. Check the environment: `sw_vers`, `uname -m`, whether `brew` exists,
   whether the user has admin (`id -Gn | grep -qw admin`), and the display
   (`system_profiler SPDisplaysDataType`, look for a notch / "Built-in").
   Without admin, Homebrew may need to live in `~/homebrew`; tell the user
   and adjust `/opt/homebrew` paths rather than failing silently.
4. Find what already exists in `$HOME` that stow would collide with
   (`~/.zshrc`, `~/.tmux.conf`, `~/.config/{kitty,aerospace,...}`). Move
   real files (not symlinks) to `~/.dots-backup/<timestamp>/` before
   stowing. Never delete them.

## 1. Repo layout (GNU stow packages)

Each top-level dir is a stow package targeting `$HOME`
(`cd ~/dots && stow -t ~ <pkg>`):

| package  | provides |
|----------|----------|
| `shell`  | `~/.zshrc`, `~/.tmux.conf`, `~/.tmux/theme.conf` (tmux colors) |
| `term`   | `~/.config/kitty/` (`tokyonight.conf` = colors), `~/.config/alacritty/` (`theme.toml` = colors) |
| `wm`     | `~/.config/aerospace/`, `~/.config/borders/`, `~/.config/sketchybar/`, `~/.config/zathura/` |
| `claude` | `~/.claude/themes/*.json` (Claude Code custom themes) |

Not stowed: `init.lua` is a snippet for the separate nvim config repo
(`~/.config/nvim`, cloned separately; ask the user for its URL).
`pkgs.sh` is the older imperative bootstrap; this skill supersedes it but
keep it in sync if you change what gets installed.

Stow gotcha: if a target dir like `~/.claude` or `~/.tmux` already exists
as a real dir, stow links the files/subdirs inside it (fine). If a target
is a real *file*, stow refuses; back it up (step 0.4) and retry.

## 2. Packages the rice needs

Install Homebrew first if missing (`NONINTERACTIVE=1` installer), then
`eval "$(/opt/homebrew/bin/brew shellenv)"`.

Taps (third-party taps must be **trusted** on current Homebrew or installs
fail with "Refusing to load formula ... from untrusted tap"; trust per
formula, not whole taps):

```sh
brew tap nikitabobko/tap        # aerospace
brew tap FelixKratz/formulae    # sketchybar, borders
brew tap laishulu/homebrew      # macism (nvim im-select)
brew tap junikimm717/zathura    # user's zathura fork (optional, see below)
brew trust --formula felixkratz/formulae/sketchybar
brew trust --formula felixkratz/formulae/borders
brew trust --cask nikitabobko/tap/aerospace   # if prompted
brew trust --formula laishulu/homebrew/macism # if prompted
```

Core (required by the configs in this repo):

| package | why |
|---------|-----|
| `stow` | symlinks the packages |
| `tmux`, `reattach-to-user-namespace` | tmux.conf; copy-mode yank uses the latter |
| `neovim` | editor; `EDITOR`/`MANPAGER` in zshrc |
| `kitty` (cask) | primary terminal; aerospace alt-enter launches it |
| `aerospace` (cask) | tiling WM. On the personal Mac it's a locally built fork (`aerospace-dev`); on a new machine use upstream `nikitabobko/tap/aerospace` unless the user says otherwise |
| `borders` (FelixKratz) | window borders; started by aerospace `after-startup-command` |
| `sketchybar` (FelixKratz) | status bar, talks to aerospace |
| `font-jetbrains-mono-nerd-font` (cask) | used by kitty, alacritty, sketchybar, tmux glyphs |
| `pure`, `zsh-vi-mode`, `zsh-autosuggestions`, `zsh-syntax-highlighting` | sourced unconditionally by `.zshrc`; shell errors on startup without them |
| `macism` | nvim `im-select.nvim` switches input method on InsertLeave |
| tpm | `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, then `~/.tmux/plugins/tpm/bin/install_plugins` |

Optional (ask): `alacritty` (cask, secondary terminal), `zathura` +
`zathura-pdf-poppler` (from `junikimm717/zathura`; the upstream homebrew
zathura tap also works), `firefox` (aerospace alt-shift-w), `asdf` + latest
golang/python/nodejs (`pkgs.sh` `step_asdf`), `tmuxs`
(`go install github.com/junikimm717/tmuxs@latest`; zshrc binds ^F to it),
SSH key (`pkgs.sh` `step_ssh`). On a
company laptop, do not generate/replace SSH keys or touch `~/.ssh/config`
without explicit confirmation; IT may manage them.

Prefer the user's company-standard Node/Python if IT provides one; skip
asdf in that case.

## 3. Stow and start services

```sh
cd ~/dots
stow -v -t ~ shell term wm claude
brew services start sketchybar
# borders is launched by aerospace's after-startup-command; don't also run it as a service
open -a AeroSpace   # start-at-login = true in aerospace.toml
~/.tmux/plugins/tpm/bin/install_plugins
```

macOS settings the rice relies on (tell the user each one; they're
reversible):

- Keep the macOS menu bar visible. Sketchybar sits at the **bottom** and
  only shows what the menu bar doesn't (workspaces, layout, window title,
  CPU/memory/disk), so they never overlap or duplicate each other. Don't
  re-add clock/battery/volume/app name to sketchybar.
- **Auto-hide the Dock** so it doesn't sit under the bar:
  `osascript -e 'tell application "System Events" to set autohide of dock preferences to true'`.
- Grant Accessibility permission to AeroSpace when it asks (user must click).

### Caps lock -> Escape (required, not optional)

Run `pkgs.sh` `step_capslock`. It remaps with `hidutil` (Caps Lock
`0x700000039` -> Escape `0x700000029`), which applies immediately to every
keyboard, and installs `~/Library/LaunchAgents/local.remap.capslock.plist`
to reapply it at login, because `hidutil` mappings don't survive a reboot.

- `hidutil property --set` **replaces** the whole `UserKeyMapping`. If
  another remap is ever added (e.g. right command -> F18 for input
  switching), put every mapping in the same array, in both the command and
  the LaunchAgent, or the last one set wins.
- Verify: `hidutil property --get UserKeyMapping` shows the mapping, and
  `launchctl list | grep local.remap.capslock` shows the agent.
- The personal MacBook does the same thing through System Settings ->
  Keyboard -> Modifier Keys instead (`defaults -currentHost read -g
  com.apple.keyboard.modifiermapping.0-0-0`). That's per keyboard and needs
  a re-login, so prefer `hidutil` on new machines. Don't copy the
  Globe/fn -> "no action" entries from that list; the Korean setup uses
  the Globe key to switch input source.
- Caps lock is therefore never the Hangul toggle (see below).

### Korean input (required, not optional)

The user types Korean daily. Reproduce the personal MacBook's setup with
`pkgs.sh` `step_korean_ime` (run it alone: copy the function into a shell,
or `awk '/^step_korean_ime\(\) \{/{p=1} /^step_capslock\(\) \{/{p=0} p' pkgs.sh`,
since `sed` stops at the first `}` inside the Swift code):

- Input sources: **U.S.** + **Korean 2-Set (두벌식)**
  (`com.apple.inputmethod.Korean.2SetKorean`). Enabled through the Text
  Input Sources API (`TISEnableInputSource`, a short `swift -` snippet) so it
  works immediately. Writing `AppleEnabledInputSources` with `defaults` only
  applies after logging out and back in. `swift` comes with the Xcode
  Command Line Tools (Homebrew installs them).
- Switching: Globe/fn key = "Change Input Source"
  (`defaults write com.apple.HIToolbox AppleFnUsageType -int 1`), plus the
  macOS default ctrl+space / ctrl+opt+space shortcuts (symbolic hotkeys 60
  and 61; leave them as they are). Caps lock is remapped to Escape
  (`step_capslock`), so **don't** turn on "Use Caps Lock to switch to and
  from Latin".
- Korean IM preference `InputFormat = 2` (`com.apple.inputmethod.Korean`)
  and the input menu shown in the menu bar (`com.apple.TextInputMenu
  visible`), both copied from the personal machine.
- Neovim: `im-select.nvim` + `macism` (core packages) switch back to U.S.
  on InsertLeave/CmdlineLeave, so normal mode never receives Hangul. Make
  sure `macism` is on PATH and `macism` prints `com.apple.keylayout.US`.
- Fonts: kitty and sketchybar fall back to the system Korean font (Apple SD
  Gothic Neo) on their own. `font-noto-sans-cjk` (cask) is optional, for
  zathura/LaTeX.

Verify: `defaults read com.apple.HIToolbox AppleEnabledInputSources` lists
`2SetKorean`; ask the user to press Globe and type 한글 in kitty and in nvim
insert mode, then Esc and check that normal-mode keys still work. On a
managed laptop, MDM can restrict input sources; if Korean doesn't appear
in the list, tell the user so they can ask IT.

## 4. Re-theme everything

Build a palette first, then apply it to every touchpoint. Use the scheme's
**official** palette (fetch the upstream repo's palette file; don't
guess hex values). Define these semantic roles, which every file below maps
from:

| role | Tokyo Night (night) reference |
|------|------------------------------|
| bg | `#1a1b26` |
| bg_dark (deeper panels) | `#16161e` |
| bg_alt (pills, user msg bg) | `#24283b` |
| bg_hl (highlight / current line) | `#292e42` |
| selection | `#283457` |
| border | `#3b4261` |
| fg | `#c0caf5` |
| fg_dim | `#a9b1d6` |
| comment / muted | `#565f89` |
| accent (primary: focused ws, active border) | blue `#7aa2f7` |
| secondary accent | magenta `#bb9af7` |
| cyan / green / yellow / orange / red | `#7dcfff` `#9ece6a` `#e0af68` `#ff9e64` `#f7768e` |
| diff add bg / del bg | `#20303b` / `#37222c` |

Touchpoints (all in this repo unless noted). Each one keeps its colors in
one file so a swap is a rewrite of that file only:

1. **kitty** `term/.config/kitty/<scheme>.conf`: full 16-color + fg/bg +
   cursor/selection/tab colors. Prefer the scheme's official kitty theme
   file. Then change the `include` line in `kitty.conf`. Reload:
   `kitty @ load-config` or ctrl+shift+F5.
2. **alacritty** `term/.config/alacritty/theme.toml`.
3. **tmux** `shell/.tmux/theme.conf`: only the variable block at the top
   needs new values; the layout below uses the variable names. Keep
   `bg="default"` (transparent, matches kitty opacity). Reload:
   `tmux source-file ~/.tmux.conf`.
4. **sketchybar** `wm/.config/sketchybar/colors.sh`: same role names, format
   `0xAARRGGBB`; `BAR_COLOR` keeps ~`d9` alpha. Also set the layout colors
   `MODE_BSP` (accent), `MODE_MONOCLE`, `MODE_FLOAT`, `MODE_FULL`,
   `MODE_SERVICE` (a red) and `BORDER_INACTIVE`; keep them clearly distinct.
   Reload: `sketchybar --reload`.
5. **borders** `wm/.config/borders/bordersrc` sources sketchybar's
   `colors.sh`, so it needs no edits. `plugins/layout.sh` recolors the active
   border live (`borders active_color=...` updates the running instance) to
   match the current layout. Restart borders (`pkill borders; borders &`) to
   pick up a new `BORDER_INACTIVE`, and `rm $TMPDIR/sketchybar_border_color`.
6. **Claude Code** `claude/.claude/themes/<scheme-slug>.json`: format is
   `{"name", "base": "dark"|"light", "overrides": {key: "#rrggbb"}}`. Copy
   `tokyo-night.json` and remap; it already lists every useful key
   (text, inactive, subtle, claude, permission, planMode, autoAccept,
   promptBorder, bashBorder, success/error/warning, diff*,
   userMessageBackground, selectionBg, *_FOR_SUBAGENTS_ONLY, rainbow_*).
   Unknown keys are silently dropped. Activate by setting `"theme":
   "custom:<slug>"` in `~/.claude/settings.json` (or `/theme`). Diff keys
   are background tints: keep them dark and low-saturation.
7. **zathura** `wm/.config/zathura/zathurarc`: currently font only; add
   `set default-bg`, `default-fg`, `statusbar-*`, `inputbar-*`,
   `recolor-lightcolor`/`recolor-darkcolor` if the user wants it themed.
8. **Neovim** (separate repo): swap the `folke/tokyonight.nvim` plugin spec
   in `init.lua` for the scheme's nvim plugin (keep `transparent = true`
   or its equivalent, `lazy = false`, `priority = 1000`). lualine `theme =
   "auto"` follows it.
9. **pure prompt**: uses ANSI colors from the terminal, nothing to change
   unless the user asks (`zstyle :prompt:pure:path color <c>`).

Light schemes: set Claude Code `base: "light"`, make sketchybar `BAR_COLOR`
light, and flip kitty/tmux accordingly; double-check contrast of muted
text.

## 5. Verify, don't assume

- `bash -n` every sketchybar script; `tmux source-file` with no error;
  `python3 -m json.tool` the Claude theme; `aerospace reload-config`.
- **Nerd Font glyphs**: private-use characters (U+E000-U+F8FF: powerline
  caps, Font Awesome icons) can get silently stripped when writing files
  through a shell heredoc. After writing any config with glyphs, check the
  bytes (`python3 -c` printing `hex(ord(c))` for non-ASCII chars) and
  insert missing ones by codepoint from Python. Prefer Material Design
  icons (`U+F0000+`, `nf-md-*`), which survive and render in JetBrainsMono
  Nerd Font. Old FA codepoints like U+F179 may render blank.
- Screenshot to check visually:
  `screencapture -x -R0,0,<width>,40 <scratch>/bar.png` for sketchybar, and
  the bottom strip of the screen for tmux. Look at them.
- Layout indicator: `plugins/aerospace_listener.sh` (started by
  sketchybarrc, tracked by pidfile in `$TMPDIR`) pipes `aerospace subscribe
  mode-changed focus-changed focused-workspace-changed layout-changed`
  into `sketchybar --trigger aerospace_layout_change`. `layout-changed` is
  a fork-only event; on builds without it the listener probes and falls back
  to `binding-triggered`. The fork's monocle only shows in `layout-changed`
  (`accordion`), not in `%{workspace-root-container-layout}`, so the
  listener keeps per-workspace flags in `$TMPDIR/sketchybar_monocle/`. Don't use
  `on-mode-changed`/`on-focus-changed` exec-and-forget callbacks for this:
  they arrive a step behind. Never `pkill -f` the listener by path (it kills
  editors/shells that mention the path). `layout.sh` reads `%{window-layout}`,
  `%{workspace-root-container-layout}`, `%{window-is-fullscreen}`. It
  assumes the user's bsp fork (tiles = bsp, accordion = whole-workspace
  monocle); `subscribe` needs an aerospace build that has it.
- Workspace icons: `wm/.config/sketchybar/icons.sh` maps workspace -> icon
  and mirrors the semantic split in aerospace.toml's `on-window-detected`
  rules (1 terminal, 2 browser, 3 code/AI, 4 chat, 5 VMs, 6 music,
  7 settings, 8 discord, 9 geometry). Change both together.
- Bar geometry: floating, `position=bottom height=32 margin=12
  y_offset=6 corner_radius=10`; aerospace `gaps.outer.bottom = 56`
  (12 + bar + 12). At the bottom, sketchybar lifts the bar by 2x
  `y_offset` (measured with a zoomed screenshot), so 6 means 12pt.
  `outer.top = 12`, because the menu bar is already outside the usable area.
  Margin/offset match the 12px window gaps; if any of these change,
  recompute the bottom gap.

## 6. Finish

Commit on the branch, one commit per logical step (packages/stow,
services, theme). Summarize for the user: what was installed, what macOS
settings changed and how to revert them, anything that needs a manual
click (Accessibility, login items), and anything skipped.
