#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PASS=0
WARN=0

ok() {
  printf "[OK] %s\n" "$1"
  PASS=$((PASS + 1))
}

warn() {
  printf "[WARN] %s\n" "$1"
  WARN=$((WARN + 1))
}

check_cmd() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    ok "$name detected: $(command -v "$name")"
    return 0
  fi
  warn "$name not found"
  return 1
}

echo "PSTS Phase 1 Environment Check"
echo "Repository: $ROOT_DIR"
echo

check_cmd flutter || true
check_cmd dart || true
check_cmd node || true
check_cmd npm || true
check_cmd npx || true
check_cmd docker || true

echo
if command -v flutter >/dev/null 2>&1; then
  echo "Flutter version:"
  flutter --version 2>/dev/null | sed -n '1,2p' || true
  echo
fi

if command -v dart >/dev/null 2>&1; then
  echo "Dart version:"
  dart --version 2>&1 || true
  echo
fi

if command -v node >/dev/null 2>&1; then
  echo "Node version: $(node --version 2>/dev/null || true)"
fi
if command -v npm >/dev/null 2>&1; then
  echo "npm version: $(npm --version 2>/dev/null || true)"
fi

echo
if [[ -d "supabase/migrations" ]]; then
  ok "Supabase migrations found in supabase/migrations"
else
  warn "supabase/migrations folder missing"
fi

echo
echo "Summary: $PASS passed, $WARN warnings"

echo
cat <<'NEXT_STEPS'
Recommended next steps for Phase 1:
1) Start Docker if not already running.
2) Authenticate Supabase CLI:
  npx --yes supabase@latest login
3) Link to your Supabase project:
  npx --yes supabase@latest link --project-ref <your-project-ref>
4) Apply migrations:
  npx --yes supabase@latest db push
5) In Supabase SQL editor, run bootstrap_headmistress() once.
NEXT_STEPS
