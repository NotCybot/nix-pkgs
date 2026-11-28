{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  pipewire,
  wireplumber,
  flac,
  curl,
}:

# Upstream nix/package.nix builds from `./..`; this fetches the release instead.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pipewire-recorder";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "jojowaldi";
    repo = "pipewire-recorder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-47Lpg6fT2oYr7exwLY25VQTs+Fb8d/ovGKGDZXiNICk=";
  };

  cargoHash = "sha256-zymiH6TAveMzAuZr5ple+WURoi7ttw7kbAFvIBKqtGc=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  nativeCheckInputs = [ flac ];

  postFixup = ''
    wrapProgram $out/bin/pipewire-recorder --prefix PATH : ${
      lib.makeBinPath [
        pipewire
        wireplumber
        flac
        curl
      ]
    }
  '';

  meta = {
    description = "Background PipeWire stream recorder with MPRIS metadata, cover art, completeness validation, and deduplication";
    homepage = "https://github.com/jojowaldi/pipewire-recorder";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "pipewire-recorder";
  };
})
