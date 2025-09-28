#!/usr/bin/env bash
row_insert(){
  require_db || return
  read -rp "Table: " t
  schema_load "$t" || return
  local dat; dat="$(data_path "$t")"

  local values=() v
  for i in "${!COLS[@]}"; do
    local c="${COLS[$i]}" ty="${TYPES[$i]}"
    read -rp "$c ($ty): " v
    [[ -n "$v" ]] && ! validate_value "$ty" "$v" && { echo "✗ Invalid $ty for $c"; return; }
    [[ $((i+1)) -eq "$PK_INDEX" && -z "$v" ]] && { echo "✗ PK is required"; return; }
    values+=("${v//|/}")
  done

  (( PK_INDEX > 0 )) && pk_unique_or_die "$t" "${values[$((PK_INDEX-1))]}" || true
  printf "%s\n" "$(IFS='|'; echo "${values[*]}")" >> "$dat"
  echo "✓ Inserted."
}

