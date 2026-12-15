{ ... }:
{
  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    # NOTE: package は上書きしないこと。overrideAttrs で checkFlags を足すと
    # derivation hash が変わって cache.nixos.org の aarch64-darwin バイナリを
    # 引けなくなり、ローカルでのソースビルド = 全 test 実行になる。mise の
    # http::tests のダウンロード再開テストは sandbox 内で不安定で落ちる。
    globalConfig = {
      tools = {
        node = "latest";
        "npm:@colbymchenry/codegraph" = "latest";
        # vercel 58.7.0 以降は、vercel 本体と @vercel/* の依存に provenance が付かずに公開されている。
        # mise 2026.11.6 が内蔵する aube 2.10.0 は、@vercel/* を信頼チェック (no-downgrade) の
        # 除外に含めていないため、インストールに失敗する。aube 2.10.1 以降は除外を内蔵しているので、
        # nixpkgs の mise がそれを含む版に上がったら trust_policy_excludes を消す。
        "npm:vercel" = {
          version = "latest";
          trust_policy_excludes = [ "@vercel/*" ];
        };
        # Markdown をブラウザで開くビューア。nixpkgs の mo は同名の別ツールなので mise で入れる。
        "aqua:k1LoW/mo" = "latest";
        # PFN の日英翻訳 CLI。中身は uv tool install。python を省くと nix の python3 を
        # 掴み、nixpkgs 更新後の GC で venv が壊れうるので mise 専用の runtime を使わせる。
        # mise は X.Y.Z.postN を X.Y.Z より古いと並べるので latest は post リリースを拾わない。
        "pypi:plamo-translate" = {
          version = "latest";
          python = "3.14";
        };
      };
    };
  };
}
