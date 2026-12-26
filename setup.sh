#!/usr/bin/env bash
# Crée les groupes, les dossiers et les droits décrits dans asso.conf.
# Idempotent : peut être relancé sans casser l'existant.
set -euo pipefail
cd "$(dirname "$0")"
source ./asso.conf

[[ $EUID -eq 0 ]] || { echo "Lance ce script avec sudo." >&2; exit 1; }
command -v setfacl >/dev/null || { echo "Installation du paquet acl..."; apt-get install -y acl >/dev/null; }

mkdir -p "$BASE"
chmod 755 "$BASE"

for ligne in "${DOSSIERS[@]}"; do
  IFS=: read -r dossier rw ro <<<"$ligne"
  for g in "$rw" "$ro"; do
    getent group "$g" >/dev/null || { groupadd "$g"; echo "Groupe créé : $g"; }
  done
  chemin="$BASE/$dossier"
  mkdir -p "$chemin"
  chown root:"$rw" "$chemin"
  chmod 2770 "$chemin"                      # rwx propriétaire et groupe, rien pour les autres, setgid
  setfacl -m "g:$ro:rx,d:g:$ro:rx" "$chemin" # lecture seule pour le second rôle, héritée par les nouveaux fichiers
  echo "OK  $chemin   rwx=$rw   r-x=$ro   autres=---"
done
