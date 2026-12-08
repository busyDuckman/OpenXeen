# OpenXeen task runner (https://github.com/casey/just)
#
# First time: `just setup`. It finds the game files, picks a JDK and writes openxeen.env.
# Everything a build downloads stays in this folder: Maven in .maven/, libraries in .m2/
# (and the JDK in .jdk/, if setup was asked to download one).

set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command"]
set dotenv-load
set dotenv-filename := "openxeen.env"

config := justfile_directory() / "openxeen.env"
mam_dir := env("OPENXEEN_MAM_DIR", "mam_files")

export JAVA_HOME := env("OPENXEEN_JDK", env("JAVA_HOME", ""))
export MAVEN_USER_HOME := justfile_directory() / ".maven"

# The -D option is quoted: unquoted, PowerShell splits it at the first dot.
mvn := (if os_family() == "windows" { ".\\mvnw.cmd" } else { "./mvnw" }) + ' -B "-Dmaven.repo.local=.m2"'

# List the available recipes.
default:
    @just --list

# First-time setup: find the game files, choose a JDK, then build.
[windows]
setup:
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File scripts/setup.ps1
    & "{{just_executable()}}" build

# First-time setup: find the game files, choose a JDK, then build.
[unix]
setup:
    bash scripts/setup.sh
    "{{just_executable()}}" build

# Show the current settings from openxeen.env.
config: _configured
    @echo "Game files: {{mam_dir}}"
    @echo "JDK:        {{JAVA_HOME}}"

# Compile and package the jar (skips tests).
build: _configured
    {{mvn}} -DskipTests package

# Run the unit tests.
test: _configured
    {{mvn}} test

# Remove build output.
clean: _configured
    {{mvn}} clean

# Run a game: game is one of mm3, mm4, mm5, wox. Extra args go to OpenXeen (e.g. --scale 3 --debug).
run game="mm4" *args="": build
    {{mvn}} -q exec:java "-Dexec.args=-{{game}} -dir '{{mam_dir}}' {{args}}"

# M&M III, Isles of Terra.
mm3 *args="": (run "mm3" args)

# M&M IV, Clouds of Xeen.
mm4 *args="": (run "mm4" args)

# M&M V, Darkside of Xeen.
mm5 *args="": (run "mm5" args)

# Show OpenXeen's command line options.
usage: build
    {{mvn}} -q exec:java

# Check dependencies for newer versions.
outdated: _configured
    {{mvn}} versions:display-dependency-updates

[private]
_configured:
    @{{ if path_exists(config) == "true" { "exit 0" } else { error("openxeen.env not found: run `just setup` first.") } }}
