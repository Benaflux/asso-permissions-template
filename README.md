# asso-permissions-template

Un template de **gestion des droits sur des dossiers partagés** pour un serveur Linux (Ubuntu),
pensé pour une petite association. C'est un modèle parmi d'autres : il montre une façon simple
et lisible d'organiser qui peut lire, écrire ou ne rien voir, avec les outils standards de Linux
(groupes, `chmod`, setgid, ACL).

## Le principe

- **Un groupe par rôle**, pas des droits par personne. Quand quelqu'un arrive ou change de poste,
  on change son groupe ; les dossiers ne bougent pas.
- **Refus par défaut** : chaque dossier n'est accessible qu'aux rôles prévus. Tous les autres ont `---`.
- **Deux niveaux par dossier** : un rôle en écriture (`rwx`), un rôle en consultation (`r-x`).

| Dossier          | Écriture (`rwx`) | Consultation (`r-x`) | Autres |
|------------------|------------------|----------------------|--------|
| `Liste_Adherent` | presidente       | tresorier            | `---`  |
| `Comptes`        | tresorier        | presidente           | `---`  |
| `Affiches`       | benevoles        | presidente           | `---`  |
| `Site`           | webmaster        | presidente           | `---`  |

L'administrateur du serveur est membre du groupe `sudo` : il a un accès total **via `sudo`**,
mais sans `sudo` il est soumis au refus par défaut comme tout le monde.

## Utilisation

Testé sur Ubuntu Server 26.04 (VirtualBox) et Ubuntu 24.04.

```bash
git clone <url-de-ton-depot>
cd asso-permissions-template
sudo bash setup.sh        # groupes, dossiers et droits (relançable sans risque)
sudo bash test.sh         # vérifie toute la matrice avec des comptes de test temporaires
```

Gérer les membres :

```bash
sudo bash ajouter-membre.sh claire presidente      # puis : sudo passwd claire
sudo bash retirer-membre.sh paul mawjin            # paul part, ses fichiers passent à mawjin
```

`retirer-membre.sh` suit l'ordre recommandé : verrouiller le compte, couper ses sessions,
transférer ses fichiers, archiver son dossier personnel dans `/root`, supprimer le compte,
mettre le système à jour.

## Adapter le template

Tout se règle dans `asso.conf` : le dossier racine et une ligne par dossier,
au format `Dossier:groupe_ecriture:groupe_lecture`. Ajoute, retire ou renomme des lignes,
puis relance `sudo bash setup.sh` et `sudo bash test.sh`.

## Comment ça marche

| Réglage | Effet |
|---|---|
| `chown root:<groupe_ecriture>` | le rôle en écriture est le groupe propriétaire du dossier |
| `chmod 2770` | `rwx` pour le groupe, rien pour les autres ; le `2` (setgid) fait hériter le groupe du dossier à chaque nouveau fichier |
| `setfacl -m g:<groupe_lecture>:rx` | ACL : un second groupe en consultation (un dossier n'a qu'un seul groupe propriétaire) |
| `setfacl -m d:g:<groupe_lecture>:rx` | ACL **par défaut** : les fichiers créés plus tard restent lisibles par ce groupe |

## Limites connues

- Les droits s'appliquent aux fichiers créés **dans** les dossiers. Un fichier déplacé (`mv`)
  depuis ailleurs garde ses anciens droits : préférer `cp`, ou relancer `setup.sh` puis
  `setfacl -R` si besoin.
- Un nouveau membre d'un groupe n'en profite qu'à sa **prochaine connexion**.
- Aucun mot de passe n'est stocké dans ce dépôt ; c'est à l'administrateur de les définir.

## Comment ce projet a été réalisé

- La configuration (groupes, dossiers, règles d'accès) a été conçue et testée à la main sur ma VM
  Ubuntu Server (VirtualBox).
- La VM ne pouvant pas être publiée sur GitHub (plusieurs Go), elle est reproduite ici sous forme de
  scripts. Ces scripts d'automatisation ont été rédigés avec l'aide d'une IA à partir de cette
  configuration, puis vérifiés par `test.sh` et la CI.

## Licence

MIT
