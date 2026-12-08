#!/usr/bin/env bash
# OpenXeen first-time setup for Linux (and macOS). Run it with `just setup`.
#
# Asks where the original game files and a JDK are, then writes openxeen.env in the repo root.
# It only looks inside this repo for game files, and downloads nothing unless you pick the
# download option (which puts a JDK in .jdk/ inside the repo).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$ROOT/openxeen.env"
JDK_DIR="$ROOT/.jdk"
MIN_JAVA=17

cyan() { printf '\033[36m%s\033[0m\n' "$*"; }
warn() { printf '\033[33m  %s\033[0m\n' "$*"; }
fail() { printf '\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------- helpers

# ask PROMPT [DEFAULT] -> sets ANSWER
ask() {
    local prompt="$1" def="${2:-}" line
    if [[ -n "$def" ]]; then printf '%s [%s]: ' "$prompt" "$def"; else printf '%s: ' "$prompt"; fi
    if ! IFS= read -r line; then echo; fail "Setup cancelled."; fi
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    line="${line#[\"\']}"; line="${line%[\"\']}"
    ANSWER="${line:-$def}"
}

# confirm PROMPT y|n -> exit status
confirm() {
    local hint="y/N"; [[ "$2" == y ]] && hint="Y/n"
    ask "$1 ($hint)"
    [[ -z "$ANSWER" ]] && { [[ "$2" == y ]]; return; }
    [[ "$ANSWER" =~ ^([yY]|[yY][eE][sS])$ ]]
}

# Absolute path for something the user typed; relative paths are taken from the repo root.
resolve_path() {
    local p="$1"
    [[ "$p" == "~"* ]] && p="$HOME${p#\~}"
    [[ "$p" != /* ]] && p="$ROOT/$p"
    if [[ -d "$p" ]]; then (cd "$p" && pwd); else printf '%s\n' "$p"; fi
}

# Path as stored in openxeen.env: relative if inside the repo.
config_path() {
    local p="${1%/}"
    if [[ "$p" == "$ROOT/"* ]]; then printf '%s\n' "${p#"$ROOT/"}"; else printf '%s\n' "$p"; fi
}

# Path as shown to the user: ./ in front of paths inside the repo.
display_path() {
    local p; p="$(config_path "$1")"
    if [[ "$p" == /* ]]; then printf '%s\n' "$p"; else printf './%s\n' "$p"; fi
}

config_get() {
    [[ -f "$CONFIG" ]] || return 0
    sed -n "s/^$1='\(.*\)'[[:space:]]*\$/\1/p" "$CONFIG" | head -n 1
}

# ---------------------------------------------------------------- game files

is_game_dir() {
    local dir="$1" f name cc=0 cur=0 mm3=0
    [[ -d "$dir" ]] || return 1
    for f in "$dir"/*; do
        [[ -f "$f" ]] || continue
        name="$(basename "$f" | tr '[:lower:]' '[:upper:]')"
        case "$name" in
            MM3.CC) mm3=1; cc=1 ;;
            *.CC)   cc=1 ;;
            *.CUR)  cur=1 ;;
        esac
    done
    if (( (cc && cur) || mm3 )); then return 0; fi
    return 1
}

game_names() {
    local dir="$1" games=()
    [[ -n "$(find "$dir" -maxdepth 1 -iname mm3.cc -print -quit)" ]] && games+=(MM3)
    [[ -n "$(find "$dir" -maxdepth 1 -iname xeen.cc -print -quit)" ]] && games+=(MM4)
    [[ -n "$(find "$dir" -maxdepth 1 -iname dark.cc -print -quit)" ]] && games+=(MM5)
    if (( ${#games[@]} == 0 )); then echo "unrecognised .cc files"; else (IFS=,; echo "${games[*]}" | sed 's/,/, /g'); fi
}

# Searches the repo only (symlinks not followed, build and tool folders skipped).
find_game_dirs() {
    CANDIDATES=()
    local dir
    while IFS= read -r dir; do
        if is_game_dir "$dir"; then CANDIDATES+=("$dir"); fi
    done < <(find "$ROOT" -maxdepth 4 \
                \( -name .git -o -name .jdk -o -name .maven -o -name .m2 -o -name .mvn -o -name .idea \
                   -o -name target -o -name src -o -name doco -o -name lib -o -name scripts -o -name node_modules \) -prune \
                -o -type d -print | sort)
}

ask_game_dir() {
    while true; do
        ask "Path to the folder with the game files (blank to cancel)"
        [[ -z "$ANSWER" ]] && fail "Setup cancelled."
        GAME_DIR="$(resolve_path "$ANSWER")"
        if is_game_dir "$GAME_DIR"; then return; fi
        warn "$GAME_DIR has no .cc + .cur files (or MM3.CC). Try again."
    done
}

select_game_dir() {
    local current="$1" i default=1
    echo; cyan "== Game files =="
    find_game_dirs

    if (( ${#CANDIDATES[@]} == 0 )); then
        echo "No folder with .cc and .cur files was found in the repo."
        echo "Copy your original game files (e.g. XEEN.CC, XEEN.CUR, DARK.CC, DARK.CUR) into mam_files/,"
        echo "or give the path to where they are."
        ask_game_dir; return
    fi

    if (( ${#CANDIDATES[@]} == 1 )); then
        GAME_DIR="${CANDIDATES[0]}"
        if confirm "Use the M&M files found in $(display_path "$GAME_DIR") ($(game_names "$GAME_DIR"))?" y; then return; fi
        ask_game_dir; return
    fi

    for i in "${!CANDIDATES[@]}"; do
        [[ -n "$current" && "$(config_path "${CANDIDATES[$i]}")" == "$current" ]] && default=$((i + 1))
        echo "  [$((i + 1))] $(display_path "${CANDIDATES[$i]}") ($(game_names "${CANDIDATES[$i]}"))"
    done
    while true; do
        ask "Choose 1-${#CANDIDATES[@]}, or type a path" "$default"
        if [[ "$ANSWER" =~ ^[0-9]+$ ]] && (( ANSWER >= 1 && ANSWER <= ${#CANDIDATES[@]} )); then
            GAME_DIR="${CANDIDATES[$((ANSWER - 1))]}"; return
        fi
        GAME_DIR="$(resolve_path "$ANSWER")"
        if is_game_dir "$GAME_DIR"; then return; fi
        warn "Not a choice or a game folder: $ANSWER"
    done
}

# ---------------------------------------------------------------- JDK

# java_info JAVA_EXECUTABLE -> sets J_HOME J_MAJOR J_VERSION; fails if it is not a working java.
java_info() {
    local out spec
    [[ -n "$1" && -x "$1" ]] || return 1
    out="$("$1" -XshowSettings:properties -version 2>&1)" || return 1
    J_HOME="$(printf '%s\n' "$out" | sed -n 's/^ *java\.home = //p' | head -n 1)"
    J_VERSION="$(printf '%s\n' "$out" | sed -n 's/^ *java\.version = //p' | head -n 1)"
    spec="$(printf '%s\n' "$out" | sed -n 's/^ *java\.specification\.version = //p' | head -n 1)"
    [[ -n "$J_HOME" && -n "$spec" ]] || return 1
    spec="${spec#1.}"; J_MAJOR="${spec%%.*}"
}

# jdk_info JDK_HOME (also accepts a macOS bundle root) -> as java_info
jdk_info() {
    local home="$1"
    [[ -n "$home" ]] || return 1
    home="$(resolve_path "$home")"
    if [[ -x "$home/Contents/Home/bin/java" ]]; then home="$home/Contents/Home"; fi
    java_info "$home/bin/java"
}

ask_jdk_path() {
    local p
    while true; do
        ask "Path to a JDK folder (blank to go back)"
        [[ -z "$ANSWER" ]] && return 1
        p="$(resolve_path "$ANSWER")"
        [[ "$(basename "$p")" == java ]] && p="$(dirname "$(dirname "$p")")"
        [[ "$(basename "$p")" == bin ]] && p="$(dirname "$p")"
        if ! jdk_info "$p"; then warn "No working bin/java under $p"; continue; fi
        if (( J_MAJOR < MIN_JAVA )); then warn "That is Java $J_MAJOR; OpenXeen needs $MIN_JAVA or newer."; continue; fi
        return 0
    done
}

find_repo_jdk() {
    local d
    [[ -d "$JDK_DIR" ]] || return 1
    for d in $(ls -1r "$JDK_DIR" 2>/dev/null); do
        if jdk_info "$JDK_DIR/$d" && (( J_MAJOR >= MIN_JAVA )); then return 0; fi
    done
    return 1
}

sha256_of() {
    if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1
    else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

# Downloads Eclipse Temurin into .jdk/ in the repo, after asking. Checks the SHA-256.
download_jdk() {
    local os arch json link sum_link name archive expected actual
    command -v curl >/dev/null || { warn "curl is needed to download a JDK."; return 1; }
    case "$(uname -s)" in
        Linux)  os=linux ;;
        Darwin) os=mac ;;
        *) warn "No Temurin download for $(uname -s)."; return 1 ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64)  arch=x64 ;;
        aarch64|arm64) arch=aarch64 ;;
        *) warn "No Temurin download for $(uname -m)."; return 1 ;;
    esac

    json="$(curl -fsSL "https://api.adoptium.net/v3/assets/latest/$MIN_JAVA/hotspot?os=$os&architecture=$arch&image_type=jdk&vendor=eclipse")" \
        || { warn "Could not reach api.adoptium.net."; return 1; }
    link="$(printf '%s' "$json" | grep -o '"link" *: *"[^"]*\.tar\.gz"' | head -n 1 | sed 's/.*"\(https[^"]*\)"$/\1/')"
    sum_link="$(printf '%s' "$json" | grep -o '"checksum_link" *: *"[^"]*\.tar\.gz\.sha256\.txt"' | head -n 1 | sed 's/.*"\(https[^"]*\)"$/\1/')"
    [[ -n "$link" && -n "$sum_link" ]] || { warn "Could not find a JDK download for $os/$arch."; return 1; }
    name="$(basename "$link")"

    confirm "Download $name (about 190 MB) from adoptium.net into $JDK_DIR ?" n || return 1

    mkdir -p "$JDK_DIR"
    archive="$JDK_DIR/$name"
    echo "  Downloading..."
    curl -fL --progress-bar -o "$archive" "$link"
    expected="$(curl -fsSL "$sum_link" | cut -d' ' -f1)"
    actual="$(sha256_of "$archive")"
    if [[ -z "$expected" || "$expected" != "$actual" ]]; then
        rm -f "$archive"
        fail "The downloaded JDK failed its SHA-256 check; it has been discarded."
    fi
    echo "  Unpacking..."
    tar -xzf "$archive" -C "$JDK_DIR"
    rm -f "$archive"
    find_repo_jdk || fail "Unpacked the JDK but could not find bin/java under $JDK_DIR."
}

select_jdk() {
    local current="$1" labels=() infos=() i n path_java cur_home=""
    echo; cyan "== JDK ($MIN_JAVA or newer) =="

    if jdk_info "$current" && (( J_MAJOR >= MIN_JAVA )); then
        labels+=("Keep the current one: $J_HOME (Java $J_VERSION)"); infos+=("$J_HOME"); cur_home="$J_HOME"
    fi
    if find_repo_jdk && [[ "$J_HOME" != "$cur_home" ]]; then
        labels+=("Use the JDK already in .jdk: $J_HOME (Java $J_VERSION)"); infos+=("$J_HOME")
    fi
    path_java="$(command -v java || true)"
    if [[ -z "$path_java" ]] || ! java_info "$path_java"; then
        echo "  (no java on PATH)"
    elif (( J_MAJOR < MIN_JAVA )); then
        echo "  (java on PATH is Java $J_VERSION, too old)"
    else
        labels+=("Use the java on PATH: $J_HOME (Java $J_VERSION)"); infos+=("$J_HOME")
    fi
    labels+=("Enter the path to a JDK"); infos+=(enter)
    labels+=("Download Eclipse Temurin $MIN_JAVA into .jdk/ in this repo"); infos+=(download)

    for i in "${!labels[@]}"; do echo "  [$((i + 1))] ${labels[$i]}"; done

    n=${#labels[@]}
    while true; do
        ask "Choose 1-$n" 1
        [[ "$ANSWER" =~ ^[0-9]+$ ]] && (( ANSWER >= 1 && ANSWER <= n )) || continue
        case "${infos[$((ANSWER - 1))]}" in
            enter)    ask_jdk_path && return 0 ;;
            download) download_jdk && return 0 ;;
            *)        jdk_info "${infos[$((ANSWER - 1))]}" && return 0 ;;
        esac
    done
}

# ---------------------------------------------------------------- main

echo "OpenXeen setup. Settings are saved to openxeen.env (not tracked by git)."

select_game_dir "$(config_get OPENXEEN_MAM_DIR)"
select_jdk "$(config_get OPENXEEN_JDK)"

MAM_VALUE="$(config_path "$GAME_DIR")"
JDK_VALUE="$(config_path "$J_HOME")"
[[ "$MAM_VALUE$JDK_VALUE" == *"'"* ]] && fail "Paths containing ' are not supported."

{
    echo "# OpenXeen local settings, written by \`just setup\`. Re-run \`just setup\` to change them."
    echo "OPENXEEN_MAM_DIR='$MAM_VALUE'"
    echo "OPENXEEN_JDK='$JDK_VALUE'"
} > "$CONFIG"

echo
printf '\033[32m%s\033[0m\n' "Saved openxeen.env: game files = $MAM_VALUE, JDK = $JDK_VALUE"
echo "Building next. The first build downloads Maven into .maven/ and libraries into .m2/ (about 40 MB)."
