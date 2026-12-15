shopt -s histappend
HISTCONTROL=ignoreboth
HISTSIZE=32768
HISTFILESIZE=$HISTSIZE

eff() {
  local file
  file=$(ff) && [[ -n $file ]] && "$EDITOR" "$file" "$@"
}

zd() {
  if (( $# == 0 )); then
    builtin cd ~ || return
  elif [[ -d $1 ]]; then
    builtin cd "$1" || return
  else
    z "$@" || return
    printf " "
    pwd
  fi
}
