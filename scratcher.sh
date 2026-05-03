#!/bin/bash

usage() {
  echo -e "\n"
  echo "╔══════════════════════════════════════════╗"
  echo "║                                          ║"
  echo "║    \  \    /    /    \  \    /    /      ║"
  echo "║     \  \  /    /      \  \  /    /       ║"
  echo "║      \  \/    /        \  \/    /        ║"
  echo "║    ___\      /__________\      /___      ║"
  echo "║   /    \    / (o)    (o) \    /    \     ║"
  echo "║  /    __\  /___\    /___  \  /__    \    ║"
  echo "║  \   /    /    /    \    \    \   \  /   ║"
  echo "║   \_/    /    /  __  \    \    \_/ \/    ║"
  echo "║          \   /  /  \  \   /              ║"
  echo "║           \_/  /    \  \_/               ║"
  echo "║               /      \                   ║"
  echo "║              /________\                  ║"
  echo "║                                          ║"
  echo "║          S C R A T C H E R               ║"
  echo "║             🧠  hug0x-sec                ║"
  echo "╚══════════════════════════════════════════╝"
  echo -e "\n Usage:"
  
  echo -e "\nGENERAL SEARCH"
  echo -e "\n$0 -b -d <path> -m <f|d|a>"
  echo -e "\nf -> file"
  echo -e "\nd -> directory"
  echo -e "\na -> all"

  echo -e "\nSPECIFIC SEARCH"
  echo -e "\n$0 -d <path> -m <f|d|a> [options]"

  echo -e "\n File Options:"
  echo "  -t                      show hidden"
  echo "  -n <name>               name"
  echo "  -k <word>               contains word"
  echo "  -e <extension>          file extension"

  echo -e "\n Permissions:"
  echo "  --rwx-user              rwx perms for actual user"
  echo "  --rwx-group             rwx perms for actual users group"
  echo "  --user <user>           user"
  echo "  --group <group>         group"
  echo "  --perm <rwx>            perms for --user"
  echo "  --suid                  SUID files"
  echo "  --sgid                  SGID files"
  exit 1
}

# Variables

BUSQUEDA_GENERAL=0
DIR=""
NAME=""
KEYWORD=""
SHOW_HIDDEN=0
EXTENSION=""
MATCH_TYPE="f"
RWX_USER=0
RWX_GROUP=0
SUID=0
SGID=0
FILTER_USER=""
FILTER_GROUP=""
PERM_STRING=""


# Argument parsing

while [[ $# -gt 0 ]]; do
  case $1 in
    -b) BUSQUEDA_GENERAL=1 ;;
    -d) DIR="$2"; shift ;;
    -n) NAME="$2"; shift ;;
    -k) KEYWORD="$2"; shift ;;
    -t) SHOW_HIDDEN=1 ;;
    -e) EXTENSION="$2"; shift ;;
    -m) MATCH_TYPE="$2"; shift ;;
    --rwx-user) RWX_USER=1 ;;
    --rwx-group) RWX_GROUP=1 ;;
    --user) FILTER_USER="$2"; shift ;;
    --group) FILTER_GROUP="$2"; shift ;;
    --perm) PERM_STRING="$2"; shift ;;
    --suid) SUID=1 ;;
    --sgid) SGID=1 ;;
    *) usage ;;
  esac
  shift
done

[[ -z "$DIR" ]] && usage
[[ ! -d "$DIR" ]] && echo "❌ Directorio no válido: $DIR" && exit 1


# Helpers

build_find_type() {
  case $MATCH_TYPE in
    f) echo "-type f" ;;
    d) echo "-type d" ;;
    a) echo "" ;;
    *) echo "-type f" ;;
  esac
}

run_find_ls() {
  find "$DIR" $1 -print0 2>/dev/null | xargs -0 -r ls -la
}


# General Search

run_general_search() {
  FIND_TYPE=$(build_find_type)

  echo -e "\n Hidden:"
  run_find_ls "$FIND_TYPE -name \".*\""

  echo -e "\n 'Backup' en el nombre:"
  run_find_ls "$FIND_TYPE -iname \"*backup*\""

  echo -e "\n Logs:"
  run_find_ls "$FIND_TYPE \( -iname \"*.log\" -o -iname \"*log*\" \)"

  echo -e "\n Config:"
  run_find_ls "$FIND_TYPE \( -iname \"*.conf\" -o -iname \"*.cfg\" -o -iname \"*config*\" \)"

  echo -e "\n🔐 SUID:"
  run_find_ls "-type f -perm -4000"

  echo -e "\n🚨 SGID:"
  run_find_ls "-type f -perm -2000"

  echo -e "\n👤 rwx for $(whoami):"
  run_find_ls "-type f -user $(whoami) -perm -700"
}

# Specific Search

run_specific_search() {
  FIND_TYPE=$(build_find_type)

  echo -e "\n Specific Search On ($DIR)..."

  [[ $SHOW_HIDDEN -eq 1 ]] && run_find_ls "$FIND_TYPE -name \".*\""
  [[ -n "$NAME" ]] && run_find_ls "$FIND_TYPE -name \"$NAME\""
  [[ -n "$KEYWORD" ]] && run_find_ls "$FIND_TYPE -iname \"*$KEYWORD*\""
  [[ -n "$EXTENSION" ]] && run_find_ls "$FIND_TYPE -iname \"*.$EXTENSION\""

  [[ $RWX_USER -eq 1 ]] && run_find_ls "-type f -user $(whoami) -perm -700"
  [[ $RWX_GROUP -eq 1 ]] && run_find_ls "-type f -group $(id -gn) -perm -070"
  [[ -n "$FILTER_USER" ]] && run_find_ls "$FIND_TYPE -user \"$FILTER_USER\""
  [[ -n "$FILTER_GROUP" ]] && run_find_ls "$FIND_TYPE -group \"$FILTER_GROUP\""
  [[ $SUID -eq 1 ]] && run_find_ls "-type f -perm -4000"
  [[ $SGID -eq 1 ]] && run_find_ls "-type f -perm -2000"

  # Búsqueda por permisos personalizados
  if [[ -n "$PERM_STRING" && -n "$FILTER_USER" ]]; then
    case "$PERM_STRING" in
      r)   PERM_BIN=400 ;;
      w)   PERM_BIN=200 ;;
      x)   PERM_BIN=100 ;;
      rw)  PERM_BIN=600 ;;
      rx)  PERM_BIN=500 ;;
      wx)  PERM_BIN=300 ;;
      rwx) PERM_BIN=700 ;;
      *) echo "❌ Permiso inválido: $PERM_STRING"; exit 1 ;;
    esac

    run_find_ls "$FIND_TYPE -user \"$FILTER_USER\" -perm -$PERM_BIN"
  fi
}


# Execution

if [[ $BUSQUEDA_GENERAL -eq 1 ]]; then
  run_general_search
else
  run_specific_search
fi
