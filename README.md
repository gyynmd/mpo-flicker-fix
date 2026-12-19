# 笔记本整屏横线闪烁排查记录（MPO）

- 日期：2026-12-19
- 机器：COLORFUL 将星 X17 Pro Max（i9-13900HX / RTX 4080 Laptop / 32GB DDR5）
- 内屏：BOE NE173QHM-NZ1，2560×1440，240Hz，支持 G-SYNC
- 系统：Windows 11 26H2（Build 26300.9974），独显直连（Intel UHD 已禁用）
- 显卡驱动：初始 617.42，排查中测试过 610.88
- Wallpaper Engine：2.9.72（排查中测试过 2.8.52、2.4 Windows 7 support）

## 症状

- 用 Wallpaper Engine 播放较轻/偏静态的 Scene 壁纸时，**整屏出现多条横向亮线闪烁**，浏览器窗口内也会闪。
- 重负载壁纸不闪；把 WE 帧率从 30 提高到 90+ 也不闪。
- 2.4（`windows_7_support` 分支）在 30fps 下不闪；2.8.52、2.9.72 都闪。
- 关闭 G-Sync 无效；NVIDIA 驱动从 617.42 换到 610.88 无效。
- 系统日志没有 nvlddmkm/TDR/WHEA 错误；MSI Afterburner 没有超频配置。

## 根因

Windows 11 的 **MPO（Multiplane Overlay，多平面叠加）** 与低帧率壁纸的呈现路径冲突：DWM 在硬件叠加平面和普通合成之间反复切换，导致整屏横线闪烁。

该问题与显卡驱动版本、G-Sync 无关。

## 修复（已验证）

以管理员身份执行（二选一）：

```cmd
reg add "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v OverlayTestMode /t REG_DWORD /d 5 /f
```

```powershell
New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name 'OverlayTestMode' -PropertyType DWord -Value 5 -Force
```

或者直接导入 `disable_mpo.reg`，然后**重启电脑**。

重启后确认：

```powershell
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name OverlayTestMode
```

应看到 `OverlayTestMode : 5`。

## 恢复

```cmd
reg delete "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v OverlayTestMode /f
```

或导入 `restore_mpo.reg`，然后重启电脑。删除该值后 MPO 恢复默认。

## 建议保持的状态

- 保持 `OverlayTestMode = 5`（MPO 关闭）。
- Wallpaper Engine 使用 **2.9.72**，帧率 30 即可。
- G-Sync 可以重新打开；它不是本次问题的原因。
- 显卡驱动保持 610.88 即可，无必要不用继续折腾；近期 621.40/621.47 有较多黑屏/闪屏反馈，谨慎升级。
- 以后 Windows/驱动大更新后若再次出现，先检查 `OverlayTestMode` 是否仍为 5。

## 关闭 MPO 的代价

会少一层硬件合成平面，功耗略增；个别多屏、HDR、视频场景表现可能略有变化。可以随时按上面的方法撤销。

## 排查过的无效项

- 关闭 G-Sync（或把 Wallpaper Engine 设为固定刷新）：无效。
- 将 Wallpaper Engine 从 30fps 提高到 90fps：临时规避，不是修复。
- 切到 2.8.52（previous 分支）：30fps 仍闪。
- 回退 NVIDIA 驱动到 610.88：仍闪。
- 2.4（`windows_7_support`）：30fps 不闪，但版本过旧，不作为长期方案。

## 参考

- Steam 讨论（Win11 24H2、180Hz，桌面和浏览器出现彩色横条，`OverlayTestMode=5` 解决）：https://steamcommunity.com/app/431960/discussions/1/592910270842802312
- Microsoft Q&A（用 `OverlayTestMode=5` 禁用 MPO）：https://learn.microsoft.com/en-ie/answers/questions/5695267/windows-11-that-causes-severe-eye-strain-and-heada
- NVIDIA 驱动 616.56 起闪屏问题报道（排查时用于排除驱动原因）：https://gazlog.jp/entry/geforce-617-42-flickering-issue/
