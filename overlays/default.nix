{inputs, ...}: {
  unstable-packages = final: _prev: {
    rpcs3Official = final.stdenvNoCC.mkDerivation rec {
      pname = "rpcs3";
      version = "0.0.44-20697";

      src = final.fetchurl {
        url = "https://github.com/RPCS3/rpcs3-binaries-linux/releases/download/build-b42e424bfda29b12c35a9f7f704d5a4edb304e01/rpcs3-v0.0.44-20697-b42e424b_linux64.AppImage";
        sha256 = "292bd6aade490c8a3aba84e588bf9b5d272a8bf0c852e30fe4205fc85134ccdf";
      };

      nativeBuildInputs = [
        final.makeWrapper
      ];

      runtimeLibraryPath = final.lib.makeLibraryPath [
        final.alsa-lib
        final.dbus
        final.e2fsprogs.out
        final.expat
        final.fontconfig
        final.freetype
        final.glib
        final.gmp
        final.libgpg-error
        final.libGL
        final.libICE
        final.libSM
        final.libdrm
        final.libkrb5
        final.libpulseaudio
        final.libx11
        final.libxcb
        final.libxcursor
        final.libxext
        final.libxi
        final.libxinerama
        final.libxkbcommon
        final.libxrandr
        final.libxrender
        final.stdenv.cc.cc.lib
        final.udev
        final.vulkan-loader
        final.wayland
        final.zlib
      ];

      dontUnpack = true;

      installPhase = ''
        runHook preInstall

        install -Dm755 $src $out/share/${pname}/${pname}.AppImage
        makeWrapper $out/share/${pname}/${pname}.AppImage $out/bin/rpcs3 \
          --prefix PATH : /run/wrappers/bin \
          --prefix LD_LIBRARY_PATH : ${runtimeLibraryPath}

        # Expose the bundled desktop entry and icons to launchers. The image
        # is DwarFS, which appimageTools can't unpack, so it extracts itself.
        $out/share/${pname}/${pname}.AppImage --appimage-extract > /dev/null
        install -Dm644 -t $out/share/applications AppDir/usr/share/applications/rpcs3.desktop
        cp -r --no-preserve=mode AppDir/usr/share/icons $out/share/icons

        runHook postInstall
      '';

      meta = {
        description = "Official RPCS3 Linux AppImage";
        homepage = "https://rpcs3.net/";
        mainProgram = "rpcs3";
      };
    };

    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
