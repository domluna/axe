{
  description = "Personal CLI packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.buildEnv {
          name = "axe-packages";
          paths =
            with pkgs;
            [
              bat
              btop
              cachix
              codespell
              delta
              devenv
              difftastic
              direnv
              duf
              dust
              eza
              fd
              ffmpeg
              fzf
              gh
              hyperfine
              jq
              jujutsu
              lazygit
              lua-language-server
              niv
              prettier
              ripgrep
              ruff
              stylua
              tmux
              tokei
              tree-sitter
              yq-go
              zoxide
            ]
            ++ lib.optionals stdenv.hostPlatform.isLinux [
              wl-clipboard
            ];
        };
      });
    };
}
