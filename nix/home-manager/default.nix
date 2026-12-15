{ ... }:
{
  imports = [
    ./packages.nix
    ./aliases.nix
    ./git.nix
    ./nixvim
    ./zsh.nix
    ./oh-my-posh.nix
    ./wezterm.nix
    ./mise.nix
    ./hammerspoon.nix
    ./direnv.nix
    ./lazygit.nix
    ./claude.nix
    ./codex
    ./grok
    ./antigravity.nix
    ./zed.nix
    ./skills
    ./herdr.nix
    ./t3code.nix
    ./instructions.nix
    ./gtr.nix
    ./nh.nix
  ];

  home.username = "gesopon";
  home.homeDirectory = "/Users/gesopon";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;
}
