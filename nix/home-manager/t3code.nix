{ ... }:
{
  # T3 Code 本体は darwin/homebrew.nix の cask (t3-code) で入れる。
  #
  # 既定で使用状況のイベントを ingest.t3.codes へ送るので止める。
  # デスクトップアプリはログインシェル ($SHELL -ilc) から環境変数を読むため、
  # シェルの環境に書けば Dock から起動しても効く (変更後はアプリの再起動が要る)。
  # DO_NOT_TRACK=1 でも止まるが、他のツールにも効いてしまうので T3 Code 専用の変数にする。
  # https://github.com/pingdotgg/t3code/blob/main/docs/user/telemetry.md
  home.sessionVariables.T3CODE_TELEMETRY_ENABLED = "false";
}
