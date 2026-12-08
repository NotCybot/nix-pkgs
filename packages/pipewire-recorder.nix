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
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "jojowaldi";
    repo = "pipewire-recorder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Zx5mZEU0ovB33r4ZNWYVJ/G5+EkZKxQBfk6A2JIDRuA=";
  };

  cargoHash = "sha256-r7+evEfBEiFAgnmlMQbY2wkePtknwkR7v/PIkD8ukow=";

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
