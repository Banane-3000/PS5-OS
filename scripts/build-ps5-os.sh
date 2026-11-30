#!/usr/bin/env bash
# Builds PS5-OS (a PlayStation 5 style home screen for the NumWorks n0110, n0115 and n0120) on YOUR
# machine, from NumWorks' official sources.
#
#   1. downloads Epsilon from github.com/numworks/epsilon at the pinned commit
#   2. applies patches/ps5-os-epsilon.patch (PS5 menu, and
#      the fix for the Home / On-Off crash)
#   3. compiles the userland for slot B (n0120, third-party apps allowed)
#   4. fills installer/ with what the one-click installer needs:
#        installer/firmware/  ps5-os.B.dfu + ps5-os.B.elf (symbols)
#        installer/numworks/  NumWorks' dfu.py, and the EADK runtime to link
#                             .nwa games at their address in slot B
#   5. if games/ holds .nwa games, copies them to installer/games/ and
#      pre-links them (installer/firmware/games.bin + games.json), so that
#      installing them needs no ARM toolchain (Windows PCs)
#
# Nothing from NumWorks is stored in this repository: their code is fetched
# from their own repository and only ever lives on your machine.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
COMMIT="$(cat "$ROOT/EPSILON_COMMIT")"
SRC="$ROOT/firmware"
VENV="$ROOT/.venv"
OUT="$ROOT/installer"
JOBS="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"
MODEL="${MODEL:-n0120}"   # n0110, n0115 ou n0120 : MODEL=n0110 ./scripts/build-ps5-os.sh
# La n0115 est une révision de la n0110 : même firmware (plateforme Epsilon n0110).
case "$MODEL" in
  n0110|n0115) PLATFORM=n0110 ;;
  n0120) PLATFORM=n0120 ;;
  *) echo "Modèle inconnu : $MODEL (n0110, n0115 ou n0120)"; exit 1 ;;
esac

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }

# Epsilon needs GNU Make >= 4.3 (macOS ships 3.81: brew install make -> gmake)
MAKE_BIN=make
if command -v gmake >/dev/null; then MAKE_BIN=gmake; fi

for tool in git "$MAKE_BIN" python3; do
  command -v "$tool" >/dev/null || { echo "Il manque « $tool »."; exit 1; }
done
if ! command -v arm-none-eabi-gcc >/dev/null; then
  echo "Le compilateur ARM est absent (macOS : brew install --cask gcc-arm-embedded)."
  exit 1
fi

say "1/5  Sources officielles d'Epsilon ($COMMIT)"
if [ ! -d "$SRC/.git" ]; then
  # Without blobs first: only the files of the pinned commit get downloaded.
  git clone --filter=blob:none --no-checkout https://github.com/numworks/epsilon.git "$SRC"
fi
git -C "$SRC" fetch --quiet origin "$COMMIT" 2>/dev/null || true
git -C "$SRC" checkout --quiet --force "$COMMIT"
git -C "$SRC" clean -fdq -e output -e .venv

say "2/5  Application du patch PS5-OS"
git -C "$SRC" apply --whitespace=nowarn "$ROOT/patches/ps5-os-epsilon.patch"

# Screen refresh: Escher wakes the menu up once per "tick" (Timer::TickDuration,
# 300 ms by default), which is why animations are choppy. REFRESH_MS=100 makes
# the tick 3 times faster (REFRESH_MS=300 keeps the original). The other
# timers of Epsilon are written in milliseconds divided by TickDuration, so
# they keep their real durations. The file that DEFINES the constant is looked
# for (not the ones that only use it); if it is not found nothing is changed
# and the matching lines are printed here so that it can be adapted.
REFRESH_MS="${REFRESH_MS:-100}"
say "2b  Rafraîchissement de l'écran (REFRESH_MS=$REFRESH_MS)"
TICK_DEF="$(grep -rnE 'TickDuration *= *[0-9]+' "$SRC/epsilon/escher" 2>/dev/null | head -1 || true)"
TICK_FILE="${TICK_DEF%%:*}"
REFRESH_MSG="Rafraîchissement : inchangé (300 ms)."
if [ "$REFRESH_MS" != "300" ] && [ -n "$TICK_FILE" ] && [ -f "$TICK_FILE" ]; then
  echo "Définition trouvée : $TICK_DEF"
  sed -i -E "s/(TickDuration *= *)[0-9]+/\\1$REFRESH_MS/" "$TICK_FILE"
  if grep -Eq "TickDuration *= *$REFRESH_MS" "$TICK_FILE"; then
    REFRESH_MSG="Rafraîchissement : TickDuration -> $REFRESH_MS ms ($TICK_FILE)."
  else
    REFRESH_MSG="ATTENTION : TickDuration n'a pas pu être modifiée ($TICK_FILE)."
  fi
elif [ "$REFRESH_MS" != "300" ]; then
  REFRESH_MSG="ATTENTION : la définition de TickDuration n'a pas été trouvée, le rafraîchissement reste à 300 ms."
  grep -rnE '(static|constexpr|const|enum|define).*TickDuration' "$SRC/epsilon" 2>/dev/null | head -12 || true
fi
echo "$REFRESH_MSG"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  printf '### PS5-OS : rafraichissement\n\n%s\n' "$REFRESH_MSG" >> "$GITHUB_STEP_SUMMARY"
fi

say "3/5  Environnement Python de compilation"
[ -x "$VENV/bin/python3" ] || python3 -m venv "$VENV"
"$VENV/bin/pip" -q install setuptools lz4 pypng pyelftools stringcase parse rich black
ln -sfn "$VENV" "$SRC/.venv"
ln -sfn ../.venv "$SRC/epsilon/.venv"

say "4/5  Compilation de PS5-OS ($MODEL, slot B) : quelques minutes"
PATH="$VENV/bin:$PATH" "$MAKE_BIN" -C "$SRC/epsilon" PLATFORM="$PLATFORM" \
  PYTHON="$VENV/bin/python3" -j"$JOBS" userland.allow3rdparty.B.dfu >"$ROOT/.build.log" 2>&1 \
  || { tail -30 "$ROOT/.build.log"; echo "Échec, voir .build.log"; exit 1; }

BUILD="$SRC/epsilon/output/release/$PLATFORM"
mkdir -p "$OUT/firmware" "$OUT/numworks/eadk" "$OUT/games"
cp "$BUILD/userland.allow3rdparty.B.dfu" "$OUT/firmware/ps5-os.B.dfu"
arm-none-eabi-strip --strip-debug -o "$OUT/firmware/ps5-os.B.elf" "$BUILD/userland.allow3rdparty.B.elf"

# NumWorks' DFU tool and the pyusb copy it ships with
cp "$SRC/epsilon/tools/device/dfu.py" "$OUT/numworks/dfu.py"
rm -rf "$OUT/numworks/usb"
cp -R "$SRC/epsilon/tools/device/usb" "$OUT/numworks/usb"

# EADK runtime for the games, as one relocatable object + its linker script
EADK="$SRC/epsilon/eadk"
TMP="$(mktemp -d)"
CPU="-mcpu=cortex-m7 -mthumb -mfloat-abi=hard -mfpu=fpv5-d16 -Os -fno-tree-loop-distribute-patterns -DPLATFORM_DEVICE=1 -ffunction-sections -fdata-sections"
INC="-I$EADK/include -I$SRC/shared -I$SRC/shared/ion/src/device"
# shellcheck disable=SC2086
arm-none-eabi-gcc $CPU $INC -c "$EADK/src/platform.c" -o "$TMP/platform.o"
# shellcheck disable=SC2086
arm-none-eabi-gcc $CPU $INC -std=c++20 -fno-exceptions -fno-rtti -c "$EADK/src/svc.cpp" -o "$TMP/svc.o"
# shellcheck disable=SC2086
arm-none-eabi-gcc $CPU $INC -std=c++20 -fno-exceptions -fno-rtti -c "$EADK/src/trampoline.cpp" -o "$TMP/trampoline.o"
arm-none-eabi-ld -r "$TMP/platform.o" "$TMP/svc.o" "$TMP/trampoline.o" -o "$OUT/numworks/eadk/eadk.o"
cp "$EADK/src/linker.ld" "$OUT/numworks/eadk/linker.ld"
rm -rf "$TMP"

say "Place exacte pour les jeux"
"$VENV/bin/python3" - "$OUT" <<'PY'
import json, os, sys
from pathlib import Path
out = Path(sys.argv[1])
sys.path.insert(0, str(out))
import link_games
sym = link_games.symbols(str(out / "firmware" / "ps5-os.B.elf"))
cap = sym["_external_apps_flash_end"] - sym["_external_apps_flash_start"]
mx = cap - link_games.SECTOR  # one erased sector ends the list of apps
info = {"capacity": cap, "maxGames": mx, "maxGamesKo": mx // 1024}
(out / "firmware" / "games-capacity.json").write_text(json.dumps(info, indent=1))
msg = (f"Place MAX pour les jeux : {mx} octets = {mx // 1024} Ko "
       f"(chaque jeu occupe un multiple de {link_games.SECTOR // 1024} Ko)")
print(msg)
summary = os.environ.get("GITHUB_STEP_SUMMARY")
if summary:
    with open(summary, "a", encoding="utf-8") as f:
        f.write("### PS5-OS : place pour les jeux\n\n" + msg + "\n")
PY

say "5/5  Jeux"
rm -f "$OUT/firmware/games.bin" "$OUT/firmware/games.json"
shopt -s nullglob
GAMES=("$ROOT"/games/*.nwa)
if [ ${#GAMES[@]} -gt 0 ]; then
  cp "${GAMES[@]}" "$OUT/games/"
fi
INSTALLED=("$OUT"/games/*.nwa)
if [ ${#INSTALLED[@]} -gt 0 ]; then
  "$VENV/bin/python3" "$OUT/link_games.py" "$OUT/firmware/ps5-os.B.elf" \
    "$OUT/games" "$OUT/firmware/games.bin" --report "$OUT/firmware/games-report.json"
  "$VENV/bin/python3" - "$OUT" <<'PY'
import hashlib, json, sys
from pathlib import Path
out = Path(sys.argv[1])
report = json.loads((out / "firmware" / "games-report.json").read_text())
linked = {g["name"]: g["linked"] for g in report["games"]}
games = [{"name": p.name, "sha1": hashlib.sha1(p.read_bytes()).hexdigest(),
          "linked": linked.get(p.name)}
         for p in sorted((out / "games").glob("*.nwa"))]
(out / "firmware" / "games.json").write_text(json.dumps({"games": games}, indent=1))
PY
  echo "${#INSTALLED[@]} jeu(x) préparé(s)."
else
  echo "Aucun jeu (mets des .nwa dans games/ pour les inclure)."
fi

say "PS5-OS est prêt dans installer/."
echo "Mac : double-clique sur « installer/Installer PS5-OS.command » (ou : python3 installer/server.py)."
echo "Windows : l'installateur .exe se fait sur un PC Windows avec scripts/build-windows-installer.py,"
echo "          ou dans ta copie privée sur GitHub (Actions > Build PS5-OS)."
