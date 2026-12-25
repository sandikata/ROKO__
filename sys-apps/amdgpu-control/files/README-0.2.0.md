# amdgpu-control

Local Gentoo package; no distfiles. GPL-2.0-or-later .
Configuration: /etc/amdgpu-control.conf (INI, shared by both init systems).
OpenRC /etc/conf.d/amdgpu-control only selects the configuration path.
Default configuration does not write GPU settings. Enable sections explicitly.
The RX 6750 XT example is hardware-specific; do not use it on other GPUs.
Stop LACT/CoreCtrl and any local controller before starting this service.
The monitor is read-only; --list-devices and --device PCI select hardware.
GFXOFF requires debugfs and suitable privileges. Missing sensors show N/A.
Performance settings are applied at startup, not periodically enforced. No VRAM
Overdrive. Fan control restores automatic PWM on normal exit or Python exception;
SIGKILL or a hardware failure may prevent cleanup. Performance settings are not
rolled back on stop or partial failure. Reboot to restore driver defaults.
Do not enable at boot until tested manually.

## OverDrive support

RDNA 1 (Navi 10): use the optional [voltage_curve] section.
All three points must be specified as frequency in MHz and voltage in mV.
RDNA 2 with OD_VDDGFX_OFFSET: use voltage_offset in mV.
The two voltage configuration methods are mutually exclusive.

Voltage curve ranges and DPM selections are validated before applying
performance settings. OverDrive values are verified after commit.

The RX 5700 XT example is experimental and requires hardware stability testing.
Readback confirms driver-reported settings, not actual electrical stability.
A failed application may leave partially modified performance settings.
No automatic performance rollback is implemented.
