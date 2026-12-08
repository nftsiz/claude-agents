#!/bin/bash
# Claude Code bulut ortami kurulum betigi (nftsiz/claude-agents).
# 1) Anthropic resmi eklentilerini kurar  2) Bu depodaki ajanlari ve kurallari ~/.claude'a kopyalar
# 3) Android SDK'yi kurar (platform 35, build-tools 35.0.0 ve 34.0.0, platform-tools).
# Oturumun acilmasini asla engellemez; hatalar ~/.claude/setup.log dosyasina yazilir.
mkdir -p "$HOME/.claude/agents"
LOG="$HOME/.claude/setup.log"
exec 3>&2 >>"$LOG" 2>&1
echo "== $(date -u +%FT%TZ) kurulum basladi"
ERR=0
fail() { echo "HATA: $*"; ERR=$((ERR+1)); }
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

# 1) Anthropic resmi eklentileri
C=$(command -v claude || true)
[ -z "$C" ] && [ -x /opt/node22/bin/claude ] && C=/opt/node22/bin/claude
if [ -n "$C" ]; then
  M=claude-plugins-official
  "$C" plugin marketplace add anthropics/claude-plugins-official || fail "marketplace eklenemedi"
  for p in agent-sdk-dev champion-kit claude-security code-modernization \
    code-simplifier feature-dev hookify math-proof plugin-dev \
    pr-review-toolkit skill-creator \
    frontend-design playwright chrome-devtools-mcp modern-web-guidance expo; do
    "$C" plugin install "$p@$M" --scope user || fail "eklenti kurulamadi: $p"
  done
else
  fail "claude komutu bulunamadi, eklentiler atlandi"
fi

# 2) Kendi ajanlarimiz ve kurallarimiz
# Oturumda bu deponun checkout'u varsa onu kullan (dal ne olursa olsun); yoksa GitHub'dan cek.
A=""; LOCAL=""
for d in . claude-agents */; do
  case "$(git -C "$d" remote get-url origin 2>/dev/null)" in
    *nftsiz/claude-agents*) [ -d "$d/.claude/agents" ] && A="$d" && LOCAL=1 && break ;;
  esac
done
if [ -z "$A" ]; then
  A="$T/claude-agents"
  git clone -q --depth 1 https://github.com/nftsiz/claude-agents "$A" || fail "depo klonlanamadi"
fi
if [ -d "$A/.claude/agents" ]; then
  cp "$A"/.claude/agents/*.md "$HOME/.claude/agents/" || fail "ajanlar kopyalanamadi"
  # CLAUDE.md: isaretli blogu yenile, kullanicinin kendi satirlarina dokunma.
  # Depo oturumda aciksa kurallar proje duzeyinde yuklenir; blogu yazma (iki kez yuklenmesin).
  U="$HOME/.claude/CLAUDE.md"
  B="<!-- claude-agents:start -->"
  E="<!-- claude-agents:end -->"
  touch "$U"
  awk -v b="$B" -v e="$E" '$0==b{s=1;next} $0==e{s=0;next} !s' "$U" > "$T/u"
  if [ -n "$LOCAL" ]; then cp "$T/u" "$U"
  else { cat "$T/u"; echo "$B"; cat "$A/CLAUDE.md"; echo "$E"; } > "$U"
  fi || fail "CLAUDE.md yazilamadi"
fi

# 3) Android SDK (lisanslar kullanici onayiyla kabul edildi: developer.android.com/studio/terms)
SDK="${ANDROID_SDK_DIR:-/opt/android-sdk}"
CLT=commandlinetools-linux-17093898_latest.zip
PKGS="platforms;android-35 build-tools;35.0.0 build-tools;34.0.0 platform-tools"
sdk_ok() { for k in $PKGS; do [ -d "$SDK/${k//;//}" ] || return 1; done; }
if ! sdk_ok; then
  SM="$SDK/cmdline-tools/latest/bin/sdkmanager"
  if [ ! -x "$SM" ]; then
    rm -rf "$SDK/cmdline-tools/latest" "$T/clt"; mkdir -p "$SDK/cmdline-tools"
    curl -fsSLo "$T/clt.zip" "https://dl.google.com/android/repository/$CLT" \
      && unzip -q "$T/clt.zip" -d "$T/clt" \
      && mv "$T/clt/cmdline-tools" "$SDK/cmdline-tools/latest" || fail "Android komut satiri araclari kurulamadi"
  fi
  if [ -x "$SM" ]; then
    yes 2>/dev/null | "$SM" --sdk_root="$SDK" --licenses >"$T/lic.log" 2>&1 \
      || { fail "Android lisans adimi basarisiz"; tail -5 "$T/lic.log"; }
    "$SM" --sdk_root="$SDK" $PKGS >"$T/sdk.log" 2>&1 \
      || { fail "Android SDK paketleri kurulamadi"; grep -v '^\[' "$T/sdk.log" | tail -20; }
    sdk_ok || fail "Android SDK eksik: $PKGS"
  else
    fail "sdkmanager bulunamadi"
  fi
fi
if sdk_ok; then
  # .bashrc'nin EN BASINA yaz: "etkilesimli degilse cik" satirindan once (Claude'un kabugu etkilesimsiz)
  L="export ANDROID_HOME=$SDK ANDROID_SDK_ROOT=$SDK; export PATH=\"\$PATH:\$ANDROID_HOME/cmdline-tools/latest/bin"
  L="$L:\$ANDROID_HOME/platform-tools:\$ANDROID_HOME/build-tools/35.0.0\" # android-sdk"
  R="$HOME/.bashrc"; touch "$R"
  grep -v '# android-sdk$' "$R" > "$T/rc"; { echo "$L"; cat "$T/rc"; } > "$R" || fail ".bashrc yazilamadi"
  echo "$L" > /etc/profile.d/android-sdk.sh 2>/dev/null || true
  # Claude'un Bash araci .bashrc'den sonra anlik goruntudeki sabit PATH'i yukler; .bashrc'deki
  # PATH eklemesi orada kaybolur. Araclari zaten PATH'te olan /usr/local/bin'e baglayarak cozeriz.
  BIN=/usr/local/bin; [ -w "$BIN" ] || { BIN="$HOME/.local/bin"; mkdir -p "$BIN"; }
  for f in "$SDK"/cmdline-tools/latest/bin/* "$SDK"/platform-tools/* "$SDK"/build-tools/35.0.0/*; do
    [ -f "$f" ] && [ -x "$f" ] || continue
    n=$(basename "$f"); [ -e "$BIN/$n" ] && [ ! -L "$BIN/$n" ] && continue  # gercek dosyayi ezme
    ln -sf "$f" "$BIN/$n" || fail "baglanti kurulamadi: $n"
  done
  command -v adb >/dev/null || PATH="$PATH:$BIN"
  for c in adb sdkmanager aapt2; do command -v "$c" >/dev/null || fail "PATH'te yok: $c"; done
fi

echo "== bitti: $ERR hata"
[ "$ERR" -gt 0 ] && echo "claude-agents kurulumu: $ERR hata, ayrinti $LOG" >&3
exit 0
