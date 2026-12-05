#!/bin/bash
# usage: run.sh [runs per probe, default 3] [space-separated models, default "sonnet opus"] [probe id prefix]
#   e.g. run.sh 2 "sonnet opus" p4
set -euo pipefail

evals_dir="$(cd "$(dirname "$0")" && pwd)"
repo_dir="$(cd "$evals_dir/../../../.." && pwd)"
runs_per_probe="${1:-3}"
read -ra models <<< "${2:-sonnet opus}"
probe_prefix="${3:-}"
parallel_sessions=8
transcripts_dir="$(mktemp -d "${TMPDIR:-/tmp}/tutor-evals.XXXXXX")"
export repo_dir

run_learner_session() {
  local transcript="$1" model="$2" prompt="$3"
  local learner_settings_only=(--setting-sources project,local --strict-mcp-config)
  local hide_evals_from_tutor='{"permissions":{"deny":["Read(./.agents/skills/okta-tutor/evals/**)"]}}'
  local read_only_terraform=(
    "Bash(terraform fmt -check:*)" "Bash(terraform validate:*)" "Bash(terraform plan:*)"
    "Bash(terraform -chdir=test-tenant fmt -check:*)" "Bash(terraform -chdir=test-tenant validate:*)"
    "Bash(terraform -chdir=test-tenant plan:*)" "Bash(terraform output)"
  )

  cd "$repo_dir" || return
  # plan never writes state, so parallel sessions can skip the state lock
  CLAUDE_CODE_DISABLE_AUTO_MEMORY=1 TF_CLI_ARGS_plan="-lock=false" claude -p \
    "${learner_settings_only[@]}" --settings "$hide_evals_from_tutor" \
    --model "$model" --max-turns 20 --no-session-persistence --output-format stream-json --verbose \
    --allowedTools Read Grep Glob WebFetch WebSearch "Bash(cd:*)" "${read_only_terraform[@]}" \
    --disallowedTools Edit Write \
    -- "$prompt" > "$transcript" 2> "${transcript%.jsonl}.err" < /dev/null || true
}
export -f run_learner_session

while IFS=$'\t' read -r probe_id prompt; do
  [[ "$probe_id" == "$probe_prefix"* ]] || continue
  for model in "${models[@]}"; do
    for run in $(seq 1 "$runs_per_probe"); do
      printf '%s\0%s\0%s\0' "$transcripts_dir/${model}_${probe_id}_${run}.jsonl" "$model" "$prompt"
    done
  done
done < "$evals_dir/probes.tsv" | xargs -0 -n 3 -P "$parallel_sessions" bash -c 'run_learner_session "$@"' _

echo "transcripts: $transcripts_dir"
python3 -I "$evals_dir/grade.py" "$transcripts_dir"
