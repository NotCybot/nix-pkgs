{ mkRayCastExtension, ... }:
final: prev:

let
  rev = "8a2c73ff4315ff30c2ed1d08384dc8d35df32305";

  src =
    dir: hash:
    final.fetchFromGitHub {
      owner = "raycast";
      repo = "extensions";
      inherit rev hash;
      rootDir = "extensions/${dir}";
    };

  # attribute name = { dir in raycast/extensions; source hash }
  extensions = {
    home-assistant-vicinae-extension = src "homeassistant" "sha256-qXLjCyzF8vMNpPpg4My/0oO/26FCzfh8VMr8zMMlBnQ=";
    google-vicinae-extension = src "google-search" "sha256-XYLYRG7CRnGIiMnYosNaApvOfwfe7Dy/xdgXCmxXJyg=";
    spotify-player-vicinae-extension = src "spotify-player" "sha256-VD9IRzqYfEolIKC2XwMJWPnS8/eFHCV+CZaM+aa3HlY=";
    whois-vicinae-extension = src "whois" "sha256-zxVIQsuZge8sF6q8d+iT+hEqVyTNp+vBhvY7IXw7Z1U=";
    random-data-generator = src "random-data-generator" "sha256-RgP7XR6ktqvkwWgTaARmhnYH6E+zpUakWOdp5FfE8RA=";
    qrcode-generator = src "qrcode-generator" "sha256-fccpVRcpYruQ7mcfuiz3gurykdY48Aob52hokhTIFD8=";
    can-i-use = src "can-i-use" "sha256-8WOB7FjRVazdGH4PoE+T8FAakxlWa7ulHrYffAyPvWk=";
    lucide-icons-search = src "lucide-icons" "sha256-Hwt1v0XdOJoQlW1PxvLYGoE4dQqH6ePEWFa5EOpnN38=";
    jwt-decoder = src "jwt-decoder" "sha256-CX4hV+nedwDyELVrs8k6Ko8SXd62qub7VhvzaEVc/rY=";
    search-mdn = final.applyPatches {
      name = "search-mdn-src";
      src = src "search-mdn" "sha256-7/mNDrBRpUS/NNf9Sj3BhPiRij5k431pJXBXYYQka3I=";
      patches = [ ../patches/search-mdn.patch ];
    };
  };
in
prev.lib.mapAttrs (
  name: src:
  mkRayCastExtension {
    inherit name src;
    version = "0.1.0";
  }
) extensions
