import 'package:flutter/services.dart';

import 'types/keyboard_code_enum.dart';

final Map<int, KeyboardCode> logicalKeyToKeyCodeMap = {
  // VKEY_BACK = 0x08;
  LogicalKeyboardKey.backspace.keyId: KeyboardCode.VKEY_BACK,
  // VKEY_TAB = 0x09;
  LogicalKeyboardKey.tab.keyId: KeyboardCode.VKEY_TAB,
  // VKEY_BACKTAB = 0x0A;
  //// NOTE: no match

  // VKEY_CLEAR = 0x0C;
  LogicalKeyboardKey.clear.keyId: KeyboardCode.VKEY_CLEAR,
  // VKEY_RETURN = 0x0D;
  LogicalKeyboardKey.enter.keyId: KeyboardCode.VKEY_RETURN,
  // VKEY_SHIFT = 0x10;
  LogicalKeyboardKey.shift.keyId: KeyboardCode.VKEY_SHIFT,
  // VKEY_CONTROL = 0x11;
  LogicalKeyboardKey.control.keyId: KeyboardCode.VKEY_CONTROL,
  // VKEY_MENU = 0x12;
  LogicalKeyboardKey.alt.keyId: KeyboardCode.VKEY_MENU,
  // VKEY_PAUSE = 0x13;
  LogicalKeyboardKey.pause.keyId: KeyboardCode.VKEY_PAUSE,
  // VKEY_CAPITAL = 0x14;
  LogicalKeyboardKey.capsLock.keyId: KeyboardCode.VKEY_CAPITAL,
  // VKEY_KANA = 0x15;
  // NOTE: not sure if it is an exact match.
  // other candidates:
  // - LogicalKeyboardKey.hiragana
  // - LogicalKeyboardKey.katakana
  LogicalKeyboardKey.hiraganaKatakana.keyId: KeyboardCode.VKEY_KANA,
  // VKEY_HANGUL = 0x15;
  LogicalKeyboardKey.hangulMode.keyId: KeyboardCode.VKEY_HANGUL,
  // VKEY_JUNJA = 0x17;
  LogicalKeyboardKey.junjaMode.keyId: KeyboardCode.VKEY_JUNJA,
  // VKEY_FINAL = 0x18;
  LogicalKeyboardKey.finalMode.keyId: KeyboardCode.VKEY_FINAL,
  // VKEY_HANJA = 0x19;
  LogicalKeyboardKey.hanjaMode.keyId: KeyboardCode.VKEY_HANJA,
  // VKEY_KANJI = 0x19;
  LogicalKeyboardKey.kanjiMode.keyId: KeyboardCode.VKEY_KANJI,
  // VKEY_ESCAPE = 0x1B;
  LogicalKeyboardKey.escape.keyId: KeyboardCode.VKEY_ESCAPE,
  // VKEY_CONVERT = 0x1C;
  LogicalKeyboardKey.convert.keyId: KeyboardCode.VKEY_CONVERT,
  // VKEY_NONCONVERT = 0x1D;
  LogicalKeyboardKey.nonConvert.keyId: KeyboardCode.VKEY_NONCONVERT,
  // VKEY_ACCEPT = 0x1E;
  LogicalKeyboardKey.accept.keyId: KeyboardCode.VKEY_ACCEPT,
  // VKEY_MODECHANGE = 0x1F;
  LogicalKeyboardKey.modeChange.keyId: KeyboardCode.VKEY_MODECHANGE,
  // VKEY_SPACE = 0x20;
  LogicalKeyboardKey.space.keyId: KeyboardCode.VKEY_SPACE,
  // VKEY_PRIOR = 0x21;
  LogicalKeyboardKey.pageUp.keyId: KeyboardCode.VKEY_PRIOR,
  // VKEY_NEXT = 0x22;
  LogicalKeyboardKey.pageDown.keyId: KeyboardCode.VKEY_NEXT,
  // VKEY_END = 0x23;
  LogicalKeyboardKey.end.keyId: KeyboardCode.VKEY_END,
  // VKEY_HOME = 0x24;
  LogicalKeyboardKey.home.keyId: KeyboardCode.VKEY_HOME,
  // VKEY_LEFT = 0x25;
  LogicalKeyboardKey.arrowLeft.keyId: KeyboardCode.VKEY_LEFT,
  // VKEY_UP = 0x26;
  LogicalKeyboardKey.arrowUp.keyId: KeyboardCode.VKEY_UP,
  // VKEY_RIGHT = 0x27;
  LogicalKeyboardKey.arrowRight.keyId: KeyboardCode.VKEY_RIGHT,
  // VKEY_DOWN = 0x28;
  LogicalKeyboardKey.arrowDown.keyId: KeyboardCode.VKEY_DOWN,
  // VKEY_SELECT = 0x29;
  LogicalKeyboardKey.select.keyId: KeyboardCode.VKEY_SELECT,
  // VKEY_PRINT = 0x2A;
  LogicalKeyboardKey.print.keyId: KeyboardCode.VKEY_PRINT,
  // VKEY_EXECUTE = 0x2B;
  LogicalKeyboardKey.execute.keyId: KeyboardCode.VKEY_EXECUTE,
  // VKEY_SNAPSHOT = 0x2C;
  LogicalKeyboardKey.printScreen.keyId: KeyboardCode.VKEY_SNAPSHOT,
  // VKEY_INSERT = 0x2D;
  LogicalKeyboardKey.insert.keyId: KeyboardCode.VKEY_INSERT,
  // VKEY_DELETE = 0x2E;
  LogicalKeyboardKey.delete.keyId: KeyboardCode.VKEY_DELETE,
  // VKEY_HELP = 0x2F;
  LogicalKeyboardKey.help.keyId: KeyboardCode.VKEY_HELP,
  // VKEY_0 = 0x30;
  LogicalKeyboardKey.digit0.keyId: KeyboardCode.VKEY_0,
  // VKEY_1 = 0x31;
  LogicalKeyboardKey.digit1.keyId: KeyboardCode.VKEY_1,
  // VKEY_2 = 0x32;
  LogicalKeyboardKey.digit2.keyId: KeyboardCode.VKEY_2,
  // VKEY_3 = 0x33;
  LogicalKeyboardKey.digit3.keyId: KeyboardCode.VKEY_3,
  // VKEY_4 = 0x34;
  LogicalKeyboardKey.digit4.keyId: KeyboardCode.VKEY_4,
  // VKEY_5 = 0x35;
  LogicalKeyboardKey.digit5.keyId: KeyboardCode.VKEY_5,
  // VKEY_6 = 0x36;
  LogicalKeyboardKey.digit6.keyId: KeyboardCode.VKEY_6,
  // VKEY_7 = 0x37;
  LogicalKeyboardKey.digit7.keyId: KeyboardCode.VKEY_7,
  // VKEY_8 = 0x38;
  LogicalKeyboardKey.digit8.keyId: KeyboardCode.VKEY_8,
  // VKEY_9 = 0x39;
  LogicalKeyboardKey.digit9.keyId: KeyboardCode.VKEY_9,
  // VKEY_A = 0x41;
  LogicalKeyboardKey.keyA.keyId: KeyboardCode.VKEY_A,
  // VKEY_B = 0x42;
  LogicalKeyboardKey.keyB.keyId: KeyboardCode.VKEY_B,
  // VKEY_C = 0x43;
  LogicalKeyboardKey.keyC.keyId: KeyboardCode.VKEY_C,
  // VKEY_D = 0x44;
  LogicalKeyboardKey.keyD.keyId: KeyboardCode.VKEY_D,
  // VKEY_E = 0x45;
  LogicalKeyboardKey.keyE.keyId: KeyboardCode.VKEY_E,
  // VKEY_F = 0x46;
  LogicalKeyboardKey.keyF.keyId: KeyboardCode.VKEY_F,
  // VKEY_G = 0x47;
  LogicalKeyboardKey.keyG.keyId: KeyboardCode.VKEY_G,
  // VKEY_H = 0x48;
  LogicalKeyboardKey.keyH.keyId: KeyboardCode.VKEY_H,
  // VKEY_I = 0x49;
  LogicalKeyboardKey.keyI.keyId: KeyboardCode.VKEY_I,
  // VKEY_J = 0x4A;
  LogicalKeyboardKey.keyJ.keyId: KeyboardCode.VKEY_J,
  // VKEY_K = 0x4B;
  LogicalKeyboardKey.keyK.keyId: KeyboardCode.VKEY_K,
  // VKEY_L = 0x4C;
  LogicalKeyboardKey.keyL.keyId: KeyboardCode.VKEY_L,
  // VKEY_M = 0x4D;
  LogicalKeyboardKey.keyM.keyId: KeyboardCode.VKEY_M,
  // VKEY_N = 0x4E;
  LogicalKeyboardKey.keyN.keyId: KeyboardCode.VKEY_N,
  // VKEY_O = 0x4F;
  LogicalKeyboardKey.keyO.keyId: KeyboardCode.VKEY_O,
  // VKEY_P = 0x50;
  LogicalKeyboardKey.keyP.keyId: KeyboardCode.VKEY_P,
  // VKEY_Q = 0x51;
  LogicalKeyboardKey.keyQ.keyId: KeyboardCode.VKEY_Q,
  // VKEY_R = 0x52;
  LogicalKeyboardKey.keyR.keyId: KeyboardCode.VKEY_R,
  // VKEY_S = 0x53;
  LogicalKeyboardKey.keyS.keyId: KeyboardCode.VKEY_S,
  // VKEY_T = 0x54;
  LogicalKeyboardKey.keyT.keyId: KeyboardCode.VKEY_T,
  // VKEY_U = 0x55;
  LogicalKeyboardKey.keyU.keyId: KeyboardCode.VKEY_U,
  // VKEY_V = 0x56;
  LogicalKeyboardKey.keyV.keyId: KeyboardCode.VKEY_V,
  // VKEY_W = 0x57;
  LogicalKeyboardKey.keyW.keyId: KeyboardCode.VKEY_W,
  // VKEY_X = 0x58;
  LogicalKeyboardKey.keyX.keyId: KeyboardCode.VKEY_X,
  // VKEY_Y = 0x59;
  LogicalKeyboardKey.keyY.keyId: KeyboardCode.VKEY_Y,
  // VKEY_Z = 0x5A;
  LogicalKeyboardKey.keyZ.keyId: KeyboardCode.VKEY_Z,
  // VKEY_LWIN = 0x5B;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.meta
  LogicalKeyboardKey.metaLeft.keyId: KeyboardCode.VKEY_LWIN,
  // VKEY_COMMAND = VKEY_LWIN; // Provide the Mac name for convenience.
  LogicalKeyboardKey.superKey.keyId: KeyboardCode.VKEY_LWIN,
  // VKEY_RWIN = 0x5C;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.meta
  LogicalKeyboardKey.metaRight.keyId: KeyboardCode.VKEY_RWIN,
  // VKEY_APPS = 0x5D;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.mediaApps
  LogicalKeyboardKey.appSwitch.keyId: KeyboardCode.VKEY_APPS,
  // VKEY_SLEEP = 0x5F;
  LogicalKeyboardKey.sleep.keyId: KeyboardCode.VKEY_SLEEP,
  // VKEY_NUMPAD0 = 0x60;
  LogicalKeyboardKey.numpad0.keyId: KeyboardCode.VKEY_NUMPAD0,
  // VKEY_NUMPAD1 = 0x61;
  LogicalKeyboardKey.numpad1.keyId: KeyboardCode.VKEY_NUMPAD1,
  // VKEY_NUMPAD2 = 0x62;
  LogicalKeyboardKey.numpad2.keyId: KeyboardCode.VKEY_NUMPAD2,
  // VKEY_NUMPAD3 = 0x63;
  LogicalKeyboardKey.numpad3.keyId: KeyboardCode.VKEY_NUMPAD3,
  // VKEY_NUMPAD4 = 0x64;
  LogicalKeyboardKey.numpad4.keyId: KeyboardCode.VKEY_NUMPAD4,
  // VKEY_NUMPAD5 = 0x65;
  LogicalKeyboardKey.numpad5.keyId: KeyboardCode.VKEY_NUMPAD5,
  // VKEY_NUMPAD6 = 0x66;
  LogicalKeyboardKey.numpad6.keyId: KeyboardCode.VKEY_NUMPAD6,
  // VKEY_NUMPAD7 = 0x67;
  LogicalKeyboardKey.numpad7.keyId: KeyboardCode.VKEY_NUMPAD7,
  // VKEY_NUMPAD8 = 0x68;
  LogicalKeyboardKey.numpad8.keyId: KeyboardCode.VKEY_NUMPAD8,
  // VKEY_NUMPAD9 = 0x69;
  LogicalKeyboardKey.numpad9.keyId: KeyboardCode.VKEY_NUMPAD9,
  // VKEY_MULTIPLY = 0x6A;
  LogicalKeyboardKey.numpadMultiply.keyId: KeyboardCode.VKEY_MULTIPLY,
  // VKEY_ADD = 0x6B;
  LogicalKeyboardKey.numpadAdd.keyId: KeyboardCode.VKEY_ADD,
  // VKEY_SEPARATOR = 0x6C;
  LogicalKeyboardKey.numpadEnter.keyId: KeyboardCode.VKEY_SEPARATOR,
  // VKEY_SUBTRACT = 0x6D;
  LogicalKeyboardKey.numpadSubtract.keyId: KeyboardCode.VKEY_SUBTRACT,
  // VKEY_DECIMAL = 0x6E;
  LogicalKeyboardKey.numpadDecimal.keyId: KeyboardCode.VKEY_DECIMAL,
  // VKEY_DIVIDE = 0x6F;
  LogicalKeyboardKey.numpadDivide.keyId: KeyboardCode.VKEY_DIVIDE,
  // VKEY_F1 = 0x70;
  LogicalKeyboardKey.f1.keyId: KeyboardCode.VKEY_F1,
  // VKEY_F2 = 0x71;
  LogicalKeyboardKey.f2.keyId: KeyboardCode.VKEY_F2,
  // VKEY_F3 = 0x72;
  LogicalKeyboardKey.f3.keyId: KeyboardCode.VKEY_F3,
  // VKEY_F4 = 0x73;
  LogicalKeyboardKey.f4.keyId: KeyboardCode.VKEY_F4,
  // VKEY_F5 = 0x74;
  LogicalKeyboardKey.f5.keyId: KeyboardCode.VKEY_F5,
  // VKEY_F6 = 0x75;
  LogicalKeyboardKey.f6.keyId: KeyboardCode.VKEY_F6,
  // VKEY_F7 = 0x76;
  LogicalKeyboardKey.f7.keyId: KeyboardCode.VKEY_F7,
  // VKEY_F8 = 0x77;
  LogicalKeyboardKey.f8.keyId: KeyboardCode.VKEY_F8,
  // VKEY_F9 = 0x78;
  LogicalKeyboardKey.f9.keyId: KeyboardCode.VKEY_F9,
  // VKEY_F10 = 0x79;
  LogicalKeyboardKey.f10.keyId: KeyboardCode.VKEY_F10,
  // VKEY_F11 = 0x7A;
  LogicalKeyboardKey.f11.keyId: KeyboardCode.VKEY_F11,
  // VKEY_F12 = 0x7B;
  LogicalKeyboardKey.f12.keyId: KeyboardCode.VKEY_F12,
  // VKEY_F13 = 0x7C;
  LogicalKeyboardKey.f13.keyId: KeyboardCode.VKEY_F13,
  // VKEY_F14 = 0x7D;
  LogicalKeyboardKey.f14.keyId: KeyboardCode.VKEY_F14,
  // VKEY_F15 = 0x7E;
  LogicalKeyboardKey.f15.keyId: KeyboardCode.VKEY_F15,
  // VKEY_F16 = 0x7F;
  LogicalKeyboardKey.f16.keyId: KeyboardCode.VKEY_F16,
  // VKEY_F17 = 0x80;
  LogicalKeyboardKey.f17.keyId: KeyboardCode.VKEY_F17,
  // VKEY_F18 = 0x81;
  LogicalKeyboardKey.f18.keyId: KeyboardCode.VKEY_F18,
  // VKEY_F19 = 0x82;
  LogicalKeyboardKey.f19.keyId: KeyboardCode.VKEY_F19,
  // VKEY_F20 = 0x83;
  LogicalKeyboardKey.f20.keyId: KeyboardCode.VKEY_F20,
  // VKEY_F21 = 0x84;
  LogicalKeyboardKey.f21.keyId: KeyboardCode.VKEY_F21,
  // VKEY_F22 = 0x85;
  LogicalKeyboardKey.f22.keyId: KeyboardCode.VKEY_F22,
  // VKEY_F23 = 0x86;
  LogicalKeyboardKey.f23.keyId: KeyboardCode.VKEY_F23,
  // VKEY_F24 = 0x87;
  LogicalKeyboardKey.f24.keyId: KeyboardCode.VKEY_F24,
  // VKEY_NUMLOCK = 0x90;
  LogicalKeyboardKey.numLock.keyId: KeyboardCode.VKEY_NUMLOCK,
  // VKEY_SCROLL = 0x91;
  LogicalKeyboardKey.scrollLock.keyId: KeyboardCode.VKEY_SCROLL,
  // VKEY_LSHIFT = 0xA0;
  LogicalKeyboardKey.shiftLeft.keyId: KeyboardCode.VKEY_LSHIFT,
  // VKEY_RSHIFT = 0xA1;
  LogicalKeyboardKey.shiftRight.keyId: KeyboardCode.VKEY_RSHIFT,
  // VKEY_LCONTROL = 0xA2;
  LogicalKeyboardKey.controlLeft.keyId: KeyboardCode.VKEY_LCONTROL,
  // VKEY_RCONTROL = 0xA3;
  LogicalKeyboardKey.controlRight.keyId: KeyboardCode.VKEY_RCONTROL,
  // VKEY_LMENU = 0xA4;
  LogicalKeyboardKey.altLeft.keyId: KeyboardCode.VKEY_LMENU,
  // VKEY_RMENU = 0xA5;
  LogicalKeyboardKey.altRight.keyId: KeyboardCode.VKEY_RMENU,
  // VKEY_BROWSER_BACK = 0xA6;
  LogicalKeyboardKey.browserBack.keyId: KeyboardCode.VKEY_BROWSER_BACK,
  // VKEY_BROWSER_FORWARD = 0xA7;
  LogicalKeyboardKey.browserForward.keyId: KeyboardCode.VKEY_BROWSER_FORWARD,
  // VKEY_BROWSER_REFRESH = 0xA8;
  LogicalKeyboardKey.browserRefresh.keyId: KeyboardCode.VKEY_BROWSER_REFRESH,
  // VKEY_BROWSER_STOP = 0xA9;
  LogicalKeyboardKey.browserStop.keyId: KeyboardCode.VKEY_BROWSER_STOP,
  // VKEY_BROWSER_SEARCH = 0xAA;
  LogicalKeyboardKey.browserSearch.keyId: KeyboardCode.VKEY_BROWSER_SEARCH,
  // VKEY_BROWSER_FAVORITES = 0xAB;
  LogicalKeyboardKey.browserFavorites.keyId: KeyboardCode.VKEY_BROWSER_FAVORITES,
  // VKEY_BROWSER_HOME = 0xAC;
  LogicalKeyboardKey.browserHome.keyId: KeyboardCode.VKEY_BROWSER_HOME,
  // VKEY_VOLUME_MUTE = 0xAD;
  LogicalKeyboardKey.audioVolumeMute.keyId: KeyboardCode.VKEY_VOLUME_MUTE,
  // VKEY_VOLUME_DOWN = 0xAE;
  LogicalKeyboardKey.audioVolumeDown.keyId: KeyboardCode.VKEY_VOLUME_DOWN,
  // VKEY_VOLUME_UP = 0xAF;
  LogicalKeyboardKey.audioVolumeUp.keyId: KeyboardCode.VKEY_VOLUME_UP,
  // VKEY_MEDIA_NEXT_TRACK = 0xB0;
  LogicalKeyboardKey.mediaTrackNext.keyId: KeyboardCode.VKEY_MEDIA_NEXT_TRACK,
  // VKEY_MEDIA_PREV_TRACK = 0xB1;
  LogicalKeyboardKey.mediaTrackPrevious.keyId: KeyboardCode.VKEY_MEDIA_PREV_TRACK,
  // VKEY_MEDIA_STOP = 0xB2;
  LogicalKeyboardKey.mediaStop.keyId: KeyboardCode.VKEY_MEDIA_STOP,
  // VKEY_MEDIA_PLAY_PAUSE = 0xB3;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.mediaPause
  LogicalKeyboardKey.mediaPlayPause.keyId: KeyboardCode.VKEY_MEDIA_PLAY_PAUSE,
  // VKEY_MEDIA_LAUNCH_MAIL = 0xB4;
  LogicalKeyboardKey.launchMail.keyId: KeyboardCode.VKEY_MEDIA_LAUNCH_MAIL,
  // VKEY_MEDIA_LAUNCH_MEDIA_SELECT = 0xB5;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.launchMusicPlayer
  LogicalKeyboardKey.launchMediaPlayer.keyId: KeyboardCode.VKEY_MEDIA_LAUNCH_MEDIA_SELECT,
  // VKEY_MEDIA_LAUNCH_APP1 = 0xB6;
  LogicalKeyboardKey.launchApplication1.keyId: KeyboardCode.VKEY_MEDIA_LAUNCH_APP1,
  // VKEY_MEDIA_LAUNCH_APP2 = 0xB7;
  LogicalKeyboardKey.launchApplication2.keyId: KeyboardCode.VKEY_MEDIA_LAUNCH_APP2,
  // VKEY_OEM_1 = 0xBA;
  LogicalKeyboardKey.colon.keyId: KeyboardCode.VKEY_OEM_1,
  // VKEY_OEM_PLUS = 0xBB;
  LogicalKeyboardKey.add.keyId: KeyboardCode.VKEY_OEM_PLUS,
  // VKEY_OEM_COMMA = 0xBC;
  LogicalKeyboardKey.comma.keyId: KeyboardCode.VKEY_OEM_COMMA,
  // VKEY_OEM_MINUS = 0xBD;
  LogicalKeyboardKey.minus.keyId: KeyboardCode.VKEY_OEM_MINUS,
  // VKEY_OEM_PERIOD = 0xBE;
  LogicalKeyboardKey.period.keyId: KeyboardCode.VKEY_OEM_PERIOD,
  // VKEY_OEM_2 = 0xBF;
  LogicalKeyboardKey.slash.keyId: KeyboardCode.VKEY_OEM_2,
  // VKEY_OEM_3 = 0xC0;
  LogicalKeyboardKey.backquote.keyId: KeyboardCode.VKEY_OEM_3,
  // VKEY_OEM_4 = 0xDB;
  LogicalKeyboardKey.bracketLeft.keyId: KeyboardCode.VKEY_OEM_4,
  // VKEY_OEM_5 = 0xDC;
  LogicalKeyboardKey.backslash.keyId: KeyboardCode.VKEY_OEM_5,
  // VKEY_OEM_6 = 0xDD;
  LogicalKeyboardKey.bracketRight.keyId: KeyboardCode.VKEY_OEM_6,
  // VKEY_OEM_7 = 0xDE;
  LogicalKeyboardKey.quoteSingle.keyId: KeyboardCode.VKEY_OEM_7,
  // VKEY_OEM_8 = 0xDF;
  //// NOTE: unknown

  // VKEY_OEM_102 = 0xE2;
  //// NOTE: unknown

  // VKEY_OEM_103 = 0xE3; // GTV KEYCODE_MEDIA_REWIND
  LogicalKeyboardKey.mediaRewind.keyId: KeyboardCode.VKEY_OEM_103,
  // VKEY_OEM_104 = 0xE4; // GTV KEYCODE_MEDIA_FAST_FORWARD
  LogicalKeyboardKey.mediaFastForward.keyId: KeyboardCode.VKEY_OEM_104,
  // VKEY_PROCESSKEY = 0xE5;
  // Not sure.
  LogicalKeyboardKey.process.keyId: KeyboardCode.VKEY_PROCESSKEY,
  // VKEY_PACKET = 0xE7;
  //// NOTE: no match

  // VKEY_DBE_SBCSCHAR = 0xF3;
  // NOTE: not sure
  LogicalKeyboardKey.zenkakuHankaku.keyId: KeyboardCode.VKEY_PROCESSKEY,
  // VKEY_DBE_DBCSCHAR = 0xF4;
  // NOTE: not sure
  LogicalKeyboardKey.zenkakuHankaku.keyId: KeyboardCode.VKEY_PROCESSKEY,
  // VKEY_ATTN = 0xF6;
  LogicalKeyboardKey.attn.keyId: KeyboardCode.VKEY_ATTN,
  // VKEY_CRSEL = 0xF7;
  LogicalKeyboardKey.crSel.keyId: KeyboardCode.VKEY_CRSEL,
  // VKEY_EXSEL = 0xF8;
  LogicalKeyboardKey.exSel.keyId: KeyboardCode.VKEY_EXSEL,
  // VKEY_EREOF = 0xF9;
  LogicalKeyboardKey.eraseEof.keyId: KeyboardCode.VKEY_EREOF,
  // VKEY_PLAY = 0xFA;
  // NOTE: not sure if it is an exact match.
  // another candidate:
  //   LogicalKeyboardKey.mediaPlay
  LogicalKeyboardKey.play.keyId: KeyboardCode.VKEY_PLAY,
  // VKEY_ZOOM = 0xFB;
  // NOTE: not sure if it is an exact match.
  // other candidates:
  // - LogicalKeyboardKey.zoomIn
  // - LogicalKeyboardKey.zoomOut
  LogicalKeyboardKey.zoomToggle.keyId: KeyboardCode.VKEY_ZOOM,
  // VKEY_NONAME = 0xFC;
  //// NOTE: no match

  // VKEY_PA1 = 0xFD;
  //// NOTE: no match

  // VKEY_OEM_CLEAR = 0xFE;
  LogicalKeyboardKey.clear.keyId: KeyboardCode.VKEY_OEM_CLEAR,
  // VKEY_UNKNOWN = 0;
  //// NOTE: no match

  // VKEY_WLAN = 0x97;
  //// NOTE: no match

  // VKEY_POWER = 0x98;
  LogicalKeyboardKey.power.keyId: KeyboardCode.VKEY_POWER,
  // VKEY_BRIGHTNESS_DOWN = 0xD8;
  LogicalKeyboardKey.brightnessDown.keyId: KeyboardCode.VKEY_BRIGHTNESS_DOWN,
  // VKEY_BRIGHTNESS_UP = 0xD9;
  LogicalKeyboardKey.brightnessUp.keyId: KeyboardCode.VKEY_BRIGHTNESS_UP,
  // VKEY_KBD_BRIGHTNESS_DOWN = 0xDA;
  LogicalKeyboardKey.brightnessDown.keyId: KeyboardCode.VKEY_KBD_BRIGHTNESS_DOWN,
  // VKEY_KBD_BRIGHTNESS_UP = 0xE8;
  LogicalKeyboardKey.brightnessUp.keyId: KeyboardCode.VKEY_KBD_BRIGHTNESS_UP,
  // VKEY_ALTGR = 0xE1;
  LogicalKeyboardKey.altGraph.keyId: KeyboardCode.VKEY_ALTGR,
  // VKEY_COMPOSE = 0xE6;
  LogicalKeyboardKey.compose.keyId: KeyboardCode.VKEY_COMPOSE,
};
