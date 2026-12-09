#!/usr/bin/env bash
# Restaura, compila y ejecuta las pruebas unitarias de la solución.
# Lo usan Jenkins, Travis CI, GitHub Actions y Codeship: un solo script, mismo resultado.
# Si el agente no tiene el SDK de .NET, corre dentro de la imagen oficial del SDK.
set -euo pipefail

SDK_IMAGE="mcr.microsoft.com/dotnet/sdk:8.0"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1

run() {
  dotnet restore TaskBoard.sln
  dotnet build TaskBoard.sln --no-restore -c Release
  dotnet test TaskBoard.sln --no-build -c Release \
    --logger "console;verbosity=normal" \
    --logger "junit;LogFilePath=TestResults/{assembly}.xml" \
    --logger "trx;LogFileName=results.trx"
}

if command -v dotnet >/dev/null 2>&1; then
  echo ">> SDK local: $(dotnet --version)"
  run
else
  echo ">> SDK no instalado: se ejecuta en ${SDK_IMAGE}"
  docker run --rm -v "$PWD":/src -w /src \
    -e DOTNET_CLI_TELEMETRY_OPTOUT=1 -e DOTNET_NOLOGO=1 \
    "$SDK_IMAGE" bash -c "$(declare -f run); run"
fi
