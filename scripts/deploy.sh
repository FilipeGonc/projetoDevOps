
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname -- "$0")/.."

ambiente="${1:?Informe o ambiente (hml ou prod)}"
imagem="${2:?Informe a referencia da imagem (IMAGEM@sha256:...)}"
versao="${3:?Informe a versao esperada}"

case "$ambiente" in
  hml)
    projeto="techsolutions-hml"
    porta="8090"
    ;;
  prod)
    projeto="techsolutions-prod"
    porta="8092"
    ;;
  *)
    echo "Ambiente invalido: $ambiente. Use hml ou prod." >&2
    exit 2
    ;;
esac

estado=".deploy-atual-${ambiente}"
anterior=""
versao_anterior=""

if [[ -s "$estado" ]]; then
  read -r anterior versao_anterior < "$estado"
fi

dc() {
  APP_IMAGE="$1" APP_PORT="$porta" docker compose -p "$projeto" -f compose.deploy.yaml "${@:2}"
}

aplicar_e_validar() {
  local pagina
  dc "$1" pull app &&
  dc "$1" up -d --no-build --wait --wait-timeout 60 app &&
  pagina=$(curl -fsS --max-time 5 "http://127.0.0.1:${porta}/") &&
  grep -Fq -- "<p>versao=$2</p>" <<< "$pagina"
}

if aplicar_e_validar "$imagem" "$versao"; then
  printf '%s %s\n' "$imagem" "$versao" > "${estado}.tmp"
  mv "${estado}.tmp" "$estado"
  echo "Deploy validado em ${ambiente} (porta ${porta}): ${versao} (${imagem})"
  exit 0
fi

echo "Candidata rejeitada em ${ambiente}: ${versao}" >&2
if [[ -z "$anterior" ]]; then
  echo "Sem versao anterior para recuperar em ${ambiente}." >&2
elif aplicar_e_validar "$anterior" "$versao_anterior"; then
  echo "Rollback confirmado em ${ambiente}: ${versao_anterior} (${anterior})"
else
  echo "Falha no rollback em ${ambiente}. Verifique o Compose e os logs." >&2
fi
exit 1
