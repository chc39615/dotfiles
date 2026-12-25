## get rid of command not found ##
alias cd..='cd ..'
 
## a quick way to get out of current directory ##
alias ..='cd ..'
alias ...='cd ../../'
alias ....='cd ../../../'
alias .....='cd ../../../../'
alias .4='cd ../../../../'
alias .5='cd ../../../../../'

## Colorize the grep command output for ease of use (good for log files)##
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'


# create directory recursive
alias mkdir='mkdir -pv'

alias path='echo -e ${PATH//:/\\n}'
alias now='date +"%Y-%m-%d %T (%a)" | tr "[:lower:]" "[:upper:]"'
alias nowtime='date +%T'
alias nowdate='date +"%Y-%m-%d"'


# do not delete / or prompt if deleting more than 3 files at a time #
# 互動確認只給人用:agent 的 shell 沒人回答提示,rm/mv/cp 會卡住。
# Claude Code 有 CLAUDECODE、Codex 指令有 CODEX_THREAD_ID;Codex TUI 的 shell snapshot 兩個都沒有,靠 stdin 不是 tty 判斷
if [[ -t 0 && -z $CLAUDECODE && -z $CODEX_THREAD_ID ]]; then
alias rm='rm -i'
 
# confirmation #
alias mv='mv -i'
alias cp='cp -i'
alias ln='ln -i'
fi
 
## set some other defaults ##
alias df='df -H'
alias du='du -ch'

## git
alias gitlog='git log --oneline -10'

## fix mouse
alias fixmouse="printf '\033[?1000l\033[?1002l\033[?1003l\033[?1006l'"
# as ssh client: reset mouse tracking whenever ssh exits (incl. disconnect)
ssh() { command ssh "$@"; local rc=$?; fixmouse; return $rc; }
# as ssh host: on login, reset the client terminal's stuck mouse mode (after a dropped session)
[[ -n $SSH_CONNECTION && -z $TMUX ]] && fixmouse

# unraid NAS: mount /mnt/user on ~/mnt/unraid (sshfs, Linux only)
# nasmount [ro|rw]: read-only by default; ssh logs in as root, so files created with rw belong to root
if [[ $OSTYPE == linux* ]]; then
  nasmount() {
    local mode=${1:-ro} m=~/mnt/unraid
    [[ $mode == (ro|rw) ]] || { echo "usage: nasmount [ro|rw]"; return 2; }
    if mountpoint -q "$m"; then
      echo "already mounted ($(findmnt -no OPTIONS "$m" | cut -d, -f1)): $m; run nasumount first to change mode"
      return 1
    fi
    command mkdir -p "$m"
    sshfs unraid:/mnt/user "$m" -o "$mode,reconnect,ServerAliveInterval=15" && echo "mounted ($mode): $m"
  }
  alias nasumount='fusermount3 -u ~/mnt/unraid'
fi
