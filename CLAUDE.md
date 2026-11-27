# dots

macOS dotfiles (aerospace + sketchybar + borders, kitty, tmux, zsh, nvim),
managed as GNU stow packages: `shell/`, `term/`, `wm/`, `claude/`, each
stowed into `$HOME` with `stow -t ~ <pkg>`.

**Setting up a new machine or changing the colorscheme?** Follow the
`bootstrapping-dots` skill: `.agents/skills/bootstrapping-dots/SKILL.md`
(also linked as `.claude/skills/bootstrapping-dots`). Read it before
installing anything. In short: install only the packages the rice uses (no
Brewfile dumps), stow, start services, then re-theme every touchpoint from
one palette.

Conventions:
- Each component keeps its colors in one file (`shell/.tmux/theme.conf`,
  `wm/.config/sketchybar/colors.sh`, `term/.config/kitty/<scheme>.conf`,
  `term/.config/alacritty/theme.toml`, `claude/.claude/themes/*.json`,
  `wm/.config/borders/bordersrc`). Change colors there, not inline.
- Edit files in this repo, never the symlink targets' copies elsewhere.
- Keep `pkgs.sh` in sync with the skill's package list.
