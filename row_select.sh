#!/usr/bin/env bash
row_select(){
  require_db || return
  read -rp "Table: " t
  local dat; dat="$(data_path "$t")"
  [[ -f "$dat" ]] || { echo "✗ Not found"; return; }

  read -rp "Filter (col=value) or empty: " f
  if [[ -z "$f" ]]; then
    print_table_file "$dat"
    return
  fi

  local col="${f%%=*}" val="${f#*=}" idx; idx="$(col_index "$t" "$col")"
  (( idx>0 )) || { echo "✗ Column not found"; return; }

  if has_cmd column; then
    (sed -n '4p' "$dat"; awk -F'|' -v I="$idx" -v V="$val" 'NR>4 && $I==V' "$dat") | column -t -s '|'
  else
    sed -n '4p' "$dat"
    awk -F'|' -v I="$idx" -v V="$val" 'NR>4 && $I==V' "$dat"
  fi
}

