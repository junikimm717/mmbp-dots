#!/bin/sh

# somewhat vibed pkgs script

set -e

BREW="/opt/homebrew/bin/brew"

step_homebrew() {
  [ -f "$BREW" ] && return
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

step_packages() {
  eval "$($BREW shellenv)"

  brew tap nikitabobko/tap || true
  brew tap FelixKratz/formulae || true
  brew tap laishulu/homebrew || true
  # newer Homebrew refuses third-party formulae until trusted
  brew trust --formula felixkratz/formulae/sketchybar || true
  brew trust --formula felixkratz/formulae/borders || true

  brew install stow tmux reattach-to-user-namespace neovim kitty asdf macism \
    aerospace borders sketchybar firefox font-jetbrains-mono-nerd-font \
    pure zsh-vi-mode zsh-autosuggestions zsh-syntax-highlighting

  [ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
}

step_start_services() {
  eval "$($BREW shellenv)"
  brew services start sketchybar || true
  # sketchybar lives at the bottom; auto-hide the Dock so they don't collide
  osascript -e 'tell application "System Events" to set autohide of dock preferences to true' || true
}

step_asdf() {
  eval "$($BREW shellenv)"
  . /opt/homebrew/opt/asdf/libexec/asdf.sh

  asdf plugin add golang  || true
  asdf plugin add python  || true
  asdf plugin add nodejs  || true

  GO_VER=$(asdf latest golang)
  PY_VER=$(asdf latest python)
  NODE_VER=$(asdf latest nodejs)

  asdf install golang "$GO_VER"
  asdf set -u golang "$GO_VER"

  asdf install python "$PY_VER"
  asdf set -u python "$PY_VER"

  asdf install nodejs "$NODE_VER"
  asdf set -u nodejs "$NODE_VER"

  asdf reshim
}

step_go_tools() {
  . /opt/homebrew/opt/asdf/libexec/asdf.sh
  go install github.com/junikimm717/tmuxs@latest
  asdf reshim golang
}

step_korean_ime() {
  # Korean 2-Set (두벌식) next to U.S. Switch with Globe/fn or ctrl+space
  # (macOS default shortcuts). Caps lock is remapped to Escape (step_capslock),
  # so it is NOT the Hangul toggle. nvim's im-select.nvim (via macism) drops
  # back to U.S. on InsertLeave.

  # Enable through the Text Input Sources API: takes effect immediately,
  # whereas writing AppleEnabledInputSources only applies after re-login.
  swift - <<'EOF'
import Carbon
let id = "com.apple.inputmethod.Korean.2SetKorean"
let filter = [kTISPropertyInputSourceID as String: id] as CFDictionary
guard let list = TISCreateInputSourceList(filter, true)?.takeRetainedValue() as? [TISInputSource], !list.isEmpty else {
  print("not found: \(id)"); exit(1)
}
for s in list {
  let err = TISEnableInputSource(s)
  print("enable \(id): \(err == noErr ? "ok" : "error \(err)")")
}
EOF

  # Globe/fn key: 1 = "Change Input Source"
  defaults write com.apple.HIToolbox AppleFnUsageType -int 1
  # Korean IM option as set on the personal MacBook
  defaults write com.apple.inputmethod.Korean InputFormat -int 2
  # show the input menu (EN / 한) in the menu bar
  defaults write com.apple.TextInputMenu visible -bool true
}

step_capslock() {
  hidutil property --set '{
    "UserKeyMapping":[
      {"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029}
    ]
  }'

  mkdir -p ~/Library/LaunchAgents

  cat > ~/Library/LaunchAgents/local.remap.capslock.plist <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
 "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
 <dict>
  <key>Label</key><string>local.remap.capslock</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029}]}</string>
  </array>
  <key>RunAtLoad</key><true/>
 </dict>
</plist>
EOF

  launchctl load ~/Library/LaunchAgents/local.remap.capslock.plist || true
}

step_ssh() {
  mkdir -p ~/.ssh
  KEY=~/.ssh/id_ed25519
  [ -f "$KEY" ] || ssh-keygen -t ed25519 -f "$KEY" -N ""

  CONFIG=~/.ssh/config
  touch "$CONFIG"

  if ! grep -q "^Host github.com" "$CONFIG"; then
    cat >> "$CONFIG" <<EOF

Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
EOF
  fi

  pbcopy < ~/.ssh/id_ed25519.pub

  chmod 600 ~/.ssh/*
}

############################################################
# Select which steps run
############################################################

step_homebrew
step_packages
step_start_services
step_asdf
step_go_tools
step_korean_ime
step_capslock
step_ssh

echo "Bootstrap completed."
