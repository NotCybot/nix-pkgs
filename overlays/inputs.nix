{ inputs, ... }:
final: prev:

let
  inherit (prev.stdenv.hostPlatform) system;

  vicinaeExtensions = [
    "nix"
    "power-profile"
    "it-tools"
    "port-killer"
    "hypr-keybinds"
    "protondb-search"
    "jetbrains-recent-projects"
    "hyprland-monitors"
    "hypr"
    "timer"
    "npm"
  ];

  # upstream pins gcc15Stdenv; build with the default stdenv so its libstdc++ matches soulver
  vicinaeDefaultStdenv = final.vicinae.override {
    gcc15Stdenv = final.stdenv;
  };
  soulver = inputs.soulver-cpp.packages.${system}.default;
in
prev.lib.genAttrs' vicinaeExtensions (
  ext: prev.lib.nameValuePair "vicinae-${ext}" inputs.vicinae-extensions.packages.${system}.${ext}
)
// inputs.hibernation.overlays.default final prev
// inputs.corona.overlays.default final prev
// inputs.proton.overlays.default final prev
// prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
  # built against our pkgs instead of lanzaboote's own nixpkgs instance
  inherit
    ((import inputs.lanzaboote {
      inherit system;
      pkgs = prev;
      inherit (inputs.lanzaboote.inputs) rust-overlay;
      crane = inputs.lanzaboote.inputs.crane.mkLib prev;
    }).packages
    )
    lzbt
    ;

  # upstream derivation, built against our pkgs instead of its own nixpkgs instance
  openxlr = final.callPackage "${inputs.openxlr}/packaging/nix/package.nix" {
    sourceCommit = inputs.openxlr.rev or null;
    # upstream still uses the deprecated names, these evaluate to the same derivations
    pkgsCross = final.pkgsCross // {
      mingwW64 = final.pkgsCross.mingw-msvcrt-x86_64;
    };
    xorg = final.xorg // {
      inherit (final) xprop;
    };
  };
}
// {
  inherit (inputs.hyprland.packages.${system}) hyprland xdg-desktop-portal-hyprland;
  hermes-agent = inputs.hermes-agent.packages.${system}.default;

  # VS Code 1.13x dropped history.recentlyOpenedPathsList, fall back to the storage.json menu cache
  vicinae-vscode-recents =
    inputs.vicinae-extensions.packages.${system}.vscode-recents.overrideAttrs
      (old: {
        patches = (old.patches or [ ]) ++ [ ../patches/vicinae-vscode-recents.patch ];
      });

  vicinae-with-soulver = final.symlinkJoin {
    name = "${vicinaeDefaultStdenv.name}-with-soulver";
    paths = [ vicinaeDefaultStdenv ];
    nativeBuildInputs = [ final.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/*; do
        wrapProgram "$bin" \
          --prefix LD_LIBRARY_PATH : ${soulver}/lib \
          --prefix XDG_DATA_DIRS : ${soulver}/share
      done
    '';
    inherit (vicinaeDefaultStdenv) meta;
  };
}
