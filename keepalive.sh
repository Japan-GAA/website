#!/bin/bash
# Adds a keepalive step to the daily rebuild workflow so GitHub never
# disables it for 60 days of repository inactivity.
# Run from ~/website:  bash keepalive.sh
set -e

F=".github/workflows/daily-rebuild.yml"
[ -f "$F" ] || { echo "Can't find $F. Run this from ~/website."; exit 1; }

cat > "$F" <<'EOF'
# Rebuilds the site once a day so newly added training sessions appear.
# Requires repository secret CF_DEPLOY_HOOK (Cloudflare -> project -> Settings
# -> Builds -> Deploy hooks).
#
# GitHub disables scheduled workflows after 60 days with no commits, so the
# second step makes an empty commit whenever the last commit is over 45 days
# old. If the site's dates ever go stale, check the Actions tab for a
# "disabled" banner and click Enable workflow.
name: Daily rebuild

on:
  schedule:
    - cron: "0 20 * * *"   # 05:00 JST
  workflow_dispatch:        # lets anyone trigger it by hand from the Actions tab

permissions:
  contents: write

jobs:
  rebuild:
    runs-on: ubuntu-latest
    steps:
      - name: Trigger Cloudflare build
        run: curl -fsS -X POST "${{ secrets.CF_DEPLOY_HOOK }}"

      - name: Keep the schedule alive
        uses: actions/checkout@v4

      - name: Empty commit if the repo has been quiet
        run: |
          last=$(git log -1 --format=%ct)
          now=$(date +%s)
          age=$(( (now - last) / 86400 ))
          echo "Last commit was $age days ago"
          if [ "$age" -ge 45 ]; then
            git config user.name "github-actions[bot]"
            git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
            git commit --allow-empty -m "Keepalive: keep scheduled workflow enabled"
            git push
          fi
EOF

echo "Updated $F"
echo
echo "Next:"
echo "  git add $F"
echo "  git commit -m 'Keep daily rebuild alive'"
echo "  git push"
