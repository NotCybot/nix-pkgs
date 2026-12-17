{ inputs, ... }:
final: prev:

let
  # nix-src pins boost189 (1.91 breaks boost.url), unstable nixpkgs removed it
  detsys = inputs.determinate-nix.overlays.internal (final // { boost189 = final.boost190; }) prev;
in
{
  determinate-nix =
    (detsys.nixComponents2.overrideScope (
      _: _: {
        # unstable's meson hook builds in ./build, which collides with src/libstore/build/
        mesonComponentOverrides = _: _: { mesonBuildDir = "_build"; };
        # nix-src pins wasmtime; on unstable nixpkgs zstd-sys probes pkg-config
        wasmtime = detsys.nixDependencies2.wasmtime.overrideAttrs (o: {
          nativeBuildInputs = o.nativeBuildInputs ++ [ final.pkg-config ];
          buildInputs = (o.buildInputs or [ ]) ++ [ final.zstd ];
        });
      }
    )).nix-cli;
}
