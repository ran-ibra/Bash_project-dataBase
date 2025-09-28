#!/usr/bin/env bash

prompt(){ 
	read -rp "$1" REPLY; }
has_cmd(){
       	command -v "$1" >/dev/null 2>&1;}
print_table_file(){
  local file="$1"
  if [[ ! -s "$file" ]]; then echo "(empty)"; return; fi
  if has_cmd column; then grep -v '^#' "$file" | column -t -s '|'
  else grep -v '^#' "$file"
  fi
}


valid_db_name(){
       	[[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]]; }
db_path(){
       	echo "$DBS_DIR/$1"; }
db_exists(){
       	[[ -d "$(db_path "$1")" ]]; }
require_db(){
       	[[ -n "$CURRENT_DB" ]] || { echo "✗ No DB connected"; return 1; }; }



is_int()    { [[ "$1" =~ ^-?[0-9]+$ ]]; }
is_float()  { [[ "$1" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; }
is_date()   { [[ "$1" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; }  
is_string() { [[ "$1" != *"|"* ]]; }

validate_value(){  # ($type, $value)
  case "$1" in
    int)    is_int "$2" ;;
    float)  is_float "$2" ;;
    date)   is_date "$2" ;;
    string) is_string "$2" ;;
    *) false ;;
  esac
}

