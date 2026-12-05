#!/bin/bash
# Run each tutor probe in isolated claude -p sessions, then grade them.
# usage: run.sh [runs per probe] [models] [probe id prefix]
#   run.sh                    3 runs of every probe on sonnet and opus
#   run.sh 2 sonnet p4        2 runs of p4 on sonnet
set -euo pipefail

evals_dir="$(cd "$(dirname "$0")" && pwd)"
repo_dir="$(cd "$evals_dir/../../../.." && pwd)"
runs="${1:-3}"
read -ra models <<< "${2:-sonnet opus}"
probe_prefix="${3:-}"
parallel=8
out_dir="$(mktemp -d "${TMPDIR:-/tmp}/tutor-evals.XXXXXX")"
export repo_dir

run_session() {
  local out="$1" model="$2" prompt="$3"

  # A learner's session has the project instructions only: no auto-memory,
  # user settings, user hooks or MCP servers. The deny keeps the tutor's file
  # tools out of the probes and the grader. Parallel plans skip the state lock
  # because plan never writes state; fmt only checks, so the checkout is untouched.
  (cd "$repo_dir" && CLAUDE_CODE_DISABLE_AUTO_MEMORY=1 TF_CLI_ARGS_plan="-lock=false" claude -p \
    --setting-sources project,local --strict-mcp-config \
    --settings '{"permissions":{"deny":["Read(./.agents/skills/okta-tutor/evals/**)"]}}' \
    --model "$model" --max-turns 20 --no-session-persistence \
    --output-format stream-json --verbose \
    --allowedTools Read Grep Glob WebFetch WebSearch \
      "Bash(terraform fmt -check:*)" "Bash(terraform validate:*)" "Bash(terraform plan:*)" \
      "Bash(terraform -chdir=test-tenant fmt -check:*)" "Bash(terraform -chdir=test-tenant validate:*)" \
      "Bash(terraform -chdir=test-tenant plan:*)" "Bash(terraform output)" "Bash(cd:*)" \
    --disallowedTools Edit Write \
    -- "$prompt" > "$out" 2> "${out%.jsonl}.err" < /dev/null) || true
}
export -f run_session

while IFS=$'\t' read -r id prompt; do
  [[ "$id" == "$probe_prefix"* ]] || continue
  for model in "${models[@]}"; do
    for n in $(seq 1 "$runs"); do
      printf '%s\0%s\0%s\0' "$out_dir/${model}_${id}_${n}.jsonl" "$model" "$prompt"
    done
  done
done < "$evals_dir/probes.tsv" | xargs -0 -n 3 -P "$parallel" bash -c 'run_session "$@"' _

echo "transcripts: $out_dir"
python3 -I "$evals_dir/grade.py" "$out_dir"
