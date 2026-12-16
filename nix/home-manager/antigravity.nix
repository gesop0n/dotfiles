{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;

  # Antigravity 2.0 のターミナルは sandbox-exec の中で動き、既定ではワークスペースと
  # 一部のシステムパスしか見えない。シェルは $SHELL ではなく PATH から zsh を引くので、
  # /etc/profiles/per-user/gesopon/bin/zsh (実体は /nix/store) を exec できずに
  # code 71 で落ち、毎回サンドボックスの外で再実行されていた。
  #
  # read_file で許したパスは読み取り専用で見え、そこにあるバイナリも実行できる
  # (Antigravity 2.40.1 で実測)。write_file は読み書き両方を許す。
  managedPermissionGrants = [
    "read_file(/nix)"
    # mise の shim と、node / pnpm など mise で入れたツールの本体。
    "read_file(${home}/.local/share/mise)"
    # mise はキャッシュと、プロジェクトの mise.toml を追跡する symlink を書く。
    # 書けなくても動くが、毎回 WARN が出る。同じ state 配下の trusted-configs は
    # 書かせない (サンドボックスの中から mise.toml を trust させないため)。
    "write_file(${home}/Library/Caches/mise)"
    "write_file(${home}/.local/state/mise/tracked-configs)"
  ];

  # MCP サーバーは PATH を絞られた状態で起動されうるので、command は絶対パスで指定する
  # (nix/home-manager/claude.nix と同じサーバーを同じパスで指している)。
  #
  # 書式は `agy mcp add` が書き出すものに合わせている (agy 1.5.18 で実測):
  #   stdio : command + args
  #   http  : serverUrl (Claude Code の type = "http" + url とはキー名が違う)
  managedMcpServers = {
    # codegraph : コードベースの symbol / 呼び出し関係を SQLite の知識グラフとして引く。
    # 実体は mise 管理の npm パッケージ (mise.nix の tools."npm:@colbymchenry/codegraph")。
    # mise の shim を指す。理由は .config/.codex/config.toml の MCP サーバーの節にある。
    codegraph = {
      command = "/Users/gesopon/.local/share/mise/shims/codegraph";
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

  # Settings > General > Permissions > Tool permissions > File access rules は、
  # ~/.gemini/config/config.json の userSettings.globalPermissionGrants.allow に
  # read_file(<path>) / write_file(<path>) の形で保存される。
  #
  # このファイルはアプリが書き換える実ファイルなので、mcp_config.json と同じく activation で
  # 足りないものだけを末尾に足す。UI で足した・消したものには触れず、管理をやめたものも消さない。
  # ファイルはアプリの初回起動で作られ、移行済みフラグなども入るので、まだ無ければ作らずに飛ばす。
  home.activation.antigravityPermissions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    AG_CONFIG="$HOME/.gemini/config/config.json"

    if [ -s "$AG_CONFIG" ]; then
      AG_TMP="$(mktemp "$AG_CONFIG.XXXXXX")"
      ${pkgs.jq}/bin/jq --argjson grants '${builtins.toJSON managedPermissionGrants}' '
        (.userSettings.globalPermissionGrants.allow // []) as $cur
        | .userSettings.globalPermissionGrants.allow = $cur + ($grants - $cur)
      ' "$AG_CONFIG" > "$AG_TMP" \
        && mv "$AG_TMP" "$AG_CONFIG" \
        || { rm -f "$AG_TMP"; echo "antigravity: ~/.gemini/config/config.json の更新に失敗した"; }
    else
      echo "antigravity: ~/.gemini/config/config.json がまだ無いので権限の追加を飛ばした (アプリを一度起動してから rebuild し直す)"
    fi
  '';
}
