# cloudflare tunnel, managed from the dashboard (routes live there, not here).
# the token stays out of the store: /etc/cloudflared/<hostname>.token, root 600.
{ config, pkgs, ... }:

{
  systemd.services.cloudflared = {
    description = "Cloudflare Tunnel";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
      LoadCredential = "token:/etc/cloudflared/${config.networking.hostName}.token";
      DynamicUser = true;
      Restart = "always";
      RestartSec = 5;
    };
  };
}
