#!/usr/bin/env bash
table_create(){
  require_db || return
  read -rp "Table name: " t
  [[ -z "$t" ]] && { echo "✗ Empty"; return; }
  mkdir -p "$DBS_DIR/$CURRENT_DB"

  read -rp "How many columns? " n
  [[ "$n" =~ ^[1-9][0-9]*$ ]] || { echo "✗ Invalid number"; return; }

  local cols=() types=() name ty
  for ((i=1;i<=n;i++)); do
    read -rp "Col #$i name: " name
    [[ -z "$name" ]] && { echo "✗ Empty name"; return; }
    read -rp "Col #$i type [int|float|string|date]: " ty
    [[ "$ty" =~ ^(int|float|string|date)$ ]] || { echo "✗ Invalid type"; return; }
    cols+=("$name"); types+=("$ty")
  done
  echo "Columns: ${cols[*]}"
  read -rp "Primary key (one of above, or empty): " pk

  local dat; dat="$(data_path "$t")"
  {
    printf "#COLS %s\n"  "$(IFS='|'; echo "${cols[*]}")"
    printf "#TYPES %s\n" "$(IFS='|'; echo "${types[*]}")"
    printf "#PK %s\n"    "$pk"
    printf "%s\n"        "$(IFS='|'; echo "${cols[*]}")"
  } > "$dat"

  echo "✓ Table '$t' created (inline schema)."
}

table_list(){
  require_db || return
  ls -1 "$DBS_DIR/$CURRENT_DB"/*.data 2>/dev/null | xargs -r -n1 basename | sed 's/\.data$//' | sort || true
}

table_drop(){
  require_db || return
  read -rp "Table to drop: " t
  local dat; dat="$(data_path "$t")"
  [[ -f "$dat" ]] || { echo "✗ Not found"; return; }
  read -rp "Type YES to confirm: " ok
  [[ "$ok" == "YES" ]] || { echo "Canceled."; return; }
  rm -f "$dat"
  echo "✓ Dropped '$t'"
}

