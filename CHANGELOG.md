# Historial de cambios – ci-taskboard

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [3.0.0] – Entrega 3 (semanas 7-8): integración continua completa

### Añadido
- `Jenkinsfile` versionado en la raíz: Checkout → Herramientas → Restore & Build → Unit Tests (JUnit) → Docker Build → Integration Test → Push Docker Hub (solo `main`).
- `jenkins/Dockerfile` y `docker-compose.jenkins.yml`: Jenkins LTS (JDK 21) en contenedor con cliente Docker, Compose y .NET 8 SDK.
- `.travis.yml`: pipeline en Travis CI por etapas (build-test y docker).
- `codeship-services.yml` y `codeship-steps.yml`: configuración de CloudBees CodeShip Pro.
- `.github/workflows/ci.yml`: workflow de GitHub Actions que compila, prueba, construye la imagen, ejecuta la integración y publica en GHCR desde `main`.
- `scripts/ci-build-test.sh` y `scripts/ci-integration-test.sh`: un solo script de build y uno de integración que usan las cuatro herramientas.
- `docker-compose.ci.yml`: override que aísla el stack de CI (proyecto, red, volumen y contenedores propios) del entorno de desarrollo.
- Paquete `JunitXml.TestLogger` en `TaskBoard.Tests` para publicar resultados en Jenkins.

### Corregido (respecto al diseño de la Entrega 2)
- `docker build` apuntaba a la raíz, donde no hay Dockerfile; ahora usa `-f src/TaskBoard.Api/Dockerfile src/TaskBoard.Api`.
- La prueba de integración buscaba la red `<proyecto>_taskboard-net`, pero la red tiene nombre fijo; ahora se prueba con `docker compose exec` sin depender del nombre de la red.
- Conflicto de puertos: la API y Jenkins publicaban ambos el 8080; en CI la API usa `API_PORT=18080`.
- En un clone limpio no existe `.env` y PostgreSQL no arrancaba; el script copia `.env.example`.
- Los agentes `docker { reuseNode true }` no funcionan con Docker-outside-of-Docker (el workspace no existe en el host); el SDK de .NET se instala en la imagen de Jenkins.

### Cambiado
- CodeShip fue retirado por CloudBees el 31-ene-2026; su configuración queda como diseño y el mismo flujo se ejecuta en GitHub Actions.

## [2.0.0] – Entrega 2 (semana 5): diseño de Jenkins
- Documento de características para implementar Jenkins (hardware, software, red, plugins, seguridad, arquitectura, pipeline y riesgos).

## [1.0.0] – Entrega 1 (semana 3): contenedores – 2026-11-11
### Añadido
- API REST TaskBoard (.NET 8, EF Core) y pruebas unitarias xUnit.
- Dockerfile multi-etapa con usuario no root y healthcheck.
- `docker-compose.yml`: API + PostgreSQL 16 en la red bridge `taskboard-net`, volumen `taskboard-pgdata` y `depends_on: service_healthy`.
- `scripts/verify-communication.sh`, `.env.example` y `.gitattributes` (LF para `.sh`).
