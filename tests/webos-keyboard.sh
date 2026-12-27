#!/bin/sh
# Run from the source root with a native compiler and SDL2 development headers.
# Supply SDL_CFLAGS when using unpacked headers. No TV or input devices needed.
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/stream/input" "$tmp/util"
for f in app.h logging.h stream/input/session_input.h stream/session.h util/bus.h util/user_event.h; do
    touch "$tmp/$f"
done
cat > "$tmp/test.c" <<'C'
#include <assert.h>
#include <stdbool.h>
#include <SDL.h>
#include <Limelight.h>
#define TARGET_WEBOS 1
#undef SDL_assert_release
#define SDL_assert_release assert
#define SDL_LogInfo(...) ((void)0)
typedef struct { bool keys_down[256], soft_keyboard, view_only; } stream_input_t;
static struct {bool syskey_capture;} settings = {true}, *app_configuration = &settings;
static int count, overlays, key, action, mods, texts;
#define bus_pushevent(code,a,b) (++overlays)
int LiSendKeyboardEvent(short k, char a, char m) {
    ++count; key = k & 255; action = a; mods = m; return 0;
}
int LiSendUtf8TextEvent(const char *text, unsigned length) { ++texts; return 0; }
bool stream_input_webos_intercept_remote_keys(stream_input_t *s, const SDL_KeyboardEvent *e, short *k) {
    return false;
}
#include "session_keyboard.c"
static stream_input_t input;
static void send_key(SDL_Scancode sc, int mod, int down, int repeat) {
    SDL_KeyboardEvent e = {.state=down, .repeat=repeat, .keysym={.scancode=sc,.mod=mod}};
    stream_input_handle_key(&input, &e);
}
int main(void) {
    send_key(SDL_SCANCODE_F12,0,1,0);
    assert(key==VK_F12 && action==KEY_ACTION_DOWN);
    send_key(SDL_SCANCODE_F12,0,1,1);
    send_key(SDL_SCANCODE_F12,0,0,0);
    assert(count==2 && key==VK_F12 && action==KEY_ACTION_UP);
    int chord=KMOD_LCTRL|KMOD_LALT;
    send_key(SDL_SCANCODE_LCTRL,KMOD_LCTRL,1,0);
    send_key(SDL_SCANCODE_LALT,chord,1,0);
    send_key(SDL_SCANCODE_G,chord|KMOD_NUM,1,0);
    assert(overlays==1 && count==6 && action==KEY_ACTION_UP && !mods);
    send_key(SDL_SCANCODE_G,0,0,0);
    send_key(SDL_SCANCODE_LCTRL,0,0,0);
    assert(count==6);
    send_key(SDL_SCANCODE_G,KMOD_LCTRL|KMOD_RALT,1,0);
    assert(key==VK_G && mods==(MODIFIER_CTRL|MODIFIER_ALT));
    send_key(SDL_SCANCODE_Q,chord|KMOD_LSHIFT,1,0);
    assert(key==VK_Q && overlays==1);
    send_key(SDL_SCANCODE_TAB,KMOD_LALT,1,0);
    assert(key==VK_TAB && mods==MODIFIER_ALT);
    send_key(SDL_SCANCODE_LGUI,KMOD_LGUI,1,0);
    assert(key==VK_LWIN && mods==MODIFIER_META);
    stream_input_release_keys(&input);
    assert(count==14);
    SDL_TextInputEvent text={.text="a"};
    stream_input_handle_text(&input,&text);
    assert(!texts);
    input.soft_keyboard=true;
    stream_input_handle_text(&input,&text);
    assert(texts==1);
    input.view_only=true;
    stream_input_handle_text(&input,&text);
    send_key(SDL_SCANCODE_A,0,1,0);
    assert(texts==1 && count==14);
}
C
cc -std=c11 -Wall -Werror -I"$tmp" -Isrc/app/stream/input -Icore/moonlight-common-c/src \
   ${SDL_CFLAGS:-$(pkg-config --cflags sdl2)} "$tmp/test.c" -o "$tmp/test"
"$tmp/test"
echo "Native keyboard handler tests passed"
