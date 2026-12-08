# OpenXeen task runner (https://github.com/casey/just)
# Requires a JDK (17+ recommended) and Maven on the PATH.

set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

# Directory holding the original Might and Magic .CC files.
dir := "mam_files"

# List the available recipes.
default:
    @just --list

# Compile and package the jar (skips tests).
build:
    mvn -B -DskipTests package

# Run the unit tests.
test:
    mvn -B test

# Remove build output.
clean:
    mvn -B clean

# Run a game: game is one of mm3, mm4, mm5, wox. Extra args go to OpenXeen (e.g. --scale 3 --debug).
run game="mm4" *args="": build
    mvn -B -q exec:java "-Dexec.args=-{{game}} -dir {{dir}} {{args}}"

# M&M III, Isles of Terra.
mm3 *args="": (run "mm3" args)

# M&M IV, Clouds of Xeen.
mm4 *args="": (run "mm4" args)

# M&M V, Darkside of Xeen.
mm5 *args="": (run "mm5" args)

# Show OpenXeen's command line options.
usage: build
    mvn -B -q exec:java

# Check dependencies for newer versions.
outdated:
    mvn -B versions:display-dependency-updates
