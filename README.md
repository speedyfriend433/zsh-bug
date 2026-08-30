# zsh: Arbitrary Command Execution in Privileged Login Shell via .zlogout

## How it works

zsh configuration file `/etc/zshrc` automatically sources `/etc/zshrc_Apple_Terminal` for any interactive zsh session where the environment variable `TERM_PROGRAM` equals `Apple_Terminal`. This is the default value set by Terminal.app for every user session.

In `/etc/zshrc_Apple_Terminal`, the session restoration mechanism constructs a file path directly from the user controlled environment variable `TERM_SESSION_ID` without any sanitization or format validation:

```
SHELL_SESSION_DIR="${ZDOTDIR:-$HOME}/.zsh_sessions"
SHELL_SESSION_FILE="$SHELL_SESSION_DIR/$TERM_SESSION_ID.session"

if [ -r "$SHELL_SESSION_FILE" ]; then
    . "$SHELL_SESSION_FILE"
    /bin/rm "$SHELL_SESSION_FILE"
fi
```

`TERM_SESSION_ID` is expected to be a UUID set by Terminal.app.
But the code has no validation against this assumption.

An attacker can set `TERM_SESSION_ID` to a path traversal string as `../../../tmp/evil`, which causes the session directory base (`$HOME/.zsh_sessions/`) to be escaped and an arbitrary attacker controlled file to be sourced as shell code during zsh startup.

The traversal depth of three `../` segments is sufficient for all standard macOS home directory (`/Users/<name>` & `/var/root`):

```
$HOME/.zsh_sessions/../../../tmp/evil.session
  → /tmp/evil.session
```

Because `/usr/bin/su` preserves `TERM_PROGRAM` & `TERM_SESSION_ID` from the calling environment by default without `-l`, this mechanism can be leveraged to cause the payload to execute in a privileged shell.

## Patched in macOS Tahoe 26.4 as no CVE addressed
