#!/usr/bin/env bash
# RemoteAgent installer (Arch Linux phone / desktop)
set -e
REPO="ujujkm337/remoteagent"
ARCH=$(uname -m)
case "$ARCH" in
  aarch64|arm64) BIN="RemoteAgent-linux-arm64" ;;
  x86_64|amd64) BIN="RemoteAgent-linux-amd64" ;;
  *) echo "Неподдерживаемая архитектура: $ARCH (нужна aarch64 или x86_64)"; exit 1 ;;
esac
DIR="$HOME/remote-agent"
mkdir -p "$DIR"
URL="https://raw.githubusercontent.com/$REPO/main/$BIN"
echo "Скачиваю $BIN в $DIR ..."
curl -fL --progress-bar -o "$DIR/RemoteAgent" "$URL"
chmod +x "$DIR/RemoteAgent"
cat > "$DIR/run.sh" <<'EOS'
#!/usr/bin/env bash
cd "$HOME/remote-agent" || exit 1
BIN="$HOME/remote-agent/RemoteAgent"
if command -v foot >/dev/null 2>&1; then exec foot -e "$BIN" -no-browser;
elif command -v kgx >/dev/null 2>&1; then exec kgx -- "$BIN" -no-browser;
elif command -v ptyxis >/dev/null 2>&1; then exec ptyxis -- "$BIN" -no-browser;
elif command -v gnome-terminal >/dev/null 2>&1; then exec gnome-terminal -- bash -c "\"$BIN\" -no-browser; exec bash";
elif command -v konsole >/dev/null 2>&1; then exec konsole -e "$BIN" -no-browser;
elif command -v alacritty >/dev/null 2>&1; then exec alacritty -e "$BIN" -no-browser;
elif command -v kitty >/dev/null 2>&1; then exec kitty "$BIN" -no-browser;
elif command -v xterm >/dev/null 2>&1; then exec xterm -e "$BIN" -no-browser;
else exec "$BIN" -no-browser; fi
EOS
chmod +x "$DIR/run.sh"
APPDIR="$HOME/.local/share/applications"
mkdir -p "$APPDIR"
cat > "$APPDIR/remote-agent.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=RemoteAgent
Comment=RemoteAgent: панель http://127.0.0.1:8080 (локально без токена)
Exec=$DIR/run.sh
Icon=utilities-terminal
Terminal=false
Categories=Utility;Network;
EOF
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPDIR" >/dev/null 2>&1 || true
echo ""
echo "Готово!"
echo "Ярлык «RemoteAgent» создан в меню приложений (открывается в терминале)."
echo "Вручную:  $DIR/RemoteAgent -no-browser"
echo "Панель:   http://127.0.0.1:8080 (на самом телефоне — без токена)"
echo "Ссылку из терминала/панели вставьте ассистенту в чат Arena."
