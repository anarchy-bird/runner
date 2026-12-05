#!/bin/sh
set -eu

: "${FORGEJO_URL:?FORGEJO_URL is not set}"

CONFIG=/home/node/runner-config.yml
LABEL="deploy:host"
RUNNER_NAME="${RUNNER_NAME:-cloady}"

mkdir -p /tmp/work
cd /home/node

cat > "$CONFIG" <<EOF
log:
  level: info
runner:
  capacity: 1
  timeout: 15m
  labels:
    - ${LABEL}
host:
  workdir_parent: /tmp/work
EOF

if [ -n "${RUNNER_UUID:-}" ] && [ -n "${RUNNER_TOKEN:-}" ]; then
  cat >> "$CONFIG" <<EOF
server:
  connections:
    forgejo:
      url: "${FORGEJO_URL}"
      uuid: "${RUNNER_UUID}"
      token: "${RUNNER_TOKEN}"
EOF
elif [ -n "${REGISTRATION_TOKEN:-}" ]; then
  forgejo-runner register --no-interactive -c "$CONFIG" \
    --instance "$FORGEJO_URL" --token "$REGISTRATION_TOKEN" \
    --name "$RUNNER_NAME" --labels "$LABEL"
else
  echo "Set RUNNER_UUID + RUNNER_TOKEN, or REGISTRATION_TOKEN" >&2
  exit 1
fi

unset RUNNER_UUID RUNNER_TOKEN REGISTRATION_TOKEN
exec forgejo-runner daemon -c "$CONFIG"
