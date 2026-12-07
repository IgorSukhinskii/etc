{ config, ... }:
{
  # Keeps an SSH tunnel from this Mac's 127.0.0.1:13773 to T3 Code on DEV1 (its 127.0.0.1:3773).
  # The Mac's T3 links DEV1 as a linked environment at http://127.0.0.1:13773: T3 refuses
  # plain-http links except to loopback or Tailscale addresses, so SSH carries the encryption.
  # Uses the `dev1` alias from ~/.ssh/config (host, user, key). Off the office network ssh exits
  # at once and launchd retries every ThrottleInterval seconds. After sleep the old connection is
  # dead: keepalives (5 s x 3) notice within ~15 s, then launchd restarts ssh; the link answers again once the
  # tunnel is back. Port 3773 is the Mac's own T3, hence 13773.
  launchd.agents.dev1-t3-tunnel = {
    enable = true;
    config = {
      Label = "local.dev1-t3-tunnel";
      ProgramArguments = [
        "/usr/bin/ssh"
        "-N"
        "-o"
        "BatchMode=yes"
        "-o"
        "ExitOnForwardFailure=yes"
        "-o"
        "ServerAliveInterval=5"
        "-o"
        "ServerAliveCountMax=3"
        "-o"
        "ConnectTimeout=10"
        "-L"
        "127.0.0.1:13773:127.0.0.1:3773"
        "dev1"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 10;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/dev1-t3-tunnel.log";
    };
  };
}
