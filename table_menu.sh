#!/usr/bin/env bash
db_menu(){
  while [[ -n "${CURRENT_DB:-}" ]]; do
    echo
    echo "DB: $CURRENT_DB"
    echo "1) Create Table"
    echo "2) List Tables"
    echo "3) Drop Table"
    echo "4) Insert into Table"
    echo "5) Select From Table"
    echo "6) Delete From Table"
    echo "7) Update Table"
    echo "9) Disconnect (Back)"
    echo "0) Exit"
    read -rp "Choose: " b
    case "${b:-}" in
      1) table_create ;;
      2) table_list ;;
      3) table_drop ;;
      4) row_insert ;;
      5) row_select ;;
      6) row_delete ;;
      7) row_update ;;
      9) echo "Back."; CURRENT_DB="";;
      0) exit 0 ;;
      *) echo "Invalid" ;;
    esac
  done
}

