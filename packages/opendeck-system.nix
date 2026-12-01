{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opendeck-system";
  version = "1.0.0-unstable-2026-10-21";

  src = fetchFromGitHub {
    owner = "OpenActionPlugins";
    repo = "system";
    rev = "4dd01da08b22e4af57740fd716d3e122c596ef01";
    hash = "sha256-nincGd8zOzNDU0WZStH7hGy/7aOnshqGrMV3YkWOP8E=";
  };

  cargoHash = "sha256-69voLj1bzT41TfC92H5wHICbfp1yid/SzJfOmQY6r+k=";

  postInstall = ''
    dir=$out/share/opendeck/plugins/me.amankhanna.oasystem.sdPlugin
    mkdir -p $dir
    cp -r assets/. $dir/
    mv $out/bin/oasystem $dir/oasystem-x86_64-unknown-linux-gnu
    rmdir $out/bin
  '';

  meta = {
    description = "OpenDeck plugin for displaying system information";
    homepage = "https://github.com/OpenActionPlugins/system";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
  };
})
