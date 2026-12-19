#!/usr/bin/env bash
# Script de deploiement de l'application gestion-entreprise

# Arreter le script a la premiere erreur
set -euo pipefail

# Se placer dans le dossier du script (racine du projet)
cd "$(dirname "$0")"

echo "=== 1/4 Verification du build Maven ==="
./mvnw -q clean package -DskipTests

echo "=== 2/4 Arret des anciens conteneurs ==="
docker compose down

echo "=== 3/4 Construction de l'image et demarrage ==="
docker compose up -d --build

echo "=== 4/4 Attente de la disponibilite de l'application ==="
for i in $(seq 1 30); do
  if curl -fs http://localhost:8080/api/hello > /dev/null; then
    echo "Application disponible : http://localhost:8080/api/hello"
    docker compose ps
    exit 0
  fi
  sleep 2
done

echo "L'application ne repond pas apres 60 secondes."
echo "Consultez les logs avec : docker compose logs app"
exit 1
