#!/usr/bin/env bash
# Vérifie la matrice des droits avec des comptes de test temporaires,
# puis les supprime. Ne touche pas aux vrais membres.
set -uo pipefail
cd "$(dirname "$0")"
source ./asso.conf
[[ $EUID -eq 0 ]] || { echo "Lance ce script avec sudo." >&2; exit 1; }

groupes=()
for ligne in "${DOSSIERS[@]}"; do
  IFS=: read -r _ rw ro <<<"$ligne"; groupes+=("$rw" "$ro")
done
mapfile -t groupes < <(printf '%s\n' "${groupes[@]}" | sort -u)

crees=()
for g in "${groupes[@]}" personne; do
  u="test_$g"
  if [[ $g == personne ]]; then useradd -M -s /usr/sbin/nologin "$u"
  else useradd -M -s /usr/sbin/nologin -G "$g" "$u"; fi
  crees+=("$u")
done
nettoyer() { for u in "${crees[@]}"; do userdel "$u" 2>/dev/null; done; rm -f "$BASE"/*/.test_*; }
trap nettoyer EXIT

echec=0; total=0
verifier() { # attendu commande...
  local attendu=$1; shift; total=$((total+1))
  if sudo -u "$U" "$@" &>/dev/null; then obtenu=oui; else obtenu=non; fi
  if [[ $obtenu == "$attendu" ]]; then printf '  ok    '; else printf '  ECHEC '; echec=$((echec+1)); fi
  printf '%-22s %-5s %s\n' "$U" "$attendu" "$*"
}

for ligne in "${DOSSIERS[@]}"; do
  IFS=: read -r dossier rw ro <<<"$ligne"; d="$BASE/$dossier"
  echo "== $dossier (rwx=$rw, r-x=$ro)"
  U="test_$rw"; verifier oui touch "$d/.test_$rw"
                verifier oui ls "$d"
  U="test_$ro"; verifier oui ls "$d"
                verifier oui cat "$d/.test_$rw"
                verifier non touch "$d/.test_$ro"
                verifier non touch "$d/.test_$rw"
  U="test_personne"; verifier non ls "$d"
  grp=$(stat -c %G "$d/.test_$rw")
  total=$((total+1))
  if [[ $grp == "$rw" ]]; then echo "  ok    fichier créé hérite du groupe $rw (setgid)"
  else echo "  ECHEC fichier créé a le groupe $grp au lieu de $rw"; echec=$((echec+1)); fi
done

echo
if [[ $echec -eq 0 ]]; then echo "Tous les tests passent ($total/$total)."; exit 0
else echo "$echec test(s) en échec sur $total."; exit 1; fi
