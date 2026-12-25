{
  description = "NixOS configuration with qylock";

  inputs = {
    # Укажите вашу ветку NixOS (например, nixos-24.11 или nixos-unstable)
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    
    # Подключаем репозиторий qylock
    qylock = {
      url = "github:Darkkal44/qylock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, qylock, ... }: {
    # Замените "nixos" на имя вашего хоста (проверить можно командой hostname)
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        qylock.nixosModules.default
      ];
    };
  };
}
