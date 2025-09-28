#!/usr/bin/env bash

data_path(){ 
	echo "$DBS_DIR/$CURRENT_DB/$1.data";
}

schema_load(){
  local t="$1" dat; dat="$(data_path "$t")"
  [[ -f "$dat" ]] || { echo "✗ Table '$t' not found"; return 1; }

  local cols_line types_line pk_line
  cols_line="$(sed -n '1p' "$dat")"
  types_line="$(sed -n '2p' "$dat")"
  pk_line="$(sed -n '3p' "$dat")"

  COLS_STR="${cols_line#\#COLS }"
  TYPES_STR="${types_line#\#TYPES }"
  PK_NAME="${pk_line#\#PK }"

  IFS='|' read -r -a COLS  <<< "$COLS_STR"
  IFS='|' read -r -a TYPES <<< "$TYPES_STR"

  PK_INDEX=0
  for i in "${!COLS[@]}"; do
    [[ "${COLS[$i]}" == "$PK_NAME" ]] && { PK_INDEX=$((i+1)); break; }
  done
}

col_index(){
  local t="$1" col="$2" dat; dat="$(data_path "$t")"
  [[ -f "$dat" ]] || { echo 0; return; }
  IFS='|' read -r -a H <<< "$(sed -n '4p' "$dat")"
  for i in "${!H[@]}"; do [[ "${H[$i]}" == "$col" ]] && { echo $((i+1)); return; }; done
  echo 0
}

pk_unique_or_die(){
  local t="$1" val="$2" dat; dat="$(data_path "$t")"
  (( PK_INDEX > 0 )) || return 0
  if awk -F'|' -v I="$PK_INDEX" -v V="$val" 'NR>4 && $I==V{exit 10}' "$dat"; then
    return 0
  else
    echo "✗ PK '$val' already exists"; return 1
  fi
}

