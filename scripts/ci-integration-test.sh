#!/usr/bin/env bash
# Prueba de integración de la Entrega 1 automatizada:
# levanta api + db con Docker Compose (entorno CI aislado del de desarrollo),
# espera a que ambos estén healthy y verifica la comunicación con datos reales.
set -euo pipefail

COMPOSE=(docker compose -f docker-compose.yml -f docker-compose.ci.yml)
export API_PORT="${API_PORT:-18080}"        # 8080 lo usa Jenkins
RUN_ID="${CI_RUN_ID:-local}-$(date +%s)"
TITLE="ci-smoke-${RUN_ID}"

[ -f .env ] || cp .env.example .env         # en un clone limpio no existe .env

cleanup() {
  echo ">> Logs de los contenedores (compose-logs.txt)"
  "${COMPOSE[@]}" logs --no-color > compose-logs.txt 2>&1 || true
  "${COMPOSE[@]}" ps -a || true
  "${COMPOSE[@]}" down -v --remove-orphans || true
}
trap cleanup EXIT

echo ">> 1/5 Levantando api + db (espera healthchecks)"
"${COMPOSE[@]}" up -d --build --wait --wait-timeout 180
"${COMPOSE[@]}" ps

api() { "${COMPOSE[@]}" exec -T api curl -fsS "$@"; }

echo ">> 2/5 Resolución DNS de 'db' desde el contenedor api"
"${COMPOSE[@]}" exec -T api getent hosts db

echo ">> 3/5 GET /health (la API consulta PostgreSQL)"
api http://localhost:8080/health; echo

echo ">> 4/5 POST /api/tasks"
api -X POST -H "Content-Type: application/json" \
  -d "{\"title\":\"${TITLE}\"}" http://localhost:8080/api/tasks; echo

echo ">> 5/5 GET /api/tasks contiene la tarea creada"
if api http://localhost:8080/api/tasks | grep -q "${TITLE}"; then
  echo "OK: la tarea '${TITLE}' se guardó en PostgreSQL y se leyó por la API"
else
  echo "ERROR: la tarea no aparece en /api/tasks" >&2
  exit 1
fi
