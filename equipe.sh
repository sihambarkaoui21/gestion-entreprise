#!/usr/bin/env bash
# Simulation et verification de l'equipe de 3 developpeurs
# Usage : ./equipe.sh creer | verifier

GH_USER="${GH_USER:-sihambarkaoui21}"
REPO="git@github.com:${GH_USER}/gestion-entreprise.git"
EQUIPE="$HOME/tp-devops/equipe"

# Liste : dossier|nom Git|email Git|branche
DEVS=(
  "dev1-chef|Developpeur 1 - Chef|dev1@entreprise.local|feature/dev1-infra"
  "dev2-backend|Developpeur 2|dev2@entreprise.local|feature/dev2-employes"
  "dev3-backend|Developpeur 3|dev3@entreprise.local|feature/dev3-projets"
)

PASS=0
FAIL=0
ok()   { echo "[OK]    $1"; PASS=$((PASS+1)); }
fail() { echo "[ECHEC] $1"; FAIL=$((FAIL+1)); }

creer() {
  mkdir -p "$EQUIPE"
  for d in "${DEVS[@]}"; do
    IFS='|' read -r dossier nom email branche <<< "$d"
    echo "=== $dossier ==="
    if [ ! -d "$EQUIPE/$dossier/.git" ]; then
      git clone "$REPO" "$EQUIPE/$dossier" || { echo "Clonage impossible"; exit 1; }
    else
      echo "Clone deja present"
    fi
    git -C "$EQUIPE/$dossier" config user.name "$nom"
    git -C "$EQUIPE/$dossier" config user.email "$email"
    git -C "$EQUIPE/$dossier" switch develop
    git -C "$EQUIPE/$dossier" pull origin develop
    if git -C "$EQUIPE/$dossier" show-ref --verify --quiet "refs/heads/$branche"; then
      git -C "$EQUIPE/$dossier" switch "$branche"
    else
      git -C "$EQUIPE/$dossier" switch -c "$branche"
    fi
  done
  echo "Equipe creee. Lancez : ./equipe.sh verifier"
}

verifier() {
  echo "=== Verification de l'equipe ==="

  echo "--- Dossiers, identites et branches ---"
  for d in "${DEVS[@]}"; do
    IFS='|' read -r dossier nom email branche <<< "$d"
    chemin="$EQUIPE/$dossier"
    if [ -d "$chemin/.git" ]; then ok "$dossier existe"; else fail "$dossier absent"; continue; fi
    [ "$(git -C "$chemin" config --local user.name)" = "$nom" ] \
      && ok "$dossier : nom Git = $nom" || fail "$dossier : nom Git incorrect"
    [ "$(git -C "$chemin" config --local user.email)" = "$email" ] \
      && ok "$dossier : email Git = $email" || fail "$dossier : email Git incorrect"
    git -C "$chemin" show-ref --verify --quiet "refs/heads/$branche" \
      && ok "$dossier : branche $branche presente" || fail "$dossier : branche $branche absente"
  done

  CHEF="$EQUIPE/dev1-chef"
  git -C "$CHEF" fetch origin --tags -q 2>/dev/null

  echo "--- Branches publiees sur GitHub ---"
  for b in main develop feature/dev1-infra feature/dev2-employes feature/dev3-projets; do
    git -C "$CHEF" show-ref --verify --quiet "refs/remotes/origin/$b" \
      && ok "origin/$b publiee" || fail "origin/$b absente"
  done

  echo "--- Commits par developpeur (au moins 4 chacun) ---"
  for a in "Developpeur 1 - Chef" "Developpeur 2" "Developpeur 3"; do
    n=$(git -C "$CHEF" log --all --no-merges --author="^$a\$" --oneline | wc -l)
    [ "$n" -ge 4 ] && ok "$a : $n commits" || fail "$a : $n commits (attendu : 4 ou plus)"
  done

  echo "--- Integration et conflit ---"
  n=$(git -C "$CHEF" log origin/develop --merges --oneline | wc -l)
  [ "$n" -ge 3 ] && ok "develop contient $n commits de fusion" || fail "develop : $n fusions (attendu : 3 ou plus)"
  git -C "$CHEF" log origin/develop --oneline --grep="resolution du conflit" | grep -q . \
    && ok "commit de resolution du conflit present" || fail "commit de resolution du conflit absent"
  if git -C "$CHEF" show origin/develop:README.md | grep -qE '^(<<<<<<<|=======|>>>>>>>)'; then
    fail "README.md contient encore des marqueurs de conflit"
  else
    ok "README.md sans marqueur de conflit"
  fi
  git -C "$CHEF" show origin/develop:README.md | grep -q "Employes (Developpeur 2), Projets (Developpeur 3)" \
    && ok "README.md liste les deux modules" || fail "README.md : ligne des modules incorrecte"

  echo "--- Version ---"
  git -C "$CHEF" tag | grep -q "^v1.0.0$" \
    && ok "tag v1.0.0 present" || fail "tag v1.0.0 absent"
  git -C "$CHEF" log origin/main --oneline --grep="release: version 1.0.0" | grep -q . \
    && ok "main contient le commit de release" || fail "main : commit de release absent"

  echo "=== Resultat : $PASS reussis, $FAIL echoues ==="
  [ "$FAIL" -eq 0 ]
}

case "${1:-}" in
  creer)    creer ;;
  verifier) verifier ;;
  *) echo "Usage : $0 creer | verifier"; exit 1 ;;
esac
