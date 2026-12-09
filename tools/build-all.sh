#!/bin/sh
# Regenerate every Lean file from the data, build the library, and check that no proof uses sorry, admit or
# native_decide, then print the axioms of every headline theorem.
# Usage: sh tools/build-all.sh
set -e
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/.."
python3 -I tools/parse.py
python3 -I tools/refs.py
python3 -I tools/generate.py > /dev/null
python3 -I tools/harvest_faults.py
python3 -I tools/faults_gen.py
python3 -I tools/verify_faults.py | grep "units checked"
python3 -I tools/rules_gen.py
lake build BrLaw 2>&1 | grep -v '^trace' | tail -3
python3 -I tools/no_sorry.py
lake env lean tools/axioms.lean
echo "BUILD-ALL DONE"
