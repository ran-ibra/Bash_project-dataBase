#!/usr/bin/env bash

set -euo pipefail


BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DBS_DIR="$BASE_DIR/dbs" 
CURRENT_DB=""

mkdir -p "$DBS_DIR"
source "$BASE_DIR/helpers.sh"
source "$BASE_DIR/db_funcs.sh"


source "$BASE_DIR/setting.sh"
source "$BASE_DIR/table_ops.sh"
source "$BASE_DIR/row_insert.sh"
source "$BASE_DIR/row_select.sh"
source "$BASE_DIR/row_mutate.sh"
source "$BASE_DIR/table_menu.sh" s



main_menu(){
  while true; do
    echo
    echo "Main Menu:"
    echo "1) Create Database"
    echo "2) List Databases"
    echo "3) Connect To Database"
    echo "4) Drop Database"
    echo "0) Exit"
    [[ -n "$CURRENT_DB" ]] && echo "   (Connected: $CURRENT_DB)"
    read -rp "Choose: " ans
    case "${ans:-}" in
      1) db_create ;;
      2) db_list ;;
      3) db_use ;;
      4) db_drop ;;
      0) exit 0 ;;
      *) echo "Invalid" ;;
    esac
  done
}

main_menu

