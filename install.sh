#!/usr/bin/env bash
# install.sh
# Jalankan dari dalam folder dotfiles ini (bukan hasil clone otomatis).
# Fokus: symlink konfigurasi secara aman (tidak menimpa config lama tanpa backup).
set -euo pipefail

# Script ini dijalankan DARI DALAM folder dotfiles, jadi source-nya
# adalah lokasi script itu sendiri, bukan hasil clone.
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

log() { echo -e "\n==> $*"; }

# Backup file/dir asli jika ada dan BUKAN symlink (supaya tidak kehilangan config lama)
backup_if_needed() {
  local target="$1"

  [ -e "$target" ] || [ -L "$target" ] || return 0

  # Kalau sudah symlink (biasanya dari run sebelumnya), tidak perlu backup
  if [ -L "$target" ]; then
    return 0
  fi

  local rel="${target#$HOME/}"
  local dest="$BACKUP_DIR/$rel"
  mkdir -p "$(dirname "$dest")"
  echo "  [backup] $target -> $dest"
  mv "$target" "$dest"
}

# Backup lalu symlink src -> dest
link_item() {
  local src="$1"
  local dest="$2"
  backup_if_needed "$dest"
  mkdir -p "$(dirname "$dest")"
  ln -sfn "$src" "$dest"
  echo "  [link]   $dest -> $src"
}

log "Menyiapkan direktori target..."
mkdir -p "$HOME/.config" "$HOME/.local/bin" \
         "$HOME/.local/share/fonts" "$HOME/.local/share/themes" "$HOME/.local/share/wallpapers"

log "Menggunakan dotfiles dari: $DOTFILES_DIR"

log "Symlink isi .config..."
if [ -d "$DOTFILES_DIR/.config" ]; then
  for dir in "$DOTFILES_DIR/.config"/*; do
    name="$(basename "$dir")"
    if [ "$name" = "nvim" ]; then
      echo "  [skip]   nvim (dikelola sendiri)"
      continue
    fi
    link_item "$dir" "$HOME/.config/$name"
  done
fi

log "Symlink .local/bin..."
if [ -d "$DOTFILES_DIR/.local/bin" ]; then
  for file in "$DOTFILES_DIR/.local/bin"/*; do
    name="$(basename "$file")"
    link_item "$file" "$HOME/.local/bin/$name"
  done
fi

log "Symlink file home (.zshrc, .tmux.conf)..."
[ -f "$DOTFILES_DIR/home/.zshrc" ] && link_item "$DOTFILES_DIR/home/.zshrc" "$HOME/.zshrc"
[ -f "$DOTFILES_DIR/home/.tmux.conf" ] && link_item "$DOTFILES_DIR/home/.tmux.conf" "$HOME/.tmux.conf"
[ -f "$DOTFILES_DIR/home/.tmux-theme.conf" ] && link_item "$DOTFILES_DIR/home/.tmux-theme.conf" "$HOME/.tmux-theme.conf"

log "Symlink share (fonts, themes, wallpapers)..."
for kind in fonts themes wallpapers; do
  src_dir="$DOTFILES_DIR/.local/share/$kind"
  [ -d "$src_dir" ] || continue
  for item in "$src_dir"/*; do
    name="$(basename "$item")"
    link_item "$item" "$HOME/.local/share/$kind/$name"
  done
done

log "Update xdg user dirs..."
xdg-user-dirs-update

if [ -d "$BACKUP_DIR" ]; then
  log "Selesai. Config lama (jika ada) dibackup di: $BACKUP_DIR"
else
  log "Selesai. Tidak ada config lama yang perlu dibackup."
fi
