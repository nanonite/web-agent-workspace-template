#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: $0 /path/to/website-repo" >&2
  exit 2
fi

TARGET="$1"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ ! -d "$TARGET" ]; then
  echo "target does not exist: $TARGET" >&2
  exit 1
fi

mkdir -p "$TARGET/open-design/skills"

for file in \
  Dockerfile.template \
  docker-compose.yml \
  verdaccio-config.yaml \
  .npmrc \
  lock-npmjs.sh \
  unlock-npmjs.sh \
  unlock-and-inspect.sh \
  tmux-boot.sh \
  AGENTS.md \
  WORKFLOW.md \
  PREFLIGHT.md; do
  if [ -e "$SOURCE_DIR/$file" ]; then
    install -m 0644 "$SOURCE_DIR/$file" "$TARGET/$file"
  fi
done

chmod +x \
  "$TARGET/lock-npmjs.sh" \
  "$TARGET/unlock-npmjs.sh" \
  "$TARGET/unlock-and-inspect.sh" \
  "$TARGET/tmux-boot.sh" 2>/dev/null || true

rsync -a --delete "$SOURCE_DIR/open-design/skills/" "$TARGET/open-design/skills/"

echo "Synced web-agent workspace template into $TARGET"
echo "Review with: git -C $TARGET diff --stat"
