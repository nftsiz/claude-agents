#!/bin/bash
# Claude Code bulut ortami kurulum betigi (nftsiz/claude-agents).
# 1) Anthropic resmi eklentilerini kurar  2) Bu depodaki ajanlari ve kurallari ~/.claude'a kopyalar
# 3) Android SDK'yi kurar (platform 35, build-tools 35.0.0, platform-tools).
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
A=claude-agents
if [ ! -d "$A/.claude/agents" ]; then
  A="$T/claude-agents"
  git clone -q --depth 1 https://github.com/nftsiz/claude-agents "$A" || fail "depo klonlanamadi"
fi
if [ -d "$A/.claude/agents" ]; then
  cp "$A"/.claude/agents/*.md "$HOME/.claude/agents/" || fail "ajanlar kopyalanamadi"
  # CLAUDE.md: isaretli blogu her seferinde yenile, kullanicinin kendi satirlarina dokunma
  U="$HOME/.claude/CLAUDE.md"
  B="<!-- claude-agents:start -->"
  E="<!-- claude-agents:end -->"
  touch "$U"
  awk -v b="$B" -v e="$E" '$0==b{s=1;next} $0==e{s=0;next} !s' "$U" > "$T/u"
  { cat "$T/u"; echo "$B"; cat "$A/CLAUDE.md"; echo "$E"; } > "$U" || fail "CLAUDE.md yazilamadi"
fi

# 3) Android SDK (lisanslar kullanici onayiyla kabul edildi: developer.android.com/studio/terms)
SDK="${ANDROID_SDK_DIR:-/opt/android-sdk}"
CLT=commandlinetools-linux-17093898_latest.zip
if [ ! -d "$SDK/platforms/android-35" ]; then
  mkdir -p "$SDK/cmdline-tools"
  if [ ! -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ]; then
    curl -fsSLo "$T/clt.zip" "https://dl.google.com/android/repository/$CLT" \
      && unzip -q "$T/clt.zip" -d "$T/clt" \
      && mv "$T/clt/cmdline-tools" "$SDK/cmdline-tools/latest" || fail "Android komut satiri araclari kurulamadi"
  fi
  SM="$SDK/cmdline-tools/latest/bin/sdkmanager"
  if [ -x "$SM" ]; then
    yes | "$SM" --sdk_root="$SDK" --licenses >/dev/null || true
    "$SM" --sdk_root="$SDK" "platforms;android-35" "build-tools;35.0.0" "platform-tools" \
      >"$T/sdk.log" 2>&1 || fail "Android SDK paketleri kurulamadi"
    grep -v '^\[' "$T/sdk.log" | tail -20
  fi
fi
if [ -d "$SDK/platforms/android-35" ]; then
  P='export ANDROID_HOME='"$SDK"'; export ANDROID_SDK_ROOT=$ANDROID_HOME'
  P="$P"'; export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"'
  for f in /etc/profile.d/android-sdk.sh "$HOME/.bashrc"; do
    grep -qs 'ANDROID_HOME=' "$f" || echo "$P" >> "$f" || fail "ortam degiskeni yazilamadi: $f"
  done
fi

echo "== bitti: $ERR hata"
[ "$ERR" -gt 0 ] && echo "claude-agents kurulumu: $ERR hata, ayrinti $LOG" >&3
exit 0
