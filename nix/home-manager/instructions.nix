{ config, ... }:
let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/.config/agents/AGENTS.md";
in
{
  # 全プロジェクト共通の指示 (文章の書き方など) を 1 つのファイルで書き、
  # 各エージェントが global の指示として読む場所へ symlink する。
  #
  # - Claude Code: ~/.claude/CLAUDE.md (ユーザー用の AGENTS.md は読まない)
  # - Codex: ~/.codex/AGENTS.md
  # - Antigravity (agy とアプリ): ~/.gemini/AGENTS.md
  # - Grok Build: Claude 互換の機能 ([compat.claude] agents、既定で有効) で
  #   ~/.claude/CLAUDE.md を読むので、~/.grok/AGENTS.md は置かない (置くと 2 回読み込まれる)。
  #   Grok が @path の import を展開するか確認できていないため、CLAUDE.md は
  #   import ではなく symlink にして中身を直接読ませる。
  #
  # store を経由せず dotfiles の実ファイルへ直接 symlink する。store へのリンクは
  # read-only で、Claude Code に「覚えて」と頼んだときの書き込みが失敗するため。
  # 編集は switch しなくても次のセッションから反映される。
  home.file.".claude/CLAUDE.md".source = source;
  home.file.".codex/AGENTS.md".source = source;
  home.file.".gemini/AGENTS.md".source = source;
}
