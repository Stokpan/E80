### Setting up the Tang Primer 25K FPGA with Gowin EDA Student Edition for the E80 Toolchain

This is a [low-cost](https://www.aliexpress.com/item/1005008239975175.html) (€30) Gowin GW5A FPGA with its dock board. A USB-C port on the dock provides both power and the programming interface. The following steps will guide you through running the E80 on the board with Gowin.

1. Connect the board to your PC.
2. Install [Gowin EDA Student Edition](https://eda.gowinsemi.cn/Gowin_V1.9.11.03_Education_x64_win.zip)[^1] and when it finishes install only the FTDI driver.
3. Run [Zadig](https://github.com/pbatard/libwdi/releases/download/v1.5.1/zadig-2.9.exe)[^2], click Options > List All Devices and select "USB Debugger (Interface 0)". Make sure the USB ID is 0403 6010 00. Click Replace Driver and wait (patiently) until Zadig reports success.
4. Run the installed Gowin Programmer, open USB Cable Setting, uncheck ftd2xx driver, click Query/Detect Cable, see that it shows "Gowin USB Cable(WINUSB)", and Save.
5. Install the [latest version of the toolchain](https://github.com/Stokpan/E80/releases) and navigate to its folder.
6. Open `Boards\Gowin_TangPrimer25K\E80.cst` in a text editor and connect the components according to the Pin Assignments section and the photo below.
   <br><img alt="Sipeed Tang Primer 25K FPGA board" src="TangPrimer25K.jpg" />
   <br>_Sipeed Tang Primer 25K board running hello.e80asm; Pin #11 of the top 2x20 vertical header provides 5V output, matching the requirements of the 4x8x8 LED module._
7. Open the `Boards\Gowin_TangPrimer25K\Gowin.gprj` project file in Gowin.
8. Compile the project using Run All and connect your Tang Primer 25K board to your PC.
9. When the compilation is finished, use the Programmer function, and then click on Program/Configure to upload the bitstream.

The precompiled `hello.e80asm` program will start running with speed level set to 2 (~1 Hz) until the Halt flag is set (matrix 1, row 7, rightmost LED). Use the Reset button to restart the program, Left and Right to control speed level, and Pause for step execution (if speed is set to 0). To run another program, assemble it first (F5, F7, or F8) and then repeat steps 8-9.

The board can be flashed so that the program automatically starts when it's powered:

1. On the Programmer, double-click on the selected Operation to open Device Configuration.
2. Select Access Mode: External Flash Mode 5A, and Operation: exFlash Erase, Program 5A.
3. Click Save and click on Program/Configure to flash the bitstream.

To clear the board, select Operation: exFlash Bulk Erase 5A in step #2.

[^1]: SHA256:99f339ada2104b9b7f19cfded2b6d6f223038f61e8c6a0adae8631d30c5e6fe6
[^2]: SHA256:4ecaa95df3da3621486a043aef8b3050b8bafe7c901402871e816229ef82039b