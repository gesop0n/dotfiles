{ lib, pkgs, ... }:
let
  managedMcpServers = {
    codegraph = {
      type = "stdio";
      # mise の shim を指す。理由は .config/.codex/config.toml の MCP サーバーの節にある。
      command = "/Users/gesopon/.local/share/mise/shims/codegraph";
      args = [
        "serve"
        "--mcp"
      ];
      env = { };
    };
    context7 = {
      type = "stdio";
      command = "npx";
      args = [
        "-y"
        "@upstash/context7-mcp"
      ];
      env = { };
    };
    # plamo-translate : PFN の PLaMo で訳す (mise.nix の tools."pypi:plamo-translate")。
    # `plamo-translate server` が localhost:30000 で立てる streamable HTTP のサーバーに
    # つなぐだけなので、サーバーは別に起動しておく。show-claude-config が出す
    # mcp-remote 経由の設定は Claude Desktop 向けで、Claude Code は直接つなげる。
    plamo-translate = {
      type = "http";
      url = "http://localhost:30000/mcp";
    };
  };

  managedPlugins = {
    "gopls-lsp@claude-plugins-official" = true;
    "rust-analyzer-lsp@claude-plugins-official" = true;
  };

  # 既存の settings.json にも常に上書きで反映させたい設定。
  # includeCoAuthoredBy = false でコミットの Co-Authored-By trailer と
  # PR 本文の "Generated with Claude Code" フッターの両方が付かなくなる。
  managedSettings = {
    includeCoAuthoredBy = false;
  };

  initialSettings = managedSettings // {
    effortLevel = "high";
    theme = "dark";
    enabledPlugins = managedPlugins;
    permissions = {
      allow = [
        "mcp__codegraph__codegraph_search"
        "mcp__codegraph__codegraph_context"
        "mcp__codegraph__codegraph_callers"
        "mcp__codegraph__codegraph_callees"
        "mcp__codegraph__codegraph_impact"
        "mcp__codegraph__codegraph_node"
        "mcp__codegraph__codegraph_status"
        "mcp__codegraph__codegraph_files"
        "mcp__codegraph__codegraph_explore"
      ];
    };
  };
in
{
  # Claude Code 2.x の設定ファイルの役割:
  # - ~/.claude/settings.json : theme, effortLevel, enabledPlugins, permissions
  # - ~/.claude.json          : user-scope MCP サーバー (mcpServers キー)
  #
  # settings.json / .claude.json で home.file ではなく home.activation を使う理由:
  # home.file は nixストアへのシンボリックリンクを作成する（読み取り専用）。
  # Claude Code はこれらのファイルに書き込むため、通常ファイルである必要がある。

  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    SETTINGS_FILE="$HOME/.claude/settings.json"
    mkdir -p "$HOME/.claude"

    # 以前の home.file が作ったシンボリックリンクを削除
    [ -L "$SETTINGS_FILE" ] && rm "$SETTINGS_FILE"

    if [ ! -f "$SETTINGS_FILE" ]; then
      printf '%s\n' '${builtins.toJSON initialSettings}' > "$SETTINGS_FILE"
    else
      ${pkgs.jq}/bin/jq '. * ${builtins.toJSON managedSettings} * {
        "enabledPlugins": ((.enabledPlugins // {}) + ${builtins.toJSON managedPlugins})
      }' "$SETTINGS_FILE" > "$SETTINGS_FILE.tmp" \
        && mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"
    fi
  '';

  # user-scope MCP サーバーを ~/.claude.json の mcpServers キーに反映する。
  home.activation.claudeMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    CLAUDE_JSON="$HOME/.claude.json"
    if [ ! -f "$CLAUDE_JSON" ]; then
      printf '%s\n' '${builtins.toJSON { mcpServers = managedMcpServers; }}' > "$CLAUDE_JSON"
    else
      ${pkgs.jq}/bin/jq '.mcpServers = ((.mcpServers // {}) + ${builtins.toJSON managedMcpServers})' \
        "$CLAUDE_JSON" > "$CLAUDE_JSON.tmp" \
        && mv "$CLAUDE_JSON.tmp" "$CLAUDE_JSON"
    fi
  '';
}
