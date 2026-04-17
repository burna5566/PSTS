#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "PSTS Phase 1 Setup"
echo "Repository: $ROOT_DIR"
echo

if [[ ! -f ".env.example" ]]; then
  echo "[ERROR] .env.example not found."
  exit 1
fi

if [[ ! -f ".env" ]]; then
  cp .env.example .env
  echo "[OK] Created .env from .env.example"
else
  echo "[OK] .env already exists"
fi

echo
./scripts/phase1_env_check.sh

echo
cat <<'NEXT_STEPS'
Next steps:
1) Authenticate Supabase CLI:
   npx --yes supabase@latest login
2) Link project:
   npx --yes supabase@latest link --project-ref <your-project-ref>
3) Push migrations:
   npx --yes supabase@latest db push
NEXT_STEPS
