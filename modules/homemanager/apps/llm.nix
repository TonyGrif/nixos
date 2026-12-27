{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.apps.llm;
  ollama = config.services.ollama;
  webuiPort = toString cfg.webui.port;
in {
  options = {
    apps.llm = {
      enable = lib.mkEnableOption "Enable local LLMs with Ollama";

      acceleration = lib.mkOption {
        type = lib.types.enum ["rocm" "cuda" "vulkan" "cpu"];
        default = "cpu";
        description = "GPU backend Ollama is built with (selects pkgs.ollama-<acceleration>).";
      };

      contextLength = lib.mkOption {
        type = lib.types.nullOr lib.types.ints.positive;
        default = null;
        example = 32768;
        description = ''
          Context window in tokens (OLLAMA_CONTEXT_LENGTH). null keeps Ollama's
          VRAM-based default (4096 below 24 GiB). The KV cache for the whole
          window is reserved in VRAM when a model loads.
        '';
      };

      webui = {
        enable = lib.mkEnableOption "Enable Open WebUI as a frontend for Ollama";
        port = lib.mkOption {
          type = lib.types.port;
          default = 8080;
          description = "Port Open WebUI listens on (localhost only).";
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # User service listening on 127.0.0.1:11434; models go in ~/.ollama/models
    services.ollama = {
      enable = true;
      package = pkgs."ollama-${cfg.acceleration}";
      environmentVariables = lib.optionalAttrs (cfg.contextLength != null) {
        OLLAMA_CONTEXT_LENGTH = toString cfg.contextLength;
      };
    };

    # Home Manager has no Open WebUI module; this mirrors the NixOS one as a user
    # service. State (accounts, chats, downloaded embedding models) lives in
    # ~/.local/state/open-webui
    systemd.user.services.open-webui = lib.mkIf cfg.webui.enable {
      Unit = {
        Description = "Open WebUI frontend for Ollama";
        After = ["ollama.service"];
        Wants = ["ollama.service"];
      };

      Service = {
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %S/open-webui/data %S/open-webui/static";
        ExecStart = "${lib.getExe pkgs.open-webui} serve --host 127.0.0.1 --port ${webuiPort}";
        StateDirectory = "open-webui";
        WorkingDirectory = "%S/open-webui";
        Environment = [
          "DATA_DIR=%S/open-webui/data"
          "STATIC_DIR=%S/open-webui/static"
          "HF_HOME=%S/open-webui/hf_home"
          "SENTENCE_TRANSFORMERS_HOME=%S/open-webui/transformers_home"
          "WEBUI_URL=http://localhost:${webuiPort}"
          "OLLAMA_BASE_URL=http://${ollama.host}:${toString ollama.port}"
          "SCARF_NO_ANALYTICS=True"
          "DO_NOT_TRACK=True"
          "ANONYMIZED_TELEMETRY=False"
        ];
        Restart = "on-failure";
      };

      Install.WantedBy = ["default.target"];
    };
  };
}
