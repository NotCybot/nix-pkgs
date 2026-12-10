{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  npmHooks,
  nodejs,
  cargo-tauri,
  jq,
  moreutils,
  pkg-config,
  wrapGAppsHook3,
  dbus,
  glib-networking,
  libayatana-appindicator,
  libgit2,
  libsoup_3,
  libxcb,
  libxkbcommon,
  openssl,
  udev,
  webkitgtk_4_1,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opendeck";
  version = "2.14.3";

  src = fetchFromGitHub {
    owner = "nekename";
    repo = "OpenDeck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yOfVDbIcfv1NOXpD7Vw4FjkNojRtWWdRM62Cr5XAFRg=";
  };

  # upstream only ships deno.lock, see scripts/opendeck-lock.sh
  postPatch = ''
    cp ${./opendeck-package-lock.json} package-lock.json
    jq '.build.beforeBuildCommand = "npm run build" | .bundle.createUpdaterArtifacts = false' \
      src-tauri/tauri.conf.json | sponge src-tauri/tauri.conf.json
    # build.rs builds bundled plugins with deno, starterpack below replaces that
    mkdir no-plugins
    substituteInPlace src-tauri/build.rs --replace-fail 'fs::read_dir("../plugins")?' 'fs::read_dir("../no-plugins")?'
    # plugins linked from the read-only store are already executable
    substituteInPlace src-tauri/src/plugins/mod.rs --replace-fail \
      'fs::set_permissions(path.join(&code_path), fs::Permissions::from_mode(0o755))?;' \
      'let _ = fs::set_permissions(path.join(&code_path), fs::Permissions::from_mode(0o755));'
    # and their icons resolve into the store, outside the config dir the webserver allows
    substituteInPlace src-tauri/src/plugins/webserver.rs --replace-fail \
      '.is_ok_and(|p| p.starts_with(&prefix))' \
      '.is_ok_and(|p| p.starts_with(&prefix) || p.starts_with("${builtins.storeDir}"))'
  '';

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src postPatch;
    nativeBuildInputs = [
      jq
      moreutils
    ];
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    hash = "sha256-W/bFKhLdDLWFQql5Bd93xlEgKEONUiYWnkMxwxIoGuA=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoHash = "sha256-6noBhzE7CQli5lQoUYMuL0i4SeQHM8O9aBaYDCZ59ic=";

  nativeBuildInputs = [
    cargo-tauri.hook
    jq
    moreutils
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    dbus
    glib-networking
    libayatana-appindicator
    libgit2
    libsoup_3
    openssl
    udev
    webkitgtk_4_1
  ];

  preBuild = ''
    mkdir -p src-tauri/target/plugins
    cp -r ${finalAttrs.passthru.starterpack}/share/opendeck/plugins/* src-tauri/target/plugins/
    chmod -R u+w src-tauri/target/plugins
  '';

  postInstall = ''
    install -Dm644 src-tauri/bundle/40-streamdeck.rules -t $out/lib/udev/rules.d
  '';

  preFixup = ''
    # Node.js plugins need node on PATH
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --suffix PATH : ${lib.makeBinPath [ nodejs ]}
    )
  '';

  passthru.starterpack = rustPlatform.buildRustPackage {
    pname = "opendeck-starterpack";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/plugins/com.amansprojects.starterpack.sdPlugin";
    cargoHash = "sha256-maCwWfZzsko2t4BtwJJiIBqK4lZYuUZgz4MR7YvWAy4=";

    nativeBuildInputs = [ pkg-config ];
    buildInputs = [
      libxkbcommon
      libxcb
    ];

    # layout of upstream build.ts
    postInstall = ''
      dir=$out/share/opendeck/plugins/com.amansprojects.starterpack.sdPlugin
      mkdir -p $dir/x86_64-unknown-linux-gnu
      cp -r assets/. $dir/
      mv $out/bin $dir/x86_64-unknown-linux-gnu/bin
    '';

    meta.platforms = [ "x86_64-linux" ];
  };

  meta = {
    description = "Stream Deck software with support for original Elgato Stream Deck plugins";
    homepage = "https://github.com/nekename/OpenDeck";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "opendeck";
  };
})
