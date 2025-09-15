// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-FileCopyrightText: Copyright 2015 The Chromium Embedded Framework Authors. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

// This file is based on https://bitbucket.org/chromiumembedded/cef/src/4664/tests/cefclient/browser/browser_window_osr_gtk.cc

import 'package:flutter/services.dart';

import 'constants.dart';
import 'types/keyboard_code_enum.dart';

KeyboardCode getWindowsKeyCode(LogicalKeyboardKey key) =>
    logicalKeyToKeyCodeMap[key.keyId] ?? KeyboardCode.VKEY_UNKNOWN;

KeyboardCode getWindowsKeyCodeWithoutLocation(KeyboardCode windowsKeyCode) {
  switch (windowsKeyCode) {
    case KeyboardCode.VKEY_LCONTROL:
    case KeyboardCode.VKEY_RCONTROL:
      return KeyboardCode.VKEY_CONTROL;
    case KeyboardCode.VKEY_LSHIFT:
    case KeyboardCode.VKEY_RSHIFT:
      return KeyboardCode.VKEY_SHIFT;
    case KeyboardCode.VKEY_LMENU:
    case KeyboardCode.VKEY_RMENU:
      return KeyboardCode.VKEY_MENU;
    default:
      return windowsKeyCode;
  }
}

// From content/browser/renderer_host/input/web_input_event_builders_gtk.cc.
// Gets the corresponding control character of a specified key code. See:
// http://en.wikipedia.org/wiki/Control_characters
// We emulate Windows behavior here.
int getControlCharacter(KeyboardCode windowsKeyCode, bool shift) {
  if (windowsKeyCode.code >= KeyboardCode.VKEY_A.code && windowsKeyCode.code <= KeyboardCode.VKEY_Z.code) {
    // ctrl-A ~ ctrl-Z map to \x01 ~ \x1A
    return windowsKeyCode.code - KeyboardCode.VKEY_A.code + 1;
  }
  if (shift) {
    // following graphics chars require shift key to input.
    switch (windowsKeyCode) {
      // ctrl-@ maps to \x00 (Null byte)
      case KeyboardCode.VKEY_2:
        return 0;
      // ctrl-^ maps to \x1E (Record separator, Information separator two)
      case KeyboardCode.VKEY_6:
        return 0x1E;
      // ctrl-_ maps to \x1F (Unit separator, Information separator one)
      case KeyboardCode.VKEY_OEM_MINUS:
        return 0x1F;
      // Returns 0 for all other keys to avoid inputting unexpected chars.
      default:
        return 0;
    }
  } else {
    switch (windowsKeyCode) {
      // ctrl-[ maps to \x1B (Escape)
      case KeyboardCode.VKEY_OEM_4:
        return 0x1B;
      // ctrl-\ maps to \x1C (File separator, Information separator four)
      case KeyboardCode.VKEY_OEM_5:
        return 0x1C;
      // ctrl-] maps to \x1D (Group separator, Information separator three)
      case KeyboardCode.VKEY_OEM_6:
        return 0x1D;
      // ctrl-Enter maps to \x0A (Line feed)
      case KeyboardCode.VKEY_RETURN:
        return 0x0A;
      // Returns 0 for all other keys to avoid inputting unexpected chars.
      default:
        return 0;
    }
  }
}
