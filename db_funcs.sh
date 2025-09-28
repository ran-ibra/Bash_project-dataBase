#!/usr/bin/env bash

prompt(){
       	read -rp "$1" REPLY; }
valid_db_name(){
       	[[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]];
} 
db_path(){
       	echo "$DBS_DIR/$1"; 
}
db_exists(){
       	[[ -d "$(db_path "$1")" ]]; 
}


db_create(){
  prompt "Database name: "
  local name="${REPLY:-}"
  [[ -z "$name" ]] && { echo "✗ Empty"; return; }
  valid_db_name "$name" || { echo "✗ Invalid. Use letters/digits/_/- (start with letter/_)."; return; }
  db_exists "$name" && { echo "✗ Exists"; return; }
  mkdir -p "$(db_path "$name")"
  echo "✓ Created '$name'"
}

db_list(){
  local items
  items=$(ls -1 "$DBS_DIR" 2>/dev/null || true)
  if [[ -z "$items" ]]; then
    echo "(no databases yet)"
  else
    printf "%s\n" "$items" | sort
  fi
}

db_use(){
  prompt "Connect to database: "
  local name="${REPLY:-}"
  db_exists "$name" || { echo "✗ Not found"; return; }
  CURRENT_DB="$name"
  echo "✓ Connected to '$CURRENT_DB'"
  db_menu 
}

db_drop(){
  prompt "Drop database: "
  local name="${REPLY:-}"
  db_exists "$name" || { echo "✗ Not found"; return; }
  read -rp "Type YES to confirm: " yn
  [[ "$yn" == "YES" ]] || { echo "Canceled."; return; }
  rm -rf -- "$(db_path "$name")"
  [[ "$CURRENT_DB" == "$name" ]] && CURRENT_DB=""
  echo "✓ Dropped '$name'"
}


