// Pandory DX: the device's SDL is 2.0.7. A few calls Jazz² makes arrived later (2.0.9); here they report "not supported".
// Force-included into every C++ file of the build (-include).
#pragma once
#if defined(__has_include) && __has_include(<SDL.h>) // (only the files that use SDL have its folder on the include path)
#include <SDL.h>
#if SDL_VERSION_ATLEAST(2, 0, 0) && !SDL_VERSION_ATLEAST(2, 0, 9)
static inline int SDL_JoystickGetPlayerIndex(SDL_Joystick*) { return -1; }
static inline int SDL_JoystickRumble(SDL_Joystick*, Uint16, Uint16, Uint32) { return -1; }
static inline int SDL_JoystickRumbleTriggers(SDL_Joystick*, Uint16, Uint16, Uint32) { return -1; }
#define SDL_HINT_JOYSTICK_HIDAPI_PS4_RUMBLE "SDL_JOYSTICK_HIDAPI_PS4_RUMBLE"
#define SDL_DISPLAYEVENT ((SDL_EventType)0x150) // never sent by 2.0.7
#endif
#endif
