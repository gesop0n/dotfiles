{ lib, pkgs, ... }:
let
  # MCP サーバーは PATH を絞られた状態で起動されうるので、command は絶対パスで指定する
  # (nix/home-manager/claude.nix と同じサーバーを同じパスで指している)。
  #
  # 書式は `agy mcp add` が書き出すものに合わせている (agy 1.5.18 で実測):
  #   stdio : command + args
  #   http  : serverUrl (Claude Code の type = "http" + url とはキー名が違う)
  managedMcpServers = {
    # codegraph : コードベースの symbol / 呼び出し関係を SQLite の知識グラフとして引く。
    # 実体は mise 管理の npm パッケージ (mise.nix の tools."npm:@colbymchenry/codegraph")。
    codegraph = {
      command = "/Users/gesopon/.local/share/mise/installs/npm-colbymchenry-codegraph/latest/bin/codegraph";
      args = [
        "serve"
        "--mcp"
      ];
    };
    context7 = {
      command = "npx";
      args = [
        "-y"
        "@upstash/context7-mcp"
      ];
    };
    # plamo-translate : PFN の PLaMo で訳す (mise.nix の tools."pypi:plamo-translate")。
    # `plamo-translate server` が localhost:30000 で立てる streamable HTTP のサーバーに
    # つなぐだけなので、サーバーは別に起動しておく。
    plamo-translate = {
      serverUrl = "http://localhost:30000/mcp";
    };
  };
in
{
  # Antigravity CLI (agy) の user-scope MCP サーバーを ~/.gemini/config/mcp_config.json の
  # mcpServers キーに反映する。agy 本体は packages.nix で入れている。
  #
  # このファイルは `agy mcp add/remove/enable/disable` が書き換える実ファイルなので、
  # home.file で symlink にはせず、claude.nix の claudeMcp と同じく activation で重ねる。
  #
  # サーバーごとに深いマージ (*) にしているのは、`agy mcp disable` が各サーバーに書く
  # "disabled": true を rebuild で消さないため。管理をやめたサーバーは消さない
  # (claude.nix と同じ)。消したいときは `agy mcp remove <name>` を使う。
  #
  # agy は初回起動時にこのファイルを 0 バイトで作るので、空のときも新規作成として扱う
  # (空の入力に jq を通すと何も出力されず、空のまま残ってしまう)。
  home.activation.antigravityMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    MCP_CONFIG="$HOME/.gemini/config/mcp_config.json"
    mkdir -p "$HOME/.gemini/config"

    if [ ! -s "$MCP_CONFIG" ]; then
      printf '%s\n' '${builtins.toJSON { mcpServers = managedMcpServers; }}' > "$MCP_CONFIG"
    else
      ${pkgs.jq}/bin/jq '.mcpServers = ((.mcpServers // {}) * ${builtins.toJSON managedMcpServers})' \
        "$MCP_CONFIG" > "$MCP_CONFIG.tmp" \
        && mv "$MCP_CONFIG.tmp" "$MCP_CONFIG" \
        || echo "antigravity: ~/.gemini/config/mcp_config.json の更新に失敗した"
    fi
  '';
}
