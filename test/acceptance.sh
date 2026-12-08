#!/bin/bash
# Use only the trusted upstream test fixtures from the formula's source revision.
set -euo pipefail
spe=${1:?usage: acceptance.sh /absolute/path/to/spe /path/to/pinned/checkout}
src=${2:?missing checkout}
rev=f49cda0f75f326469a940d29dc647fcbfb8533d8
test "$(git -C "$src" rev-parse HEAD)" = "$rev"
test -z "$(git -C "$src" status --porcelain --untracked-files=all)"
export PYTHONDONTWRITEBYTECODE=1
python3 "$src/tests/onboarding.py" --engine "$spe"
python3 "$src/tests/study.py" --engine "$spe"
python3 "$src/tests/command_study.py" --engine "$spe"
python3 "$src/tests/profile_diff.py" --engine "$spe"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -xzf "$src/benchmarks/evidence/automated-diagnosis-linux.tar.gz" -C "$work"
report="$work/automated-diagnosis/postgres/regression"
"$spe" analyze "$report/manifest.json" --json "$work/replay.json"
python3 - "$report/report.json" "$work/replay.json" <<'PY'
import json, sys
from pathlib import Path
expected, actual = (json.loads(Path(name).read_bytes()) for name in sys.argv[1:])
assert actual == expected and actual["verdict"] == "regression"
PY
if [[ ${SPE_TEST_COMPOSE:-0} == 1 ]]; then
  python3 "$src/tests/onboarding.py" --engine "$spe" --compose
  python3 "$src/tests/compose_study.py" --engine "$spe" --artifacts "$work/compose" ComposeIntegration.test_regression ComposeIntegration.test_control
fi
