import os
import subprocess
import sys

def run_adb(command):
    # Runs ADB command against the linked emulator
    full_cmd = f"adb -s emulator:5555 {command}"
    result = subprocess.run(full_cmd, shell=True, capture_output=True, text=True)
    return result.stdout.strip()

def get_ui_hierarchy():
    # Dumps the XML of the current screen (The Agent's "Eyes")
    # This is better than OCR because it gives exact button IDs and text.
    print("Fetching UI Hierarchy...")
    # Dump XML to device temp
    run_adb("shell uiautomator dump /data/local/tmp/window_dump.xml")
    # Pull XML to local agent workspace
    run_adb("pull /data/local/tmp/window_dump.xml ./current_screen.xml")
    
    if os.path.exists("./current_screen.xml"):
        with open("./current_screen.xml", "r") as f:
            print(f.read())
    else:
        print("Error: Could not fetch screen content.")

if __name__ == "__main__":
    # Ensure we are connected
    run_adb("connect emulator:5555")
    get_ui_hierarchy()


