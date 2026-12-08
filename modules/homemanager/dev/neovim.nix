{
  outputs,
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.textEditors.nvim;
in {
  options = {
    textEditors.nvim = {
      enable = lib.mkEnableOption "Enable neovim";
      pluginRequirements = lib.mkEnableOption "Enable plugin requirements";
      lspRequirements = lib.mkEnableOption "Enable LSP requirements";
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs = {
      overlays = [
        outputs.overlays.unstable-packages
      ];
    };

    programs.neovim = {
      enable = true;
      sideloadInitLua = true;
      withRuby = false;
      withPython3 = false;
      package = pkgs.unstable.neovim-unwrapped;
      plugins = lib.optionals (cfg.pluginRequirements) [
        (pkgs.unstable.vimPlugins.nvim-treesitter.withPlugins (p:
          with p; [
            lua
            luadoc
            latex
            markdown
            python
            toml
            yaml
            typst
            bash
          ]))
      ];
    };

    fonts.enable = lib.mkIf (cfg.pluginRequirements) true;

    home.packages = with pkgs;
      [
        git
      ]
      ++ lib.optionals (cfg.pluginRequirements) [
        gcc
        ripgrep
        fd
        tree-sitter
      ]
      ++ lib.optionals (cfg.lspRequirements) [
        lua-language-server
        nixd
        texlab
        pyright
        tinymist
        bash-language-server
      ];
  };
}
