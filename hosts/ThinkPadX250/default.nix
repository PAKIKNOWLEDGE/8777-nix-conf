{ config, pkgs, ... }: {
  networking.hostName = "K1llingMyL0v3";
  imports = [ ./hardware.nix ];
  environment.systemPackages = with pkgs; [
    tlp
  ];

  # 合盖唤醒后桌面会僵住一阵子：日志里 "Lid opened" 到 "PM: suspend exit"
  # 之间固定多出 10 秒左右，期间 user.slice 一直处于冻结状态，i3 / 输入全部停摆。
  # 触发者是唤醒时各空转约 5 秒的 systemd-rfkill 与 NetworkManager-dispatcher：
  # 它们若排在 systemd-sleep 的解冻请求之前，用户会话就得等它们跑完。
  # 两者在本机确实不做实事——rfkill 状态三个文件恒为 0（从不飞行模式），
  # NetworkManager/dispatcher.d 目录根本不存在（没有任何分发脚本）。
  # 2026-11-28 实测：唤醒耗时 0.17 秒(快) / 10.27 秒(慢) / 20.09 秒(今日)，
  # 慢样本里这两个单元正好各占 5 秒，且都发生在解冻之前。屏蔽后待验证。
  systemd.suppressedSystemUnits = [
    "systemd-rfkill.service"
    "NetworkManager-dispatcher.service"
  ];

}
