#!/bin/sh
# Copies the preset library into the app's assets. Run before `flutter run` / `flutter build`.
set -e
cd "$(dirname "$0")/.."
rm -rf assets/library
mkdir -p assets/library/recipes
cp ../library/recipes/*.json assets/library/recipes/
cp ../library/compensation.json assets/library/
echo "library: $(ls assets/library/recipes | wc -l | tr -d ' ') recipes"
