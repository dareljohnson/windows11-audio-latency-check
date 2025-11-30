# Audio Latency Check for Windows 11

A PowerShell diagnostic script to identify and fix common audio latency issues on Windows 11 systems, particularly useful for real-time audio applications (DAWs, streaming, gaming, VoIP).

## 🎯 Purpose

This script diagnoses and optimizes Windows 11 system settings to reduce audio dropouts, crackling, and latency issues by:

- Configuring power management settings
- Disabling CPU throttling
- Identifying outdated drivers
- Detecting processes causing page faults

## 📋 Prerequisites

- **Windows 11** (may work on Windows 10)
- **PowerShell 5.1 or later** (PowerShell 7+ recommended)
- **Administrator privileges** (required for power plan changes)

## 🚀 Quick Start

### Run the Script

1. **Open PowerShell as Administrator:**
   - Press `Win + X`
   - Select "Windows PowerShell (Admin)" or "Terminal (Admin)"

2. **Navigate to the script directory:**
   ```powershell
   cd C:\development\powershell_scripts\power_management
   ```

3. **Run the script:**
   ```powershell
   .\AudioLatencyCheck.ps1
   ```

## 🔍 What It Does

### 1. Power Plan Configuration

- **Checks** the current power plan
- **Switches** to High Performance mode if not already active
- **Why**: Balanced/Power Saver modes can introduce latency

### 2. CPU Throttling Detection

- **Queries** current processor power management settings
- **Disables** CPU throttling (sets minimum processor state to 100%)
- **Why**: CPU throttling can cause audio buffer underruns

### 3. Driver Version Check

- **Scans** keyboard, audio, and GPU drivers
- **Reports** current versions and manufacturers
- **Why**: Outdated drivers are a common cause of DPC latency

### 4. Page Fault Analysis

- **Identifies** top 10 processes with high page file usage
- **Highlights** potential sources of audio interruptions
- **Why**: Hard page faults can cause real-time audio dropouts

## 📊 Sample Output

```
=== Real-Time Audio Latency Diagnostic ===

[Power Plan]
Active plan: Power Scheme GUID: 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c  (High performance)
✅ Already on High Performance plan.

[CPU Throttling]
Minimum processor state: 100%
Maximum processor state: 100%
✅ CPU minimum state already at 100%.

[Driver Versions]
DeviceName                                    DriverVersion   Manufacturer
----------                                    -------------   ------------
Realtek High Definition Audio(SST)            6.0.9597.1      Realtek
NVIDIA GeForce RTX 4080 Laptop GPU            32.0.15.5599    NVIDIA
Standard PS/2 Keyboard                        10.0.26100.1882 (Standard keyboards)
⚠️ If versions look outdated, update via Lenovo Vantage or manufacturer site.

[Pagefault Sources]
   Id ProcessName           PageFileUsage
   -- -----------           -------------
 3688 chrome                       524288
 6620 Discord                      262144
...

=== Diagnostic Complete ===
Recommended next steps:
 - Ensure BIOS is updated (Lenovo support site).
 - Update drivers flagged above.
 - Re-run LatencyMon after applying changes.
```

## ⚙️ Configuration Changes Made

The script makes the following system changes:

| Setting | Before | After | Impact |
|---------|--------|-------|--------|
| Power Plan | Any | High Performance | Lower latency, higher power usage |
| Min Processor State | Variable (often 5%) | 100% | No CPU throttling, consistent performance |
| Max Processor State | No change | No change | Remains at current setting |

## 🔧 Advanced Usage

### Run Without Making Changes (Diagnostic Only)

To see current settings without modifications, comment out the configuration lines:

```powershell
# Edit the script and comment out these lines:
# powercfg -setactive SCHEME_MIN
# powercfg /setacvalueindex $currentScheme SUB_PROCESSOR PROCTHROTTLEMIN 100
```

### Revert Changes

To revert to Balanced power plan and default CPU settings:

```powershell
# Switch to Balanced plan
powercfg -setactive SCHEME_BALANCED

# Reset processor throttling to default (5% min)
$currentScheme = (powercfg /getactivescheme) -replace '^.*GUID:\s+(\S+)\s+.*$','$1'
powercfg /setacvalueindex $currentScheme SUB_PROCESSOR PROCTHROTTLEMIN 5
powercfg /setactive $currentScheme
```

## 📝 Interpreting Results

### Power Plan

- ✅ **High Performance** = Optimal for audio
- ⚠️ **Balanced/Power Saver** = May cause latency

### CPU Throttling

- ✅ **100% minimum** = No throttling, best for audio
- ⚠️ **Less than 100%** = CPU may throttle, causing dropouts

### Driver Versions

- Check manufacturer websites for latest versions
- Prioritize audio interface and chipset drivers
- GPU drivers can affect audio (HDMI/DisplayPort audio)

### Page Faults

- **High usage** indicates processes swapping to disk
- Close unnecessary applications
- Consider adding more RAM if consistently high

## 🛠️ Troubleshooting

### Script Requires Administrator Privileges

**Error:**
```
Access is denied.
```

**Solution:**
Run PowerShell as Administrator (Right-click → "Run as administrator")

### Execution Policy Error

**Error:**
```
cannot be loaded because running scripts is disabled on this system
```

**Solution:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Changes Don't Persist After Reboot

**Solution:**

- Check that Windows power plan settings haven't been overridden
- Some manufacturers (Lenovo, Dell) have their own power management software
- Disable manufacturer power management tools or configure them similarly

## 🎨 Companion Tools

Use these tools alongside the script for comprehensive latency analysis:

1. **[LatencyMon](https://www.resplendence.com/latencymon)** - DPC latency measurement
2. **[DPC Latency Checker](https://www.thesycon.de/eng/latency_check.shtml)** - Real-time latency monitoring
3. **Windows Performance Monitor** - Built-in profiling
4. **[Process Explorer](https://docs.microsoft.com/en-us/sysinternals/downloads/process-explorer)** - Advanced process monitoring

## 🔒 Security & Privacy

- **No data collection**: Script runs entirely locally
- **No network activity**: All diagnostics are offline
- **No file creation**: Only reads system settings and displays output
- **Reversible changes**: All modifications can be undone

## 📚 Additional Optimization Tips

### BIOS Settings

- Disable C-States (C1E, C3, C6)
- Disable SpeedStep/Turbo Boost (for consistent latency)
- Enable High Performance mode in BIOS

### Windows Settings

- Disable Windows Search indexing
- Disable Windows Update during recording/performance
- Disable background apps in Privacy settings
- Use Process Lasso for process priority management

### Audio Interface Settings

- Use ASIO drivers (not WDM/MME)
- Lower buffer size gradually (128 → 64 samples)
- Increase sample rate if needed (48kHz or 96kHz)
- Disable audio enhancements in Windows

### Network Settings

- Disable Wi-Fi when not needed (use Ethernet)
- Disable network adapter power saving
- Disable Large Send Offload (LSO) in network adapter settings

## 📄 License

This script is provided as-is for diagnostic and optimization purposes.

## 🤝 Contributing

Suggestions for improvements:

1. Additional diagnostic checks (USB power management, interrupt handling)
2. Automatic driver update detection
3. Profile saving/loading
4. GUI interface
5. Scheduled task creation for monitoring

## 📞 Support

For issues specific to:
- **Lenovo laptops**: Check Lenovo Vantage and BIOS updates
- **Audio interfaces**: Consult manufacturer documentation
- **DAW software**: Check software-specific optimization guides

## 🔄 Version History

- **v1.0** (Initial Release)
  - Power plan configuration
  - CPU throttling detection and fix
  - Driver version reporting
  - Page fault analysis

## ⚠️ Disclaimer

This script modifies Windows power settings. While changes are reversible, use at your own risk. Test thoroughly before using on production systems. High Performance mode will increase power consumption and heat generation.

---

**Author:** GitHub Copilot  
**Last Updated:** November 30, 2025  
**Platform:** Windows 11 (PowerShell 5.1+)
