I have been trying to figure out a way to make my X-Arcade Arcade2TV-XR work with the Steam Frame version of Pinball FX VR.  I was very disappointed when the game was released and did not work natively with Arcade2TV-XR despite that being made specifically for the game.  Who knew that just searching on Google could have Gemini create a working solution?  When connecting the dongle in Pinball FX VR mode (blinking red), it is passing itself off as USB Keyboard. It turns out that the Steam Frame does not pass the USB keyboard input into Lepton containers (which the game is running in) normally.  Gemini created a script to modify the mounting of the keyboard in the Lepton container.

To Enable USB Keyboards:
1. Download enable_lepton_kbd.sh to your Steam Frame
2. SSH into the Frame where you have the scripts (or run them directly from the Frame itself).
3. Run command "bash enable_lepton_kbd.sh"
4. Ensure your X-Arcade dongle or USB Keyboard are plugged into the Steam Frame's USB-C port before launching a Lepton based game such as Pinball FX VR.

To Disable USB Keyboards (not tested but created by Gemini):
1. Download disable_lepton_kbd.sh to your Steam Frame
2. SSH into the Frame where you have the scripts (or run them directly from the Frame itself).
3. Run command "bash disable_lepton_kbd.sh"
