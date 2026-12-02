#!/bin/bash
# Discord TR Bypass — macOS installer
# Runs Discord through a local SpoofDPI proxy (no VPN, no remote server).
# Only Discord uses the proxy; games and everything else stay on your normal connection.
#
# One-line install (paste into Terminal):
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main/install.sh)"
set -e

REPO_RAW="https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main"
PORT=8089
PROBE_PORT=8090
DIR="$HOME/Library/Application Support/discord-bypass"
AGENTS="$HOME/Library/LaunchAgents"
LOG="$HOME/Library/Logs/spoofdpi-discord.log"
DISCORD_APP="/Applications/Discord.app"

say()  { printf "\n\033[1;36m==>\033[0m %s\n" "$*"; }
ok()   { printf "   \033[32m✓\033[0m %s\n" "$*"; }
die()  { printf "\n\033[31m✗ %s\033[0m\n" "$*"; exit 1; }

[ "$(uname)" = "Darwin" ] || die "Bu kurulum sadece Mac için."
[ "$(id -u)" != 0 ] || die "sudo ile çalıştırma. Komutu olduğu gibi yapıştır."

load_brew() {
  command -v brew >/dev/null && return 0
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && return 0
  done
  return 1
}

# --- 1. Homebrew --------------------------------------------------------------
say "Homebrew kontrol ediliyor"
if ! load_brew; then
  echo "   Homebrew yok, şimdi kurulacak (Mac'ler için standart program yükleyicisi)."
  echo "   • Mac şifreni isteyecek: yazarken ekranda görünmez, yazıp Enter'a bas."
  echo "   • 'Press RETURN' derse Enter'a bas."
  echo "   • Apple 'Komut Satırı Araçları' kurulumu isteyebilir, 'Yükle' de."
  echo "   Bu adım 5-15 dakika sürebilir."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    || die "Homebrew kurulamadı. İnternetini kontrol edip komutu tekrar çalıştır."
  load_brew || die "Homebrew kuruldu ama bulunamadı. Terminal'i kapatıp aç ve komutu tekrar çalıştır."
fi
ok "$(brew --version | head -1)"

# --- 2. SpoofDPI --------------------------------------------------------------
say "SpoofDPI kuruluyor (birkaç dakika sürebilir)"
brew list spoofdpi >/dev/null 2>&1 || HOMEBREW_NO_AUTO_UPDATE=1 brew install spoofdpi
SPOOF="$(brew --prefix)/bin/spoofdpi"
[ -x "$SPOOF" ] || die "spoofdpi bulunamadı: $SPOOF"
ok "SpoofDPI kurulu"

# --- 3. Find a bypass method that works on this connection --------------------
say "İnternetinde hangi yöntemin çalıştığı test ediliyor"
URLS=(
  "https://discord.com/api/v9/gateway"
  "https://gateway.discord.gg/"
  "https://cdn.discordapp.com/"
  "https://updates.discord.com/"
  "https://discord.com/api/download?platform=osx"
)
BASE=(--clean --no-tui --dns-mode https --dns-https-url https://1.1.1.1/dns-query --dns-cache --dns-timeout 8000)
METHODS=(
  "--https-split-mode chunk --https-chunk-size 1"
  "--https-split-mode random"
  "--https-split-mode chunk --https-chunk-size 5 --https-disorder"
  "--https-split-mode chunk --https-chunk-size 1 --https-disorder"
  "--https-split-mode first-byte"
  "--https-split-mode sni"
)

probe() {
  # shellcheck disable=SC2086
  "$SPOOF" "${BASE[@]}" --listen-addr 127.0.0.1:$PROBE_PORT $1 >/dev/null 2>&1 &
  local pid=$! good=0 total=0
  sleep 2
  for round in 1 2; do
    for u in "${URLS[@]}"; do
      total=$((total+1))
      c=$(curl -s -o /dev/null -w "%{http_code}" -m 10 -x "http://127.0.0.1:$PROBE_PORT" "$u" || true)
      [ "$c" != "000" ] && good=$((good+1))
    done
  done
  kill $pid 2>/dev/null; wait $pid 2>/dev/null || true
  echo "$good/$total"
}

CHOSEN=""
n=0
for m in "${METHODS[@]}"; do
  n=$((n+1))
  r=$(probe "$m")
  printf "   Yöntem %d: %s başarılı\n" "$n" "$r"
  if [ "${r%/*}" = "${r#*/}" ]; then CHOSEN="$m"; break; fi
done
[ -n "$CHOSEN" ] || die "Hiçbir yöntem Discord'a ulaşamadı. Bu ekranın görüntüsünü gönder."
ok "Çalışan yöntem bulundu (yöntem $n)"

# --- 4. Write config + helper scripts -----------------------------------------
say "Yardımcılar kuruluyor"
mkdir -p "$DIR" "$AGENTS"
printf '%s\n' "$SPOOF" > "$DIR/spoofdpi-path"
printf '%s\n' "$CHOSEN" > "$DIR/method"

cat > "$DIR/proxy.sh" <<'EOF'
#!/bin/bash
# Starts the local SpoofDPI proxy that only Discord uses.
DIR="$HOME/Library/Application Support/discord-bypass"
SPOOF="$(cat "$DIR/spoofdpi-path")"
# shellcheck disable=SC2046
exec "$SPOOF" --clean --no-tui --listen-addr 127.0.0.1:8089 \
  --dns-mode https --dns-https-url https://1.1.1.1/dns-query --dns-cache --dns-timeout 8000 \
  $(cat "$DIR/method")
EOF

cat > "$DIR/watch.sh" <<'EOF'
#!/bin/bash
# If Discord starts without the proxy (Dock icon, Spotlight, self-restart after update),
# close it and reopen it with the proxy.
PORT=8089
while true; do
  PID=$(pgrep -x Discord | head -1)
  if [ -n "$PID" ] && ! ps -o args= -p "$PID" | grep -q -- "--proxy-server"; then
    kill "$PID" 2>/dev/null
    for i in $(seq 1 50); do pgrep -x Discord >/dev/null || break; sleep 0.1; done
    pkill -9 -x Discord 2>/dev/null
    sleep 0.5
    HTTPS_PROXY="http://127.0.0.1:$PORT" HTTP_PROXY="http://127.0.0.1:$PORT" \
    https_proxy="http://127.0.0.1:$PORT" http_proxy="http://127.0.0.1:$PORT" \
    NO_PROXY="localhost,127.0.0.1" no_proxy="localhost,127.0.0.1" \
      nohup /Applications/Discord.app/Contents/MacOS/Discord --proxy-server="http://127.0.0.1:$PORT" >/dev/null 2>&1 &
    sleep 5
  fi
  sleep 1
done
EOF

cat > "$DIR/uninstall.sh" <<'EOF'
#!/bin/bash
# Removes the Discord bypass helpers. Discord and SpoofDPI themselves stay installed.
for l in local.discord-proxy-watch local.spoofdpi-discord; do
  launchctl bootout "gui/$(id -u)/$l" 2>/dev/null
  rm -f "$HOME/Library/LaunchAgents/$l.plist"
done
rm -rf "$HOME/Library/Application Support/discord-bypass"
echo "Discord bypass kaldırıldı."
EOF
chmod +x "$DIR/proxy.sh" "$DIR/watch.sh" "$DIR/uninstall.sh"

agent() { # label script [log]
  cat > "$AGENTS/$1.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$1</string>
  <key>ProgramArguments</key><array><string>$2</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>${3:-/dev/null}</string>
  <key>StandardErrorPath</key><string>${3:-/dev/null}</string>
</dict></plist>
EOF
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$AGENTS/$1.plist"
}

# stop any proxy already on the port (e.g. an older manual setup)
pkill -f "spoofdpi.*127.0.0.1:$PORT" 2>/dev/null || true
sleep 1
agent local.spoofdpi-discord "$DIR/proxy.sh" "$LOG"
for i in $(seq 1 50); do lsof -nP -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1 && break; sleep 0.1; done
lsof -nP -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1 || die "Proxy başlamadı. Log: $LOG"
ok "Proxy çalışıyor (Mac açılınca kendiliğinden başlar)"

# --- 5. Discord ---------------------------------------------------------------
if [ ! -d "$DISCORD_APP" ]; then
  say "Discord indiriliyor ve kuruluyor"
  HTTPS_PROXY="http://127.0.0.1:$PORT" HTTP_PROXY="http://127.0.0.1:$PORT" \
    HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask discord
fi
[ -d "$DISCORD_APP" ] || die "Discord kurulamadı."
ok "Discord kurulu"

agent local.discord-proxy-watch "$DIR/watch.sh"
ok "Otomatik düzeltici çalışıyor (Discord'u hangi ikondan açarsan aç çalışır)"

# --- 6. Optional ping fix -----------------------------------------------------
if (exec < /dev/tty) 2>/dev/null; then
  printf "\n   Wi-Fi'de oyunda ping zıplıyor mu? Ping düzeltmesini de kurayım mı? (e/h) "
  { read -r ans < /dev/tty; } 2>/dev/null || ans=h
  case "$ans" in
    e|E|evet|y|Y|yes)
      echo "   Mac şifreni isteyecek (yazarken görünmez, yazıp Enter'a bas)."
      sudo /bin/bash -c "$(curl -fsSL "$REPO_RAW/ping-fix/install.sh")" || echo "   Ping düzeltmesi kurulamadı, Discord kısmı yine de hazır."
      ;;
  esac
fi

say "Hazır! 🎉 Discord'u normal şekilde aç."
echo "   • Bir an 'Update failed' yazarsa bekle, kendini düzeltip açılır."
echo "   • macOS 'Arka plan öğeleri eklendi' derse izin ver / öyle bırak."
echo "   • Kaldırmak için: \"$DIR/uninstall.sh\""
