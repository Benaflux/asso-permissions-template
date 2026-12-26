#!/usr/bin/env bash
# Usage : sudo ./ajouter-membre.sh <utilisateur> <groupe>
# Les droits viennent du groupe : aucun dossier n'est modifié.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Lance ce script avec sudo." >&2; exit 1; }
[[ $# -eq 2 ]] || { echo "Usage : sudo $0 <utilisateur> <groupe>" >&2; exit 1; }
user="$1"; groupe="$2"
getent group "$groupe" >/dev/null || { echo "Groupe inconnu : $groupe" >&2; exit 1; }
if id "$user" &>/dev/null; then
  usermod -aG "$groupe" "$user"
  echo "$user ajouté au groupe $groupe (effectif à sa prochaine connexion)."
else
  useradd -m -s /bin/bash -G "$groupe" "$user"
  echo "Compte $user créé dans le groupe $groupe."
  echo "Définis son mot de passe : sudo passwd $user"
fi
