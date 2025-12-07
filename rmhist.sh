#!/usr/bin/env zsh
set -euo pipefail

# ==============================
#  Config
# ==============================
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/.zsh_history_backups}"
MAX_BACKUPS="${MAX_BACKUPS:-10}"

DRY_RUN=false
LINE_TO_DELETE=""
PATTERN=""
CUSTOM_HISTFILE=""

print_usage() {
  cat <<'EOF'
Usage : rmhist [options] <pattern>

Supprime des entrées de l'historique Zsh.

Modes principaux :
  rmhist "string"        Supprime toutes les lignes contenant "string"
  rmhist -l N            Supprime la ligne N du fichier d'historique
  rmhist -n "string"     Affiche les lignes qui seraient supprimées (dry-run)
  rmhist -n -l N         Affiche la ligne N qui serait supprimée

Options :
  -n, --dry-run          Ne fait aucune modification, affiche seulement
  -l, --line N           Cible une ligne précise par numéro (NR du fichier)
  -f, --file FICHIER     Utiliser un autre fichier d'historique
  -h, --help             Affiche cette aide

Notes :
  - Les numéros de ligne (-l) sont ceux du fichier $HISTFILE (NR awk),
    pas forcément exactement les mêmes que ceux affichés par `history`
    si tu as déjà fait des nettoyages.
  - Un backup rotatif est créé dans : $HOME/.zsh_history_backups
EOF
}

# ==============================
#  Parsing des options
# ==============================
zmodload zsh/zutil

local -a args
args=("$@")

zparseopts -D -E \
  {h,-help}=opt_help \
  {n,-dry-run}=opt_dry \
  {l,-line}:=opt_line \
  {f,-file}:=opt_file || {
    echo "Erreur : options invalides." >&2
    print_usage
    exit 1
}

if (( ${#opt_help} )); then
  print_usage
  exit 0
fi

if (( ${#opt_dry} )); then
  DRY_RUN=true
fi

if (( ${#opt_line} )); then
  LINE_TO_DELETE="${opt_line[2]}"
fi

if (( ${#opt_file} )); then
  HISTFILE="${opt_file[2]}"
fi

# Récupérer les arguments restants (après options)
shift $(( OPTIND - 1 ))

if [[ -z "$LINE_TO_DELETE" && $# -lt 1 ]]; then
  echo "Erreur : il faut fournir un pattern ou une ligne (-l N)." >&2
  print_usage
  exit 1
fi

if [[ -n "$LINE_TO_DELETE" && $# -gt 0 ]]; then
  echo "Erreur : soit tu donnes un pattern, soit une ligne (-l), pas les deux." >&2
  print_usage
  exit 1
fi

if [[ -z "$LINE_TO_DELETE" ]]; then
  PATTERN="$1"
fi

if [[ ! -f "$HISTFILE" ]]; then
  echo "Erreur : fichier d'historique introuvable : $HISTFILE" >&2
  exit 1
fi

# ==============================
#  Fonctions backup & rotation
# ==============================
make_backup() {
  mkdir -p -- "$BACKUP_DIR"
  local ts backup_file
  ts="$(date +%Y%m%d-%H%M%S)"
  backup_file="$BACKUP_DIR/zsh_history.$ts"
  cp -- "$HISTFILE" "$backup_file"
  echo "✅ Backup créé : $backup_file"

  # Rotation : garder seulement les $MAX_BACKUPS plus récents
  local -a backups sorted
  backups=( "$BACKUP_DIR"/zsh_history.*(N) )

  (( ${#backups[@]} == 0 )) && return 0

  # On trie par nom décroissant (timestamp dans le nom => OK)
  IFS=$'\n' sorted=($(printf '%s\n' "${backups[@]}" | sort -r))
  unset IFS

  if (( ${#sorted[@]} > MAX_BACKUPS )); then
    local to_delete=( "${sorted[@]:$MAX_BACKUPS}" )
    for old in "${to_delete[@]}"; do
      echo "🗑️  Suppression ancien backup : $old"
      rm -f -- "$old" || true
    done
  fi
}

# ==============================
#  Traitement dry-run / réel
# ==============================

tmp_file="$(mktemp)"
cleanup() {
  [[ -f "$tmp_file" ]] && rm -f -- "$tmp_file"
}
trap cleanup EXIT

if [[ -n "$LINE_TO_DELETE" ]]; then
  # -------- Mode par numéro de ligne --------
  if $DRY_RUN; then
    echo "🔎 Dry-run : lignes qui seraient supprimées dans $HISTFILE :"
    awk -v n="$LINE_TO_DELETE" '
      NR == n {
        printf("SUPPRIMER [NR=%d]: %s\n", NR, $0);
      }
    ' "$HISTFILE"
    exit 0
  else
    make_backup
    awk -v n="$LINE_TO_DELETE" '
      NR != n { print }
    ' "$HISTFILE" > "$tmp_file"
  fi
else
  # -------- Mode par pattern --------
  if $DRY_RUN; then
    echo "🔎 Dry-run : lignes contenant \""$PATTERN"\" dans $HISTFILE :"
    awk -v pat="$PATTERN" '
      index($0, pat) > 0 {
        printf("SUPPRIMER [NR=%d]: %s\n", NR, $0);
      }
    ' "$HISTFILE"
    exit 0
  else
    make_backup
    awk -v pat="$PATTERN" '
      index($0, pat) == 0 { print }
    ' "$HISTFILE" > "$tmp_file"
  fi
fi

# Remplace le fichier d'historique
mv -- "$tmp_file" "$HISTFILE"

# Recharge l'historique dans la session Zsh courante
fc -R "$HISTFILE"

echo "✅ Historique mis à jour et rechargé depuis : $HISTFILE"
