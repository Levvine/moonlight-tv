# Native keyboard input on webOS

Moonlight Lab requests `useAllKeyboardKeys` in appinfo.json. The LG keyboard
filter inspected on the test TV then passes F10–F12 to the next policy
instead of handling those keys as TV volume shortcuts. Other system policies
and dedicated media keys can still act. This setting applies to Lab only.

The keyboard uses SDL throughout. Lab does not open or grab keyboard event
devices. The hardware mouse and controller paths are independent. The old
`exclusive_keyboard` INI entry is ignored and disappears on settings save.
Keep Capture system keys enabled for Windows/Meta shortcuts.

During a stream, Left Ctrl + Left Alt + G releases held keys and opens the
overlay. Right Alt, Shift variants and ordinary Moonlight desktop shortcuts
are forwarded to the host. The Magic Remote red button also opens the overlay.

## Verification

Check the registered app flag and the running binary checksum. During a stream,
compare open event descriptors against the input device names and capabilities.
Verify the release chord, ordinary typing, Alt+Tab and Windows shortcuts. Check
function-key delivery in the host application with audio physically isolated.
No volume shortcut should be tested against a live sound system.

Run `sh tests/webos-keyboard.sh` with SDL2 development headers to test the
stream handler against simulated SDL events and a mock host.
