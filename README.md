# ssh-proxy

A lightweight Zsh plugin that adds convenient port-forwarding and SOCKS proxy options to the standard `ssh` command.

It keeps normal SSH behavior intact while providing two shortcuts:

- `--port-forward` / `-pf` for local port forwarding
- `--proxy` / `-px` for a local SOCKS proxy

## Features

- Simple local port forwarding
- Dynamic SOCKS proxy creation
- Short and long option names
- Support for both `--option value` and `--option=value`
- Passes standard SSH arguments directly to OpenSSH
- Requires no external dependencies beyond Zsh and OpenSSH

## Requirements

- [Zsh](https://www.zsh.org/)
- An OpenSSH client
- Access to an SSH server

## Installation

### Oh My Zsh

Clone the repository into the Oh My Zsh custom plugins directory:

```zsh
git clone https://github.com/frnimh/ssh-proxy \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/ssh-proxy"
```

Add `ssh-proxy` to the plugins list in `~/.zshrc`:

```zsh
plugins=(
  git
  ssh-proxy
)
```

Reload your shell:

```zsh
exec zsh
```

### Zinit

Add this line to `~/.zshrc`:

```zsh
zinit light frnimh/ssh-proxy
```

Then reload Zsh:

```zsh
exec zsh
```

### Manual installation

Clone the repository:

```zsh
git clone https://github.com/frnimh/ssh-proxy ~/.ssh-proxy
```

Source the plugin from `~/.zshrc`:

```zsh
source ~/.ssh-proxy/ssh-proxy.plugin.zsh
```

Then reload your shell:

```zsh
exec zsh
```

## Usage

### Normal SSH connection

Without a plugin-specific option, `ssh` behaves normally:

```zsh
ssh user@example.com
```

Standard SSH options continue to work:

```zsh
ssh -p 2222 -i ~/.ssh/id_ed25519 user@example.com
```

## Local port forwarding

Use `-pf` or `--port-forward` with ports in the following format:

```text
local_port:remote_port
```

Example:

```zsh
ssh --port-forward 8080:80 user@example.com
```

The equivalent OpenSSH command is:

```zsh
ssh -N -L 8080:127.0.0.1:80 user@example.com
```

You can now access the remote service locally at:

```text
http://127.0.0.1:8080
```

The equals-sign syntax is also supported:

```zsh
ssh --port-forward=8080:80 user@example.com
```

Short form:

```zsh
ssh -pf 8080:80 user@example.com
```

### Common examples

Forward a remote PostgreSQL server:

```zsh
ssh -pf 5432:5432 user@example.com
```

Connect locally using:

```text
127.0.0.1:5432
```

Forward a remote development server:

```zsh
ssh -pf 3000:3000 user@example.com
```

Open:

```text
http://127.0.0.1:3000
```

Use a custom SSH port:

```zsh
ssh -pf 8080:80 -p 2222 user@example.com
```

Use a host defined in `~/.ssh/config`:

```zsh
ssh -pf 8080:80 production
```

## SOCKS proxy

Use `-px` or `--proxy` followed by a local port:

```zsh
ssh --proxy 1080 user@example.com
```

The equivalent OpenSSH command is:

```zsh
ssh -N -D 1080 user@example.com
```

The equals-sign syntax is also supported:

```zsh
ssh --proxy=1080 user@example.com
```

Short form:

```zsh
ssh -px 1080 user@example.com
```

Configure an application to use the resulting proxy:

```text
Type: SOCKS5
Host: 127.0.0.1
Port: 1080
```

For example, test the proxy with `curl`:

```zsh
curl --proxy socks5h://127.0.0.1:1080 https://example.com
```

Using `socks5h` makes hostname resolution happen through the proxy.

## SSH configuration aliases

The plugin works well with hosts defined in `~/.ssh/config`:

```sshconfig
Host production
    HostName example.com
    User deploy
    Port 22
    IdentityFile ~/.ssh/id_ed25519
```

You can then create tunnels without repeating the connection details:

```zsh
ssh -pf 8080:80 production
```

Or start a SOCKS proxy:

```zsh
ssh -px 1080 production
```

## Stopping a tunnel

Port-forwarding and proxy modes run in the foreground without opening an interactive remote shell.

Press `Ctrl+C` to stop the connection and close the tunnel.

## How it works

The plugin defines a Zsh wrapper around `ssh`. Plugin-specific arguments are removed, translated into standard OpenSSH options, and all remaining arguments are passed to the system SSH command.

The wrapper uses `command ssh` internally, preventing it from recursively calling itself.

### Port-forwarding mode

```text
ssh -pf LOCAL:REMOTE HOST
       │      │       │
       │      │       └─ SSH server
       │      └───────── Local and remote service ports
       └──────────────── Plugin shortcut

127.0.0.1:LOCAL → SSH tunnel → remote 127.0.0.1:REMOTE
```

### Proxy mode

```text
Application → 127.0.0.1:PROXY_PORT → SSH tunnel → Internet
```

## Notes

- The remote endpoint used by port-forwarding mode is `127.0.0.1`. The target service must therefore be reachable from the SSH server on its loopback interface.
- Only one plugin mode should be used per command.
- The tunnel remains active for as long as the SSH process is running.
- Binding to a local port already in use will cause SSH to report an error.
- Ports below `1024` may require elevated privileges, depending on the operating system.
- SSH authentication and host verification behave exactly as they do with the standard `ssh` command.

## Troubleshooting

### `command not found: zinit`

Zinit is not installed. Use the manual or Oh My Zsh installation method instead.

### `Address already in use`

Another process is using the requested local port. Choose a different one:

```zsh
ssh -pf 8081:80 user@example.com
```

### The tunnel connects, but the service is unavailable

Confirm that the service is running on the SSH server and listening on the requested remote port:

```zsh
ssh user@example.com
```

Then, on the remote server:

```zsh
curl http://127.0.0.1:80
```

### SOCKS proxy requests fail

Check that:

- The SSH session is still running.
- The application is configured for SOCKS5.
- The configured host is `127.0.0.1`.
- The configured port matches the port passed to `--proxy`.
- The SSH server permits TCP forwarding.

## Repository

Source code, issues, and contributions are available on [GitHub](https://github.com/frnimh/ssh-proxy).

## Contributing

Bug reports, improvements, and pull requests are welcome. When reporting an issue, include:

- Your Zsh version
- Your OpenSSH version
- The command you ran, with sensitive host information removed
- The resulting error message
