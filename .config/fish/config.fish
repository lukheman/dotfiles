# if status is-interactive
# and not set -q TMUX
#     exec tmux
# end

function open_project
  # Gunakan fd untuk mencari direktori di tingkat pertama dalam folder Code
  set selected_project (fd . $HOME/Code/ --type d -d 1 | fzf --reverse)

  # Periksa apakah selected_project tidak kosong sebelum pindah direktori
  if test -n "$selected_project"
    cd "$selected_project"
    echo "Berada di directory: $selected_project"
  else
    echo "Tidak ada directory yang dipilih."
  end
end

function f
  if test (count $argv) -eq 0
    set selected_file (fd --type f --hidden --follow --exclude .git --exclude .local --exclude .cache --exclude env --exclude .ssh --exclude .cargo . | fzf --reverse --preview="bat --color=always {}")
    if test -n "$selected_file"
        $EDITOR "$selected_file"
    end
  else
    nvim $argv
  end
end

function shon
    eval (ssh-agent -c)
    ssh-add ~/.ssh/akmal
end

fish_add_path "/home/akmal/fvm/bin"

# # Setiap kali pindah direktori, simpan ke file
# function save_pwd --on-variable PWD
#     echo $PWD > ~/.last_dir
# end
#
# # Saat shell dimulai, cd ke direktori terakhir jika ada
# if test -f ~/.last_dir set last_dir (cat ~/.last_dir) if test -d $last_dir cd $last_dir
#     end
# end

# di config.fish (aman di-commit)
if test -f ~/.config/fish/secrets.fish
    source ~/.config/fish/secrets.fish
end

export EDITOR="nvim"
export DESKTOP_SESSION="bspwm"
export TMUXP_CONFIGDIR=$HOME/.tmuxp
export ANTHROPIC_AUTH_TOKEN=ollama
export ANTHROPIC_API_KEY=""
export ANTHROPIC_BASE_URL=http://localhost:11434

# export QT_QPA_PLATFORMTHEME="qt5ct"

# wayland fix
# export QT_QPA_PLATFORM=wayland

# export XDG_CURRENT_DESKTOP=hyprland

#export XDG_SESSION_DESKTOP=hyprland
#export XDG_CURRENT_SESSION_TYPE=wayland
#export GDK_BACKEND="wayland,x11"
#export MDZ_ENABLE_WAYLAND=1

# set -x FZF_DEFAULT_OPTS '--bind=tab:down,shift-tab:up'

# set -Ux XDG_CURRENT_DESKTOP Hyprland

# nvm
set -x NVM_DIR $HOME/.nvm
set -x PATH $NVM_DIR/bin $PATH

alias op=open_project
alias py=python

# general
alias ls="exa --icons --sort type"
alias lsa="ls -a"
# alias cat="bat"
alias ncm="ncmpcpp"

# config
alias viconf="cd ~/.config/nvim"

# text editor
alias v="nvim"
alias vihb="nvim -c \"colorscheme habamax\""
alias hx="helix"
alias vidb="nvim -c \":DBUI\""

# git
alias gst="git status"
alias push="git push origin main"
alias pull="git pull origin main"
alias ga="git add"
alias gcm="git commit"

# translate shell
alias trid="trans en:id"
alias tred="trans id:ed"

# laravel
alias artisan="php artisan"
alias serv="php artisan serve"
alias migrate="php artisan migrate"
alias migrate:fresh="php artisan migrate:fresh"
alias migrate:seed="php artisan migrate:fresh --seed"

alias y="yazi"
# alias aplikasita="php artisan serve --port 8080"

# Created by `pipx` on 2024-07-20 10:24:03
set PATH $PATH /home/akmal/.local/bin
set -xg PATH "$HOME/development/flutter/bin:$PATH"

set -U fish_user_paths $HOME/.config/composer/vendor/bin $fish_user_paths

# set -gx QT_QPA_PLATFORM xcb
# set -gx QT_QPA_PLATFORM xcb

set -x PATH /usr/lib/jvm/java-17-openjdk/bin $PATH
set -x JAVA_HOME /usr/lib/jvm/java-17-openjdk

# Android SDK
set -x ANDROID_SDK_ROOT /opt/android-sdk
set -x PATH $PATH $ANDROID_SDK_ROOT/platform-tools
set -x PATH $PATH $ANDROID_SDK_ROOT/tools/bin
set -x PATH $PATH $ANDROID_SDK_ROOT/emulator
set -x PATH $PATH $ANDROID_SDK_ROOT/tools

starship init fish | source
atuin init fish | source
zoxide init fish | source

# phpenv setup
set -x PATH $HOME/.phpenv/bin $PATH
status --is-interactive; and source (phpenv init -|psub)
