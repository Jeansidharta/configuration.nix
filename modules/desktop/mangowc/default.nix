{ inputs, pkgs, ... }:
{
  imports = [ inputs.mangowm.nixosModules.mango ];
  nixpkgs.overlays = [ inputs.mangowm.overlays.default ];

  home-manager.users.sidharta.imports = [
    inputs.mangowm.hmModules.mango
    ./home-manager.nix
  ];
  programs.mango.enable = true;

  services.greetd = {
    settings = rec {
      initial_session =
        let
          systemctl = "${pkgs.systemd}/bin/systemctl";
          startup = pkgs.writeScript "startup" ''
            ${systemctl} --user import-environment PATH
            exec ${pkgs.mango}/bin/mango
          '';
        in
        {
          user = "sidharta";
          command = startup;
        };
      default_session = initial_session;
    };
    enable = true;
  };

  # environment.systemPackages = with pkgs; [
  #   xwayland-satellite
  # ];
}
