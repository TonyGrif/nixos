{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.archiving.archivebox;
  docker = lib.getExe pkgs.docker-client;
  container = "archivebox";

  toEnv = value:
    if lib.isBool value
    then lib.boolToString value
    else toString value;

  # A script rather than a bare ExecStart, so systemd doesn't expand % or $ in settings
  start = pkgs.writeShellScript "archivebox-start" ''
    ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg cfg.dataDir}
    exec ${lib.escapeShellArgs ([
        docker
        "run"
        "--rm"
        "--name=${container}"
        "--publish=127.0.0.1:${toString cfg.port}:5797"
        "--volume=${cfg.dataDir}:/data"
        # Chrome needs more than Docker's defaults
        "--shm-size=1g"
        "--pids-limit=2048"
      ]
      ++ lib.mapAttrsToList (name: value: "--env=${name}=${toEnv value}") cfg.settings
      ++ ["archivebox/archivebox:${cfg.version}"])}
  '';

  # Runs the ArchiveBox CLI inside the service's container
  cli = pkgs.writeShellScriptBin "archivebox" ''
    export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/docker.sock"
    tty=()
    if [ -t 0 ] && [ -t 1 ]; then tty=(--tty); fi
    exec ${docker} exec --interactive "''${tty[@]}" ${container} archivebox "$@"
  '';
in {
  options = {
    archiving.archivebox = {
      enable = lib.mkEnableOption "Enable ArchiveBox (requires rootless Docker, see virt.docker)";

      version = lib.mkOption {
        type = lib.types.str;
        default = "0.9.77";
        description = "Tag of the archivebox/archivebox Docker image to run.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5797;
        description = "Port the web UI listens on (localhost only).";
      };

      dataDir = lib.mkOption {
        type = lib.types.str;
        default = "${config.xdg.dataHome}/archivebox";
        defaultText = lib.literalExpression ''"''${config.xdg.dataHome}/archivebox"'';
        description = ''
          Directory holding the collection. Files in it end up owned by one of
          the user's subuids, since ArchiveBox refuses to run as root and root
          is what the user maps to in a rootless container.
        '';
      };

      settings = lib.mkOption {
        type = with lib.types; attrsOf (oneOf [bool int str]);
        default = {};
        example = {TIMEOUT = 120;};
        description = ''
          ArchiveBox settings, passed as environment variables. These end up in
          the Nix store, so don't put secrets here.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [cli];

    archiving.archivebox.settings = {
      # Subdomains of .localhost resolve to this machine; ArchiveBox uses them to
      # keep archived pages' scripts away from the admin UI
      BASE_URL = lib.mkDefault "http://archivebox.localhost:${toString cfg.port}";
      # Upstream's default also submits every URL to archive.org
      ARCHIVEDOTORG_ENABLED = lib.mkDefault false;
    };

    # nixpkgs dropped its archivebox package, so this runs the official image on
    # the user's rootless Docker daemon. The image is pulled on first start.
    systemd.user.services.archivebox = {
      Unit = {
        Description = "ArchiveBox web archiver";
        After = ["docker.service"];
        Wants = ["docker.service"];
      };

      Service = {
        Environment = ["DOCKER_HOST=unix://%t/docker.sock"];
        # Clear out a container left behind by a crash
        ExecStartPre = "-${docker} rm --force ${container}";
        ExecStart = "${start}";
        ExecStop = "${docker} stop --timeout=30 ${container}";
        TimeoutStopSec = 45;
        Restart = "on-failure";
        RestartSec = 10;
      };

      Install.WantedBy = ["default.target"];
    };
  };
}
