{inputs, ...}: {
  # Packages defined in pkgs/. Only makes them available as pkgs.<name>; nothing
  # is installed unless a config lists it.
  additions = final: _prev: import ../pkgs final;

  unstable-packages = final: prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };

    # Neovim 0.13 renamed its desktop file, which the 26.11 wrapper (used by
    # home-manager) can't handle. Wrap 0.13+ with unstable's wrapper instead.
    # Can be dropped once stable ships neovim 0.13.
    wrapNeovimUnstable = unwrapped:
      if final.lib.versionAtLeast unwrapped.version "0.13"
      then final.unstable.wrapNeovimUnstable unwrapped
      else prev.wrapNeovimUnstable unwrapped;
  };
}
