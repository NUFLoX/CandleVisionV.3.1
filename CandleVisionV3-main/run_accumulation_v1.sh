#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

python3 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip
python -m pip install -r requirements.txt

[[ -f .env ]] || cp .env.example .env

export DASHBOARD_API_URL="${DASHBOARD_API_URL:-http://127.0.0.1:8000}"
export DASHBOARD_INGEST_TOKEN="${DASHBOARD_INGEST_TOKEN:-}"
export SIGNALS_ONLY="${SIGNALS_ONLY:-true}"
export RUN_TRADE_EXECUTOR="${RUN_TRADE_EXECUTOR:-true}"
export TRADE_EXECUTOR_MODE="${TRADE_EXECUTOR_MODE:-paper}"
export EXECUTOR_MANAGEMENT_POLICY="${EXECUTOR_MANAGEMENT_POLICY:-trailing_40pct_giveback_after_1r}"
export EXECUTOR_PROTECT_AFTER_1R="${EXECUTOR_PROTECT_AFTER_1R:-true}"
export EXECUTOR_MIN_PROTECTED_R_AFTER_1R="${EXECUTOR_MIN_PROTECTED_R_AFTER_1R:-0.25}"
export TRADING_ENABLED="${TRADING_ENABLED:-false}"
export EXECUTOR_DEBUG_LOGGING="${EXECUTOR_DEBUG_LOGGING:-false}"
export RUN_OUTCOME_TRACKER="${RUN_OUTCOME_TRACKER:-false}"
export OUTCOME_TRACKER_INTERVAL_MINUTES="${OUTCOME_TRACKER_INTERVAL_MINUTES:-10}"
export PYTHONPATH="$(pwd)"

echo "DASHBOARD_API_URL=$DASHBOARD_API_URL"
echo "SIGNALS_ONLY=$SIGNALS_ONLY"
echo "RUN_TRADE_EXECUTOR=$RUN_TRADE_EXECUTOR"
echo "TRADE_EXECUTOR_MODE=$TRADE_EXECUTOR_MODE"
echo "TRADING_ENABLED=$TRADING_ENABLED"
echo "EXECUTOR_DEBUG_LOGGING=$EXECUTOR_DEBUG_LOGGING"
echo "RUN_OUTCOME_TRACKER=$RUN_OUTCOME_TRACKER"
if [[ "$RUN_OUTCOME_TRACKER" == "true" ]]; then
  python tools/outcome_tracker.py --db data/signals.db --loop --interval-minutes "$OUTCOME_TRACKER_INTERVAL_MINUTES" &
fi

python orderflow_accum_main.py

