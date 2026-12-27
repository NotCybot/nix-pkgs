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
        # cargo >= 1.100 puts build script output in build/<pkg>/<hash>/out
        wasmtime = detsys.nixDependencies2.wasmtime.overrideAttrs (o: {
          postInstall =
            builtins.replaceStrings [ "wasmtime-c-api-impl-*/out" ] [ "wasmtime-c-api-impl/*/out" ]
              o.postInstall;
        });
      }
    )).nix-cli;
}
