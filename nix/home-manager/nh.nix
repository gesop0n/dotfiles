{ ... }:
{
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      # 文字列だと darwin の launchd では 1 つの引数のまま渡り、nh が解釈できずに失敗する。
      extraArgs = [
        "--keep-since"
        "30d"
        "--keep-one"
      ];
    };
  };
}
