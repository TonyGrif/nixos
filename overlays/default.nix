{inputs, ...}: {
  # Packages defined in pkgs/. Only makes them available as pkgs.<name>; nothing
  # is installed unless a config lists it.
  additions = final: _prev: import ../pkgs final;

  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
