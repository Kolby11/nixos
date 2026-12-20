{ lib, fetchFromGitHub, hyprlandPlugins, hyprland, wayland-scanner }:

hyprlandPlugins.mkHyprlandPlugin {
  pluginName = "hyprglass";
  version = "1.3.0";
  inherit hyprland;

  # Pin the compatibility branch for Hyprland 0.57 (hyprglass v1.3.0, the
  # commit upstream's hyprpm.toml pairs with Hyprland 0.57.2), rather than main.
  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "11c0dd6a3f8ce7ecfb22471a67931244b24ce367";
    hash = "sha256-io8Tm/A4i+tY7ayospLF2LNRbu+k1BP/E/YE76xaXEs=";
  };

  # Contour layers rebuild their glass outline at most every 33 ms, so the
  # glass trails a MESH card that resizes or animates at display rate.
  postPatch = ''
    substituteInPlace src/Contour.hpp \
      --replace-fail "MIN_REBUILD_INTERVAL{33}" "MIN_REBUILD_INTERVAL{8}"
  '';

  nativeBuildInputs = [ wayland-scanner ];
  enableParallelBuilding = true;
  makeFlags = [ "HYPRGLASS_VERSION=1.3.0" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 hyprglass.so $out/lib/hyprglass.so
    runHook postInstall
  '';

  meta = {
    description = "Liquid Glass inspired plugin for Hyprland";
    homepage = "https://github.com/hyprnux/hyprglass";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
}
