#!/usr/bin/env bash
#
# Costruisce un pacchetto **AppImage** per Linux (x86_64 / aarch64) a partire
# dall'app-image generata da jpackage tramite Compose Desktop.
#
# Compose Desktop sa produrre solo l'"app-image" di jpackage (launcher nativo +
# runtime Java integrato) e i pacchetti deb/rpm: il formato `.AppImage` non è
# gestito dal plugin. Questo script prende quindi quella cartella, la dispone
# in un AppDir secondo le specifiche AppImage e la impacchetta con
# `appimagetool`.
#
# Uso:
#   ./desktop/packaging/linux/build-appimage.sh [--app-image DIR] [--out-dir DIR] [--work-dir DIR]
#
# Opzioni:
#   --app-image DIR   cartella dell'app-image jpackage (default: auto-rilevata
#                     in desktop/build/compose/binaries/main/app)
#   --out-dir DIR     cartella di destinazione (default: <repo>/dist)
#   --work-dir DIR    cartella temporanea (default: <repo>/build/appimage)
#   -h, --help        mostra questo aiuto
#
# Variabili d'ambiente:
#   LUMA_VERSION   versione dell'app (default: letta da desktop/build.gradle.kts)
#   APPIMAGETOOL   percorso di un appimagetool gia' scaricato/eseguibile
#   ARCH           architettura target (default: `uname -m`)
#
# Esempio:
#   gradle -p desktop createDistributable
#   ./desktop/packaging/linux/build-appimage.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
DESKTOP_DIR="$ROOT_DIR/desktop"

APP_NAME="LumaPerTapo"
APP_ID="luma"          # nome dell'icona / Icon= nel file .desktop
APP_BINARY_NAME="LumaPerTapo"

OUT_DIR="${OUT_DIR:-$ROOT_DIR/dist}"
WORK_DIR="${WORK_DIR:-$ROOT_DIR/build/appimage}"
APP_IMAGE_DIR="${APP_IMAGE_DIR:-}"
ARCH="${ARCH:-$(uname -m)}"

log() { printf '\033[1;35m[appimage]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[appimage] errore:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'USAGE'
Costruisce un AppImage per Linux a partire dall'app-image di jpackage.

Uso:
  ./desktop/packaging/linux/build-appimage.sh [opzioni]

Opzioni:
  --app-image DIR   cartella dell'app-image jpackage (default: auto-rilevata
                    in desktop/build/compose/binaries/main/app)
  --out-dir DIR     cartella di destinazione (default: <repo>/dist)
  --work-dir DIR    cartella temporanea (default: <repo>/build/appimage)
  -h, --help        mostra questo aiuto

Variabili d'ambiente:
  LUMA_VERSION      versione dell'app (default: letta da desktop/build.gradle.kts)
  APPIMAGETOOL      percorso di un appimagetool gia' scaricato/eseguibile
  ARCH              architettura target (default: uname -m)

Esempio:
  gradle -p desktop createDistributable
  ./desktop/packaging/linux/build-appimage.sh
USAGE
    exit "${1:-0}"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --app-image) APP_IMAGE_DIR="${2:?--app-image richiede un percorso}"; shift 2 ;;
        --out-dir)   OUT_DIR="${2:?--out-dir richiede un percorso}"; shift 2 ;;
        --work-dir)  WORK_DIR="${2:?--work-dir richiede un percorso}"; shift 2 ;;
        -h|--help)   usage 0 ;;
        *) echo "Opzione non riconosciuta: $1" >&2; usage 1 ;;
    esac
done

# ---------------------------------------------------------------- versione ---
if [ -z "${LUMA_VERSION:-}" ]; then
    LUMA_VERSION="$(sed -n 's/^[[:space:]]*packageVersion[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' \
        "$DESKTOP_DIR/build.gradle.kts" | head -n 1)"
fi
[ -n "${LUMA_VERSION:-}" ] || die "impossibile determinare la versione (usa LUMA_VERSION=...)"
log "versione applicazione: $LUMA_VERSION"

# ------------------------------------------------------------ architettura ---
case "$ARCH" in
    x86_64|amd64)   ARCH="x86_64" ;;
    aarch64|arm64)  ARCH="aarch64" ;;
    *) die "architettura non supportata: $ARCH (attese x86_64 o aarch64)" ;;
esac

# --------------------------------------------------------------- app-image ---
if [ -z "$APP_IMAGE_DIR" ]; then
    APP_IMAGE_BASE="$DESKTOP_DIR/build/compose/binaries/main/app"
    [ -d "$APP_IMAGE_BASE" ] \
        || die "app-image non trovata: esegui prima 'gradle -p desktop createDistributable'"
    APP_IMAGE_DIR="$(find "$APP_IMAGE_BASE" -mindepth 1 -maxdepth 1 -type d | sort | head -n 1)"
fi
[ -n "${APP_IMAGE_DIR:-}" ] && [ -d "$APP_IMAGE_DIR" ] \
    || die "app-image non trovata in '$APP_IMAGE_DIR'"

LAUNCHER="$APP_IMAGE_DIR/bin/$APP_BINARY_NAME"
[ -x "$LAUNCHER" ] \
    || die "launcher '$APP_BINARY_NAME' non trovato in $APP_IMAGE_DIR/bin (app-image incompleta?)"
log "app-image: $APP_IMAGE_DIR"

# ---------------------------------------------------------------- icona PNG ---
ICON_SOURCE="${ICON_SOURCE:-$DESKTOP_DIR/src/main/composeResources/drawable/ic_launcher.png}"
[ -f "$ICON_SOURCE" ] || die "icona non trovata: $ICON_SOURCE"

# ------------------------------------------------------------------ AppDir ---
APPDIR="$WORK_DIR/$APP_NAME.AppDir"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/lib" \
         "$APPDIR/usr/bin" \
         "$APPDIR/usr/share/applications" \
         "$APPDIR/usr/share/icons/hicolor/256x256/apps"

log "copio l'app-image in AppDir/usr/lib/luma"
cp -a "$APP_IMAGE_DIR" "$APPDIR/usr/lib/luma"

# AppRun + collegamento in usr/bin
install -m 0755 "$SCRIPT_DIR/AppRun" "$APPDIR/AppRun"
ln -sfn "../lib/luma/bin/$APP_BINARY_NAME" "$APPDIR/usr/bin/$APP_BINARY_NAME"

# Icona (standard AppImage: icona alla radice + .DirIcon)
install -m 0644 "$ICON_SOURCE" "$APPDIR/$APP_ID.png"
cp "$APPDIR/$APP_ID.png" "$APPDIR/.DirIcon"
install -m 0644 "$ICON_SOURCE" "$APPDIR/usr/share/icons/hicolor/256x256/apps/$APP_ID.png"

# File .desktop (alla radice per lo standard AppImage + in usr/share)
sed "s/@LUMA_VERSION@/$LUMA_VERSION/" "$SCRIPT_DIR/luma-per-tapo.desktop" > "$APPDIR/$APP_ID.desktop"
install -m 0644 "$APPDIR/$APP_ID.desktop" "$APPDIR/usr/share/applications/luma-per-tapo.desktop"

# ------------------------------------------------------------- appimagetool ---
mkdir -p "$WORK_DIR"
TOOL_DIR="$WORK_DIR/appimagetool"
TOOL_APPIMAGE="$TOOL_DIR/appimagetool-$ARCH.AppImage"

if [ -n "${APPIMAGETOOL:-}" ]; then
    [ -x "$APPIMAGETOOL" ] || die "APPIMAGETOOL non eseguibile: $APPIMAGETOOL"
    TOOL_APPIMAGE="$APPIMAGETOOL"
else
    mkdir -p "$TOOL_DIR"
    if [ ! -x "$TOOL_APPIMAGE" ]; then
        log "scarico appimagetool ($ARCH)"
        curl -fsSL --retry 3 --retry-delay 2 -o "$TOOL_APPIMAGE" \
            "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-$ARCH.AppImage" \
            || die "download di appimagetool fallito (rete bloccata? scaricalo a mano e usa APPIMAGETOOL=...)"
        chmod +x "$TOOL_APPIMAGE"
    fi
fi

# Estraiamo appimagetool per non dipendere da FUSE (spesso assente in CI e nei
# container): l'AppImage di appimagetool è autoestraente con
# `--appimage-extract`. Se il tool fornito non è un'AppImage (binario nativo)
# lo usiamo direttamente.
mkdir -p "$TOOL_DIR"
rm -rf "$TOOL_DIR/squashfs-root"
APPIMAGETOOL_BIN=""
if ( cd "$TOOL_DIR" && "$TOOL_APPIMAGE" --appimage-extract >/dev/null 2>&1 ); then
    if [ -x "$TOOL_DIR/squashfs-root/AppRun" ]; then
        APPIMAGETOOL_BIN="$TOOL_DIR/squashfs-root/AppRun"
        log "appimagetool estratto (nessuna dipendenza da FUSE)"
    fi
fi
if [ -z "$APPIMAGETOOL_BIN" ]; then
    APPIMAGETOOL_BIN="$TOOL_APPIMAGE"
    log "uso appimagetool direttamente: $APPIMAGETOOL_BIN"
fi

command -v mksquashfs >/dev/null 2>&1 \
    || log "attenzione: mksquashfs non trovato nel PATH (appimagetool di solito ne include una copia)"

# ------------------------------------------------------------------- build ---
mkdir -p "$OUT_DIR"
OUT_FILE="$OUT_DIR/Luma-per-Tapo-$LUMA_VERSION-$ARCH.AppImage"
rm -f "$OUT_FILE"

EXTRA_ARGS=()
if "$APPIMAGETOOL_BIN" --help 2>&1 | grep -q -- '--no-appstream'; then
    EXTRA_ARGS+=(--no-appstream)   # nessun metainfo AppStream nel progetto
fi

log "creo $(basename "$OUT_FILE")"
ARCH="$ARCH" "$APPIMAGETOOL_BIN" ${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"} "$APPDIR" "$OUT_FILE" \
    || die "appimagetool ha fallito"

[ -f "$OUT_FILE" ] || die "AppImage non creata: $OUT_FILE"
chmod +x "$OUT_FILE"

log "fatto: $OUT_FILE ($(du -m "$OUT_FILE" | cut -f1) MB)"
