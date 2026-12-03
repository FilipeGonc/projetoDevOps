
#!/usr/bin/env bash
set -euo pipefail

IMAGEM="${1:?Informe a tag ou digest da imagem}"
VERSAO="${2:-$(cat VERSION | tr -d '[:space:]')}"
CONTAINER="smoke-techsolutions-$$"
PORTA="18091"

cleanup() {
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run -d --name "$CONTAINER" -p "127.0.0.1:${PORTA}:80" "$IMAGEM" >/dev/null

for _ in $(seq 1 15); do
  if curl -fsS "http://127.0.0.1:${PORTA}/" >/tmp/smoke_page.html 2>/dev/null; then
    break
  fi
  sleep 1
done

grep -Fq -- "<p>versao=${VERSAO}</p>" /tmp/smoke_page.html
echo "Smoke test OK para ${IMAGEM} (versao=${VERSAO})"
