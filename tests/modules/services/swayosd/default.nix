{ lib, pkgs, ... }:

lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  swayosd-settings = ./settings.nix;
  swayosd-service = ./service.nix;
  swayosd-with-deprecated-options = ./deprecated-options.nix;
}
