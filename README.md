# cac-proxy

**A minimal Claude Code launcher** that does three things and only three things:

1. Launches under a separate command (`cacp`) so your existing `claude` command is untouched.
2. Uses an isolated `CLAUDE_CONFIG_DIR` (`~/.cac-proxy/.claude/`), separate from `~/.claude`.
3. Forces all traffic through a configured HTTP proxy, and unsets `ANTHROPIC_BASE_URL` / `ANTHROPIC_AUTH_TOKEN` / `ANTHROPIC_API_KEY` so relay env vars from your shell never leak in.

No fingerprint spoofing, no telemetry blocking, no version management, no multi-environment, no Docker. About 250 lines of bash. Inspired by [cac](https://github.com/nmhjklnm/cac), reduced to the proxy use case.

## Install

```bash
git clone <this-repo> cac-proxy
cd cac-proxy
./install.sh
```

Installs `cacp` to `~/.local/bin/cacp`. Override with `CACP_INSTALL_DIR=/some/path ./install.sh`.

Make sure `~/.local/bin` is on your `PATH`.

## Quick start

```bash
cacp init                                  # prompts for HTTP proxy URL
cacp                                       # launch Claude Code (first run: /login)
```

That's it. From now on:

- `cacp` → Claude Code through your proxy, in an isolated config dir
- `claude` → unchanged; your existing relay setup (`ANTHROPIC_BASE_URL` etc.) still works

## Config

`~/.cac-proxy/config`:

```
proxy=http://user:pass@127.0.0.1:7890
claude_bin=/usr/local/bin/claude
```

| key          | required | meaning                                                  |
|--------------|----------|----------------------------------------------------------|
| `proxy`      | yes      | HTTP/HTTPS proxy URL, optionally with basic auth          |
| `claude_bin` | no       | Explicit path to the real `claude` binary; if absent, cacp resolves `claude` from `$PATH` (skipping itself) |

File permissions are forced to `600` because the proxy URL may contain credentials.

If your proxy username/password contains `@`, `:`, or `/`, URL-encode them (e.g. `@` → `%40`).

## Commands

| command                       | what it does                                                       |
|-------------------------------|---------------------------------------------------------------------|
| `cacp`                        | Launch Claude Code (default action)                                 |
| `cacp <args>`                 | Pass `<args>` to `claude` (unless they match a cacp subcommand)     |
| `cacp init`                   | First-time setup wizard                                             |
| `cacp set proxy <url>`        | Update the configured proxy                                         |
| `cacp set claude-bin <path>`  | Override path to the real `claude` binary                           |
| `cacp check`                  | Diagnose config, proxy reachability, and claude resolution          |
| `cacp config`                 | Print config file path and contents                                 |
| `cacp help` / `-h`            | Help                                                                 |
| `cacp version` / `-v`         | Version                                                              |

## What happens on launch

1. Verifies `~/.cac-proxy/config` exists and contains a `proxy=` value.
2. TCP-probes the proxy `host:port` (3-second timeout when `timeout` is available). If it fails, refuses to start — no fallback to direct.
3. Resolves the real `claude` binary (from config or `$PATH`, never itself).
4. Exports `CLAUDE_CONFIG_DIR=~/.cac-proxy/.claude/`.
5. Unsets `ANTHROPIC_BASE_URL` / `ANTHROPIC_AUTH_TOKEN` / `ANTHROPIC_API_KEY` — only inside the `cacp` process; your shell stays unchanged.
6. Exports `HTTPS_PROXY` / `HTTP_PROXY` / `ALL_PROXY` / `NO_PROXY`.
7. `exec`s `claude` with all your arguments passed through.

## Coexistence with system `claude`

`cacp` never modifies the `claude` command or the `~/.claude` directory. The two have separate config directories, separate OAuth tokens, separate session histories, separate `CLAUDE.md` memories. You can use both in the same terminal session — the env-var sanitization happens inside the `cacp` process only and never leaks back to your shell.

If you have another wrapper named `claude` on your `PATH` (e.g. `cac`), set the real binary explicitly:

```bash
cacp set claude-bin /path/to/real/claude
```

## What this intentionally does *not* do

- **No fingerprint spoofing.** Your real UUID, hostname, MAC are visible to Claude Code. This is by design: in the upstream `cac` project, spoofed-but-consistent identity is the main "this user is using a wrapper" signal. cac-proxy doesn't pretend to be a different machine, so there is no such signal.
- **No telemetry blocking.** Claude Code's telemetry pings go through the proxy normally.
- **No version pinning.** Whichever `claude` is on your `PATH` (or in `claude_bin`) is what runs.
- **No fail-closed relay.** If the proxy dies mid-session, `HTTPS_PROXY` is still set, so Node refuses the connection rather than falling back to direct — you won't leak IP, you'll just get connection errors and need to retry. cac's local relay adds heartbeat/auto-recovery on top of that; cac-proxy does not.
- **No multi-environment switching.** One proxy, one config. If you need profiles, extend later.

## Uninstall

```bash
./uninstall.sh           # remove ~/.local/bin/cacp
rm -rf ~/.cac-proxy      # also remove config and isolated .claude data (optional)
```

## License

MIT. See [LICENSE](./LICENSE).
