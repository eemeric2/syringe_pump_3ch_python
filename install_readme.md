# Installation Guide: Syringe Pump Monitor

This guide covers installing the Syringe Pump Monitor on a Raspberry Pi 4B running Raspberry Pi OS (Debian 13 "Trixie"). The installer creates a desktop icon and an application menu entry so the program can be started without using a terminal.

For how to use the program once it is running, see the main README.

---

## What the Installer Does

`install.sh` performs these steps:

1. Installs the system packages `python3`, `python3-serial`, and `python3-tk` using `apt`.
2. Adds your user account to the `dialout` group so the program can access the Arduino's serial port.
3. Makes the launcher and main script executable.
4. Verifies that Python can import `serial` and `tkinter`.
5. Creates a menu entry and a desktop shortcut named **Syringe Pump Monitor**.

The installer uses Debian's packaged Python libraries instead of `pip`. Trixie blocks system-wide `pip install` by default, so no virtual environment is needed.

---

## Requirements

- Raspberry Pi 4B
- Raspberry Pi OS (Debian 13 "Trixie") with the desktop environment
- Internet connection
- An Arduino Mega 2560 connected by USB (needed for live operation, not for simulation mode)
- Your GitHub username, for the repository address

---

## Step 1: Open a Terminal

Open **Terminal** from the application menu on the Pi desktop.

---

## Step 2: Install Git

Git is usually already installed. To make sure, run:

```bash
sudo apt update
sudo apt install -y git
```

---

## Step 3: Clone the Repository

Clone the repository into your home folder. Choose a permanent location, because the shortcuts will point to this folder.

```bash
cd ~
git clone https://github.com/YOUR_USER/syringe_pump_3ch_python.git
cd syringe_pump_3ch_python
```

Replace `YOUR_USER` with your GitHub username.

---

## Step 4: Run the Installer

Make the scripts executable and run the installer from inside the repository folder:

```bash
chmod +x install.sh run_pump_monitor.sh
./install.sh
```

Do **not** run the installer with `sudo`. It will ask for your password when it needs administrator rights.

When the installer finishes, it prints the locations of the two shortcuts.

---

## Step 5: Enable Serial Port Access

If the installer added you to the `dialout` group, you must log out and log back in, or reboot, before connecting the Arduino. Until you do this, the program will not be able to open the serial port.

```bash
sudo reboot
```

To check whether your account is already in the group, run:

```bash
groups
```

`dialout` should appear in the list.

---

## Step 6: Start the Program

After logging back in, use either shortcut:

- **Desktop icon:** double-click **Syringe Pump Monitor** on the desktop.
- **Application menu:** open the menu, find **Science** or **Utility**, and select **Syringe Pump Monitor**.

If the desktop icon shows a warning or refuses to launch, right-click it and choose **Allow Launching**.

---

## Shortcut Locations

| Shortcut | Location |
|---|---|
| Application menu entry | `~/.local/share/applications/syringe-pump-monitor.desktop` |
| Desktop icon | `~/Desktop/syringe-pump-monitor.desktop` |

Both shortcuts launch `run_pump_monitor.sh` in the repository folder.

---

## Important: Keep the Repository Folder in Place

The shortcuts point to the folder where you cloned the repository. If you move or rename that folder, the shortcuts will stop working. To fix this, move the folder and then run `./install.sh` again from its new location.

---

## Log and State Files

The program stores its files inside the repository folder:

```
syringe_pump_3ch_python/
├── syringe_pump_3ch_python.py
├── run_pump_monitor.sh
├── install.sh
├── pump_state.json              # Saved pump positions and statistics
└── PumpMonitorLogs/             # Created automatically
    ├── pump_log_YYYYMMDD_HHMMSS.txt
    └── pump_stats_YYYYMMDD_HHMMSS.csv
```

Logs are saved to `PumpMonitorLogs/` when the program exits.

---

## Re-running the Installer

It is safe to run `./install.sh` again. It updates the packages and recreates both shortcuts. Use this after moving the repository folder or if a shortcut is missing.

---

## Uninstalling

To remove the desktop and menu shortcuts, run this from inside the repository folder:

```bash
./install.sh --uninstall
```

This does not delete the repository folder, the logs, or `pump_state.json`. To remove the program completely, delete the folder manually:

```bash
cd ~
rm -rf syringe_pump_3ch_python
```

System packages (`python3-serial`, `python3-tk`) and the `dialout` group membership are left in place, since other programs may use them.

---

## Troubleshooting

**The installer says `run_pump_monitor.sh` or `syringe_pump_3ch_python.py` was not found**
Run `./install.sh` from inside the cloned repository folder, not from your home folder. Confirm the files are present with `ls`.

**The installer says "Permission denied"**
Make the scripts executable:
```bash
chmod +x install.sh run_pump_monitor.sh
```

**The installer says "Do not run this script with sudo"**
Run `./install.sh` as your normal user. The script asks for your password when it needs it.

**The desktop icon does nothing or shows a warning**
Right-click the icon and choose **Allow Launching**. You can also check that the shortcut exists:
```bash
ls ~/Desktop/syringe-pump-monitor.desktop
```

**The desktop icon is missing**
Run `./install.sh` again. If your Desktop folder has a different name, check with:
```bash
xdg-user-dir DESKTOP
```

**The program starts but cannot connect to the Arduino (permission denied on the serial port)**
Confirm that you logged out and back in, or rebooted, after the installer added you to `dialout`. Check with `groups`.

**The installer reports that Python cannot import `serial` or `tkinter`**
Re-run the package install and check its output for errors:
```bash
sudo apt update
sudo apt install -y python3 python3-serial python3-tk
```

**The installer says "This does not appear to be a Raspberry Pi"**
This is a warning only. Installation continues. It is safe to ignore on a genuine Raspberry Pi if the model string is unusual.

**No serial ports appear in the program's dropdown**
- Make sure the Arduino is plugged in and powered.
- Click **Refresh** in the program.
- Check that the Arduino is detected by running `ls /dev/ttyACM* /dev/ttyUSB*`.

For troubleshooting the Arduino wiring and signal decoding, see the main README.

---

## License

MIT License. You are free to modify and distribute this software.

## Author

eee@jhu.edu

Developed for the Stuphorn Lab precision syringe pump control and monitoring applications.