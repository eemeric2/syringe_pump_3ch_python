# Install Arduino IDE Raspberry Pi 4B - OS Trixie

To run Arduino IDE on a Raspberry Pi 4 running Raspberry Pi OS Trixie (64-bit), you must install the legacy Arduino IDE 1.8.19 (Linux ARM 64-bit) because official builds of Arduino IDE 2.x do not support ARM processors.

**Avoid using sudo apt install arduino, as the default Debian repository package is severely outdated.**


## Manual Installation (Official Tarball)

Download the official archive directly from Arduino.
1. Verify your OS architecture in the terminal to ensure you download the matching binary:

```bash
uname -m
```

	- If it outputs aarch64, you are on 64-bit Trixie. 
	- If it outputs armv7l, you are on 32-bit.

2. Download Arduino IDE 1.8.19 from the Arduino Software Downloads page (scroll down to the Legacy IDE (1.8.X) section) or fetch the 64-bit version directly via terminal:

	- For 64 bit Trixie
```bash
wget https://downloads.arduino.cc/arduino-1.8.19-linuxaarch64.tar.xz
tar -xf arduino-1.8.19-linuxaarch64.tar.xz
```

3. Extract and move the folder to /opt so it stays organized:
```bash
tar -xvf arduino-1.8.19-linuxaarch64.tar.xz
sudo mv arduino-1.8.19 /opt/
```

4. Run the install script to create the desktop and menu shortcuts:
```bash
sudo /opt/arduino-1.8.19/install.sh
```

