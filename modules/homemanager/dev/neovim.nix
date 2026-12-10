{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.dev.neovim;
in {
  options = {
    dev.neovim = {
      enable = lib.mkEnableOption "Enable neovim";
      pluginRequirements = lib.mkEnableOption "Enable plugin requirements";
      lspRequirements = lib.mkEnableOption "Enable LSP requirements";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      sideloadInitLua = true;
      withRuby = false;
      withPython3 = false;
      package = pkgs.unstable.neovim-unwrapped;
      plugins = lib.optionals (cfg.pluginRequirements) [
        (pkgs.unstable.vimPlugins.nvim-treesitter.withPlugins (p:
          with p; [
            # Latex
            latex
            bibtex
            # Lua
            lua
            luadoc
            # Markdown
            markdown
            # Nix
            nix
            # Python
            python
            # Typst
            typst
          ]))
      ];
    };

    dev.fonts.enable = lib.mkIf (cfg.pluginRequirements) true;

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
        # Latex
        texlab
        ltex-ls-plus
        # Lua
        lua-language-server
        # Markdown
        marksman
        markdown-oxide
        harper
        # Nix
        nixd
        # Python
        ruff
        ty
        # Typst
        tinymist
      ];
  };
}
