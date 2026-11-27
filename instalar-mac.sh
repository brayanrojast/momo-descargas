#!/usr/bin/env bash
# Instalador de MOMÖ REV por Terminal (Mac). Descarga la última versión y la instala.
# Lo que se descarga con curl no lleva la marca de "descargado de internet", así que macOS no lo bloquea.
# Uso:  curl -fsSL https://raw.githubusercontent.com/brayanrojast/momo-descargas/main/instalar-mac.sh | bash
set -euo pipefail
MANIFIESTO="https://raw.githubusercontent.com/brayanrojast/momo-descargas/main/momo.json"
echo "MOMÖ REV — buscando la última versión…"
JSON=$(curl -fsSL "$MANIFIESTO")
URL=$(printf '%s' "$JSON" | /usr/bin/plutil -extract rev.mac raw -o - - 2>/dev/null)
VERSION=$(printf '%s' "$JSON" | /usr/bin/plutil -extract rev.version raw -o - - 2>/dev/null)
[ -n "$URL" ] || { echo "No se pudo leer la versión. ¿Hay internet?"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "Descargando MOMÖ REV $VERSION…"
curl -fL --progress-bar "$URL" -o "$T/momo-rev.pkg"
echo "Instalando (macOS te pide tu contraseña)…"
sudo /usr/sbin/installer -pkg "$T/momo-rev.pkg" -target /
echo "¡Listo! Cierra y abre tu programa de música y busca MOMO REV. Para actualizar después: abre MOMÖ Hub."
