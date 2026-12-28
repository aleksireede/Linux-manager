# Shared Linux-Manager shell configuration for Bash and Zsh.

# Check for an executable in PATH without treating aliases or functions as
# installed applications. Bash and Zsh use different options for this.
_lm_has_executable() {
    if [ -n "${ZSH_VERSION:-}" ]; then
        whence -p "$1" >/dev/null 2>&1
    else
        type -P "$1" >/dev/null 2>&1
    fi
}

export EDITOR=nano
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-wayland}"
export PATH="$PATH:$HOME/.local/bin"

if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
    if [ -n "${UID:-}" ]; then
        _lm_uid="$UID"
    else
        _lm_uid="$(id -u)"
    fi
    export XDG_RUNTIME_DIR="/run/user/$_lm_uid"
fi
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"

if _lm_has_executable pacman; then
    export QT_PLUGIN_PATH="${QT_PLUGIN_PATH:-/usr/lib/qt/plugins}"
fi

if [ -x /usr/bin/starship ]; then
    if [ -n "${BASH_VERSION:-}" ]; then
        eval "$(/usr/bin/starship init bash)"
    elif [ -n "${ZSH_VERSION:-}" ]; then
        eval "$(/usr/bin/starship init zsh)"
    fi
fi

alias localip='ip -br addr'
alias extip='dig -4 TXT +short o-o.myaddr.l.google.com @ns1.google.com'
alias path='printf "%s\n" "$PATH" | tr ":" "\n"'

if _lm_has_executable ugrep; then
    alias grep='ugrep --color=auto'
    alias fgrep='ugrep -F --color=auto'
    alias egrep='ugrep -E --color=auto'
    alias hgrep='history | ugrep'
else
    alias hgrep='history | grep'
fi

if _lm_has_executable fastfetch; then
    _lm_fetch=fastfetch
elif _lm_has_executable screenfetch; then
    _lm_fetch=screenfetch
else
    _lm_fetch=
fi

ff() {
    [ -n "$_lm_fetch" ] || return 0
    if _lm_has_executable lolcat; then
        "$_lm_fetch" | lolcat
    else
        "$_lm_fetch"
    fi
}
alias neofetch='ff'

mnt() {
    mount |
        awk '{ printf "%s\t%s\n", $1, $3 }' |
        column -t |
        grep '^/dev/' |
        sort
}

if _lm_has_executable eza; then
    alias ls='eza --all --long --group-directories-first --icons=auto'
    alias la='eza -a --group-directories-first --icons=auto'
    alias ll='eza -l --group-directories-first --icons=auto'
    alias lt='eza -aT --group-directories-first --icons=auto'
    alias l.='eza -ald .* --icons=auto'
fi

if _lm_has_executable bat; then
    alias cat='bat --style=header,snip,changes'
fi
if [ ! -x /usr/bin/yay ] && [ -x /usr/bin/paru ]; then
    alias yay='paru'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
mkcd() { mkdir -p "$1" && cd "$1"; }

alias cp='cp -iv'
alias mv='mv -iv'
alias mkdir='mkdir -pv'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias cls='clear'
alias dir='dir --color=auto'
alias vdir='vdir --color=auto'

tarnow() {
    _lm_archive="$1"
    shift
    tar -acf "${_lm_archive}.tar.gz" "$@"
}
alias untar='tar -xf'

extract() {
    if [ ! -f "$1" ]; then
        echo "File not found."
        return 1
    fi
    case "$1" in
        *.tar.bz2) tar xjf "$1" ;;
        *.tar.gz) tar xzf "$1" ;;
        *.tar.xz) tar xJf "$1" ;;
        *.tar.zst) tar --zstd -xf "$1" ;;
        *.tar) tar xf "$1" ;;
        *.zip) unzip "$1" ;;
        *.7z) 7z x "$1" ;;
        *.rar) unrar x "$1" ;;
        *) echo "Unsupported archive."; return 1 ;;
    esac
}

if _lm_has_executable dnf5; then
    alias update='sudo dnf5 upgrade --refresh -y'
    alias install='sudo dnf5 install -y'
    alias remove='sudo dnf5 remove -y'
    alias listpkg='dnf5 repoquery --userinstalled --qf "%{name}"'
    alias upd='sudo dnf5 upgrade --refresh -y'
    cleanup() { sudo dnf5 autoremove -y; }
elif _lm_has_executable dnf; then
    alias update='sudo dnf upgrade --refresh -y'
    alias install='sudo dnf install -y'
    alias remove='sudo dnf remove -y'
    alias listpkg='dnf repoquery --userinstalled --qf "%{name}"'
    alias upd='sudo dnf upgrade --refresh -y'
    cleanup() { sudo dnf autoremove -y; }
elif _lm_has_executable apt; then
    alias update='sudo apt update && sudo apt upgrade -y'
    alias install='sudo apt install -y'
    alias remove='sudo apt remove -y'
    alias listpkg='apt list --installed'
elif _lm_has_executable paru; then
    alias update='paru -Syu --skipreview --needed'
    alias install='paru -S --skipreview --needed'
    alias remove='paru -Rns'
    alias listpkg='paru -Qenq'
    alias listaur='paru -Qemq'
    alias upd='paru -Syu --skipreview --needed'
elif _lm_has_executable yay; then
    alias update='yay -Syu --skipreview --needed'
    alias install='yay -S --skipreview --needed'
    alias remove='yay -Rns'
    alias listpkg='yay -Qenq'
    alias listaur='yay -Qemq'
    alias upd='yay -Syu --skipreview --needed'
elif _lm_has_executable pikaur; then
    alias update='pikaur -Syu'
    alias install='pikaur -S --needed'
    alias remove='pikaur -Rns'
    alias listpkg='pikaur -Qenq'
    alias listaur='pikaur -Qemq'
elif _lm_has_executable pakku; then
    alias update='pakku -Syu'
    alias install='pakku -S --needed'
    alias remove='pakku -Rns'
    alias listpkg='pakku -Qenq'
    alias listaur='pakku -Qemq'
elif _lm_has_executable aura; then
    alias update='aura -Syu && aura -Au'
    alias install='aura -S --needed'
    alias remove='aura -Rns'
    alias listpkg='aura -Qenq'
    alias listaur='aura -Qmq'
elif _lm_has_executable pacman; then
    alias update='sudo pacman -Syu'
    alias install='sudo pacman -S --needed'
    alias remove='sudo pacman -Rns'
    alias listpkg='pacman -Qenq'
    alias upd='sudo pacman -Syu'
    alias grubup='sudo update-grub'
    alias rmpkg='sudo pacman -Rdd'
    fixpacman() { sudo rm -f /var/lib/pacman/db.lck; }
    cleanup() { pacman -Qtdq | xargs -r sudo pacman -Rns; }
fi

if _lm_has_executable pacman && _lm_has_executable reflector; then
    alias mirror='sudo reflector --country Finland,Sweden,Estonia,Germany --protocol https --latest 20 --sort rate --save /etc/pacman.d/mirrorlist'
    alias mirrorfi='sudo reflector --country Finland --protocol https --latest 10 --sort rate --save /etc/pacman.d/mirrorlist'
    alias mirrorworld='sudo reflector --protocol https --latest 30 --sort rate --save /etc/pacman.d/mirrorlist'
fi

alias hw='hwinfo --short'
alias psmem='ps auxf | sort -nr -k4'
alias psmem10='ps auxf | sort -nr -k4 | head'
alias jctl='journalctl -p3 -xb'
if _lm_has_executable pacman; then
    alias big="expac -H M '%m\t%n' | sort -h | nl"
    alias gitpkg='pacman -Q | grep "-git" | wc -l'
    alias rip="expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"
elif _lm_has_executable dnf5; then
    alias big='dnf5 repoquery --installed --qf "%{size}\t%{name}" | sort -h | nl'
    alias gitpkg='rpm -qa | grep -- "-git" | wc -l'
elif _lm_has_executable dnf; then
    alias big='dnf repoquery --installed --qf "%{size}\t%{name}" | sort -h | nl'
    alias gitpkg='rpm -qa | grep -- "-git" | wc -l'
fi

alias please='sudo'
alias helpme='cht.sh --shell'
if _lm_has_executable pacdiff; then
    alias pacdiff='sudo -H DIFFPROG=meld pacdiff'
fi

if _lm_has_executable fortune &&
   _lm_has_executable cowsay &&
   _lm_has_executable lolcat; then
    clear
    fortune | cowsay -f tux | lolcat
fi

unset _lm_fetch _lm_uid _lm_archive
