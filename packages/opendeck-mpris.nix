{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  dbus,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opendeck-mpris";
  version = "1.4.0-unstable-2026-10-21";

  src = fetchFromGitHub {
    owner = "OpenActionPlugins";
    repo = "mpris";
    rev = "c601cbd04ee668ebc7d90961d4ef8c5d66c46fdf";
    hash = "sha256-wlI0tl2DMHd1UrpnmgtlhSPFnh1tpW/Xk7mA6fq+v7o=";
  };

  cargoHash = "sha256-yHnRFWNbxX9dOJP6t8mJtSHfuYl3BLjCDr/KQXAgodk=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    dbus
    openssl
  ];

  postInstall = ''
    dir=$out/share/opendeck/plugins/me.amankhanna.oampris.sdPlugin
    mkdir -p $dir
    cp -r assets/. $dir/
    mv $out/bin/oampris $dir/oampris-x86_64-unknown-linux-gnu
    rmdir $out/bin
  '';

  meta = {
    description = "OpenDeck plugin for controlling MPRIS media players";
    homepage = "https://github.com/OpenActionPlugins/mpris";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
  };
})
