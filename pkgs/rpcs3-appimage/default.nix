{
  lib,
  alsa-lib,
  dbus,
  e2fsprogs,
  expat,
  fetchurl,
  fontconfig,
  freetype,
  glib,
  gmp,
  libdrm,
  libGL,
  libgpg-error,
  libICE,
  libkrb5,
  libpulseaudio,
  libSM,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  makeWrapper,
  stdenv,
  stdenvNoCC,
  udev,
  vulkan-loader,
  wayland,
  zlib,
}:
stdenvNoCC.mkDerivation rec {
  pname = "rpcs3";
  version = "0.0.44-20697";

  src = fetchurl {
    url = "https://github.com/RPCS3/rpcs3-binaries-linux/releases/download/build-b42e424bfda29b12c35a9f7f704d5a4edb304e01/rpcs3-v0.0.44-20697-b42e424b_linux64.AppImage";
    sha256 = "292bd6aade490c8a3aba84e588bf9b5d272a8bf0c852e30fe4205fc85134ccdf";
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  runtimeLibraryPath = lib.makeLibraryPath [
    alsa-lib
    dbus
    e2fsprogs.out
    expat
    fontconfig
    freetype
    glib
    gmp
    libgpg-error
    libGL
    libICE
    libSM
    libdrm
    libkrb5
    libpulseaudio
    libx11
    libxcb
    libxcursor
    libxext
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    stdenv.cc.cc.lib
    udev
    vulkan-loader
    wayland
    zlib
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
}
