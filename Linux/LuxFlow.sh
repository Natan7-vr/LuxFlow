#!/usr/bin/env sh
# Abre o LuxFlow. Também cria (ou atualiza) os atalhos no menu de aplicativos e na área de trabalho,
# apontando para esta pasta. Use "./LuxFlow.sh --instalar" para só criar os atalhos, sem abrir.
DIR=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "$DIR" || exit 1

atalho() {
  cat <<FIM
[Desktop Entry]
Type=Application
Version=1.0
Name=LuxFlow
Comment=Controle de iluminação DMX da IBAS
Exec="$DIR/LuxFlow.sh"
Path=$DIR
Icon=$DIR/luxflow.png
Terminal=false
Categories=AudioVideo;
StartupWMClass=br-ibas-lumibas-App
FIM
}

grava() { # grava o atalho só se mudou, deixa executável e liberado para iniciar
  if [ "$(cat "$1" 2>/dev/null)" != "$(atalho)" ]; then atalho > "$1" || return; fi
  chmod +x "$1"
  gio set "$1" metadata::trusted true 2>/dev/null
}

APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$APPS" && grava "$APPS/luxflow.desktop"
# atalhos antigos (LumIBAS e IBASLight, nomes anteriores do programa) apontariam para um arquivo que não existe mais
for nome in LumIBAS IBASLight; do
  minusc=$(echo "$nome" | tr 'A-Z' 'a-z')
  for velho in "$APPS/$minusc.desktop" "$(xdg-user-dir DESKTOP 2>/dev/null)/$nome.desktop"; do
    grep -q "$nome.sh" "$velho" 2>/dev/null && rm -f "$velho"
  done
done
DESK=$(xdg-user-dir DESKTOP 2>/dev/null)
if [ -n "$DESK" ] && [ -d "$DESK" ] && [ "$DESK" != "$HOME" ]; then grava "$DESK/LuxFlow.desktop"; fi

# o LuxFlow.desktop desta pasta: ícone com o caminho completo e liberado para iniciar
if [ -w "$DIR/LuxFlow.desktop" ]; then
  sed -i "s|^Icon=.*|Icon=$DIR/luxflow.png|" "$DIR/LuxFlow.desktop"
  gio set "$DIR/LuxFlow.desktop" metadata::trusted true 2>/dev/null
fi

[ "$1" = "--instalar" ] && exit 0
# opções de memória: menos RAM (a Java começa pequena, cresce só quando precisa e devolve a sobra; sem limite fixo)
exec java -XX:+UseSerialGC -Xss256k -XX:ReservedCodeCacheSize=32m -XX:TieredStopAtLevel=1 -XX:-UsePerfData -Xms16m -XX:MinHeapFreeRatio=10 -XX:MaxHeapFreeRatio=30 -jar LuxFlow.jar "$@"
