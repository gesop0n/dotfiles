{
  description = "My nix-darwin system flake";

  # NOTE: inputs は Nix がロック解決のために「評価せずに静的な attrset として」
  # 読むため、import や関数適用で別ファイルへ切り出すことはできない
  # (`expected a set but got a thunk` になる)。URL の列挙はここに集約する。
  #
  # 一方で input を各モジュールへ渡す配線は outputs 以下で inputs を丸ごと
  # 引き回しており、input 追加時に触るのはこの inputs ブロックと
  # 実際に使うモジュールの2箇所だけで済む。
  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };

    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
    };

    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
    };

    grok-build-nix = {
      url = "github:gesop0n/grok-build-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Google Antigravity CLI (agy)。nixpkgs の antigravity-cli は数パッチ遅れるため、
    # 公式リリースを毎日取り込む flake を使う。GUI 版 (Antigravity 2.0) は自己更新させたいので
    # darwin/homebrew.nix の cask で入れ、ここからは CLI だけを使う。
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # .env 系ファイルを値を出さずにキー単位で比べる自作コマンド (Rust)。
    envdiff = {
      url = "github:gesop0n/envdiff";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # .env 系ファイルの DATABASE_URL が指す Neon の endpoint を差し替える自作コマンド (Rust)。
    neondburl = {
      url = "github:gesop0n/neondburl";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # UI/UX 設計用の Claude Code / Codex skill。
    # flake ではないリポジトリなので flake = false で生ソースとして取得し、
    # skills.nix が各 skill dir へ配布する。
    ui-ux-pro-max-skill = {
      url = "github:nextlevelbuilder/ui-ux-pro-max-skill";
      flake = false;
    };

    # 検証済み JSON IR から自己完結 HTML の構成図を生成する skill。
    # skill 本体はリポジトリ直下ではなく archify/ サブディレクトリ。
    # main は development channel (2.17.0-dev.1) なので stable のリリース
    # タグを pin する。更新はこのタグを書き換える (nix flake update では動かない)。
    archify-skill = {
      url = "github:tt-a1i/archify/v2.16.0";
      flake = false;
    };

    # AI が生成した日本語を推敲する skill。skill 本体は skills/yomiyasu/。
    # main はリリースの squash merge と docs の更新だけで進むので、
    # ui-ux-pro-max-skill と同じく main を追い、`nix flake update` で更新する。
    yomiyasu-skill = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };

    # 公式ロゴ入りの構成図を自己完結 HTML / PNG で生成する skill。skill 本体は skills/stack-diagram/。
    # 公開ギャラリーへの投稿スクリプトを含み main の変更も速いので、読んだリリースタグを pin する。
    # 更新はこのタグを書き換える (nix flake update では動かない)。
    stack-diagram-skill = {
      url = "github:caru-ini/stack-diagram/v0.4.0";
      flake = false;
    };

    # 要件の詰めから TDD での実装、振り返りまでの流れを支える skill 集。skill 本体は skills/ の分類ごと。
    # issue tracker へ書き込む skill を含み main の変更も速いので、読んだリリースタグを pin する。
    # 更新はこのタグを書き換える (nix flake update では動かない)。
    mattpocock-skills = {
      url = "github:mattpocock/skills/v1.3.2";
      flake = false;
    };

    # git-gtr (git worktree runner)。nixpkgs に無いため gtr.nix でパッケージ化する。
    # リリースタグを pin する。更新はこのタグを書き換える (nix flake update では動かない)。
    # gtr.nix の version も合わせて更新する (ずれるとビルド時のチェックで失敗する)。
    git-worktree-runner = {
      url = "github:coderabbitai/git-worktree-runner/v2.11.1";
      flake = false;
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      system = "aarch64-darwin";
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      darwinConfigurations = {
        "Kotas-MacBook-Pro" = import ./nix/darwin/default.nix {
          inherit inputs system;
        };
      };
    };
}
