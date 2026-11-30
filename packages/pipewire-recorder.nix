{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  pipewire,
  wireplumber,
  flac,
  ffmpeg-headless,
  curl,
}:

# Upstream nix/package.nix builds from `./..`; this fetches the release instead.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pipewire-recorder";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "jojowaldi";
    repo = "pipewire-recorder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-D2STjejPuLtrE2hk2thRKu79N4X61k9hpwT4FPsPZFY=";
  };

  cargoHash = "sha256-4KY7tfB8Wk/y1JEQXHeC2u1jZ9GZUgkGPmuUpTxmKFE=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  nativeCheckInputs = [
    flac
    ffmpeg-headless
    curl
  ];

  postFixup = ''
    wrapProgram $out/bin/pipewire-recorder --prefix PATH : ${
      lib.makeBinPath [
        pipewire
        wireplumber
        flac
        ffmpeg-headless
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
