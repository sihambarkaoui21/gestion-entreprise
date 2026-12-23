#!/usr/bin/env bash
# Etat des trois developpeurs : branche, modifications, synchronisation, dernier commit
# Usage : ./check-status.sh [--fetch]   (--fetch interroge GitHub avant de comparer)

EQUIPE="$HOME/tp-devops/equipe"

# Liste : dossier|branche attendue
DEVS=(
  "dev1-chef|feature/dev1-infra"
  "dev2-backend|feature/dev2-employes"
  "dev3-backend|feature/dev3-projets"
)

PROBLEMES=0
attention() { echo "  [ATTENTION] $1"; PROBLEMES=$((PROBLEMES+1)); }

for d in "${DEVS[@]}"; do
  IFS='|' read -r dossier attendue <<< "$d"
  chemin="$EQUIPE/$dossier"
  echo "=============================="
  echo "$dossier"
  echo "=============================="

  if [ ! -d "$chemin/.git" ]; then
    attention "dossier ou depot Git introuvable : $chemin"
    continue
  fi

  [ "${1:-}" = "--fetch" ] && git -C "$chemin" fetch origin -q

  courante=$(git -C "$chemin" branch --show-current)
  echo "  Auteur       : $(git -C "$chemin" config --local user.name) <$(git -C "$chemin" config --local user.email)>"
  echo "  Branche      : $courante"
  if [ "$courante" != "$attendue" ] && [ "$courante" != "develop" ] && [ "$courante" != "main" ]; then
    attention "branche inattendue (attendue : $attendue)"
  fi

  # Modifications non commitees
  modifs=$(git -C "$chemin" status --porcelain | wc -l)
  if [ "$modifs" -eq 0 ]; then
    echo "  Fichiers     : arbre de travail propre"
  else
    attention "$modifs fichier(s) modifie(s) ou non suivi(s) :"
    git -C "$chemin" status --short | sed 's/^/                 /'
  fi

  # Synchronisation avec GitHub
  if git -C "$chemin" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
    ahead=$(git -C "$chemin" rev-list --count '@{upstream}..HEAD')
    behind=$(git -C "$chemin" rev-list --count 'HEAD..@{upstream}')
    echo "  GitHub       : $ahead en avance, $behind en retard"
    [ "$ahead" -gt 0 ]  && attention "$ahead commit(s) a publier : git push"
    [ "$behind" -gt 0 ] && attention "$behind commit(s) a recuperer : git pull"
  else
    attention "branche non publiee sur GitHub : git push -u origin $courante"
  fi

  # Nombre de commits de la branche et dernier commit
  echo "  Commits      : $(git -C "$chemin" rev-list --count HEAD) au total"
  echo "  Dernier      : $(git -C "$chemin" log -1 --format='%h %an : %s')"
done

echo "=============================="
if [ "$PROBLEMES" -eq 0 ]; then
  echo "Resultat : tout est en ordre"
  exit 0
else
  echo "Resultat : $PROBLEMES point(s) a corriger"
  exit 1
fi
