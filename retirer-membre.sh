#!/usr/bin/env bash
# Usage : sudo ./retirer-membre.sh <utilisateur> <nouveau_proprietaire_des_fichiers>
# Ordre : verrouiller -> couper les sessions -> récupérer les fichiers -> archiver et supprimer -> mettre à jour.
set -euo pipefail
cd "$(dirname "$0")"
source ./asso.conf
[[ $EUID -eq 0 ]] || { echo "Lance ce script avec sudo." >&2; exit 1; }
[[ $# -eq 2 ]] || { echo "Usage : sudo $0 <utilisateur> <nouveau_proprietaire>" >&2; exit 1; }
user="$1"; repreneur="$2"
id "$user" &>/dev/null || { echo "Utilisateur inconnu : $user" >&2; exit 1; }
id "$repreneur" &>/dev/null || { echo "Utilisateur inconnu : $repreneur" >&2; exit 1; }
[[ "$user" != "$repreneur" ]] || { echo "Le repreneur doit être un autre compte." >&2; exit 1; }

echo "1/5 Verrouillage du compte $user"
usermod -L -e 1 "$user"
echo "2/5 Fermeture de ses sessions"
pkill -KILL -u "$user" || true
echo "3/5 Ses fichiers dans $BASE passent à $repreneur :"
find "$BASE" -user "$user" -print -exec chown "$repreneur" {} +
echo "4/5 Archivage de son dossier personnel dans /root puis suppression du compte"
deluser --backup-to /root --remove-home "$user"
echo "5/5 Mise à jour du système"
apt-get update -qq && apt-get full-upgrade -y -qq
echo "Terminé."
