#!/usr/bin/env bash
row_update(){
  require_db || return
  read -rp "Table: " t
  schema_load "$t" || return
  local dat tmp; dat="$(data_path "$t")"; tmp="$dat.tmp"

  read -rp "WHERE (col=value): " cond
  local wcol="${cond%%=*}" wval="${cond#*=}" wi; wi="$(col_index "$t" "$wcol")"
  (( wi>0 )) || { echo "✗ Column not found"; return; }

  read -rp "SET (col=newValue): " set
  local scol="${set%%=*}" sval="${set#*=}" si; si="$(col_index "$t" "$scol")"
  (( si>0 )) || { echo "✗ Column not found"; return; }

  local ty="${TYPES[$((si-1))]}"
  [[ -n "$sval" ]] && ! validate_value "$ty" "$sval" && { echo "✗ Invalid $ty for $scol"; return; }
  (( si == PK_INDEX )) && pk_unique_or_die "$t" "$sval" || true

  awk -F'|' -v OFS='|' -v WI="$wi" -v WV="$wval" -v SI="$si" -v SV="$sval" '
    NR<=4 {print; next}
    { if($WI==WV){ $SI=SV } print }
  ' "$dat" > "$tmp" && mv "$tmp" "$dat"
  echo "✓ Updated."
}

row_delete(){
  require_db || return
  read -rp "Table: " t
  local dat tmp; dat="$(data_path "$t")"; tmp="$dat.tmp"
  [[ -f "$dat" ]] || { echo "✗ Not found"; return; }

  read -rp "WHERE (col=value): " cond
  local dcol="${cond%%=*}" dval="${cond#*=}" di; di="$(col_index "$t" "$dcol")"
  (( di>0 )) || { echo "✗ Column not found"; return; }

  awk -F'|' -v OFS='|' -v DI="$di" -v DV="$dval" '
    NR<=4 {print; next}
    { if($DI!=DV) print }
  ' "$dat" > "$tmp" && mv "$tmp" "$dat"
  echo "✓ Deleted."
}

