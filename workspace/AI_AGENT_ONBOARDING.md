# AI Agent Onboarding

You are running inside a sandboxed Docker container for Android development.
An Android emulator (API 30, Android 11) is running in a separate container
and is reachable over the network via ADB.

## Connecting to the Emulator

The emulator is **not** local. Do not try to start one or list local AVDs.
Connect over the network:

```bash
adb connect emulator:5555
adb devices  # should show: emulator:5555  device
```

This is already run automatically on container start. If you see `offline`,
disconnect and reconnect:

```bash
adb disconnect emulator:5555
adb connect emulator:5555
```

All ADB commands must target the remote device:

```bash
adb -s emulator:5555 shell <command>
adb -s emulator:5555 install app.apk
adb -s emulator:5555 logcat
```

## Reading the Screen (view_state.py)

`view_state.py` dumps the emulator's current UI hierarchy as XML. This gives
you element IDs, text content, bounds, and clickability — far more reliable
than screenshots or OCR.

```bash
python3 ./agent-scripts/view_state.py
```

It will:
1. Connect to `emulator:5555`
2. Run `uiautomator dump` on the device
3. Pull the XML to `./current_screen.xml`
4. Print the XML to stdout

The output contains `<node>` elements with attributes like:
- `resource-id` — the element's ID (e.g. `com.android.settings:id/title`)
- `text` — visible text
- `bounds` — screen coordinates as `[left,top][right,bottom]`
- `clickable`, `scrollable`, `enabled` — interaction capabilities
- `class` — widget type (e.g. `android.widget.Button`)

## Interacting with the Emulator

After reading the screen, you can interact via ADB:

```bash
# Tap at coordinates (from bounds)
adb -s emulator:5555 shell input tap 540 960

# Type text
adb -s emulator:5555 shell input text "hello"

# Press keys
adb -s emulator:5555 shell input keyevent KEYCODE_BACK
adb -s emulator:5555 shell input keyevent KEYCODE_HOME
adb -s emulator:5555 shell input keyevent KEYCODE_ENTER

# Swipe (x1 y1 x2 y2 duration_ms)
adb -s emulator:5555 shell input swipe 540 1500 540 500 300
```

## Building and Deploying Apps

The container has the Android SDK (API 34), Java 17, and Gradle caching.
To build and install an app:

```bash
cd /workspace/your-app
./gradlew assembleDebug
adb -s emulator:5555 install -r app/build/outputs/apk/debug/app-debug.apk
```

## Environment

| What               | Value                                      |
|--------------------|--------------------------------------------|
| Android SDK        | `/opt/android-sdk`                         |
| Java               | Java 17 (`/usr/lib/jvm/java-17-openjdk-amd64`) |
| Emulator host      | `emulator:5555`                            |
| Emulator API level | 30 (Android 11)                            |
| Build tools        | 34.0.0                                     |
| Working directory  | `/workspace`                               |
| Gradle cache       | `/root/.gradle` (persisted across restarts)|
