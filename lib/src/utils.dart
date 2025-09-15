// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'package:flutter/services.dart';

/// Helper function corresponding to the following logic in
/// BrowserWindowOsrGtk::KeyEvent in cefclient's browser_window_osr_gtk.cc:
/// ```
/// (event->keyval >= GDK_KP_Space && event->keyval <= GDK_KP_9)
/// ```
bool isNumpadKey(LogicalKeyboardKey key) {
  // TODO(Ino): PhysicalKeyboardKey is better?

  return (
      // GDK_KP_Space 0xff80
      // GDK_KP_Tab 0xff89

      // GDK_KP_Enter 0xff8d
      key == LogicalKeyboardKey.numpadEnter ||

          // GDK_KP_F1 0xff91
          // GDK_KP_F2 0xff92
          // GDK_KP_F3 0xff93
          // GDK_KP_F4 0xff94
          // GDK_KP_Home 0xff95
          // GDK_KP_Left 0xff96
          // GDK_KP_Up 0xff97
          // GDK_KP_Right 0xff98
          // GDK_KP_Down 0xff99
          // GDK_KP_Prior 0xff9a
          // GDK_KP_Page_Up 0xff9a
          // GDK_KP_Next 0xff9b
          // GDK_KP_Page_Down 0xff9b
          // GDK_KP_End 0xff9c
          // GDK_KP_Begin 0xff9d
          // GDK_KP_Insert 0xff9e
          // GDK_KP_Delete 0xff9f

          // GDK_KP_Equal 0xffbd
          key == LogicalKeyboardKey.numpadEqual ||
          // GDK_KP_Multiply 0xffaa
          key == LogicalKeyboardKey.numpadMultiply ||
          // GDK_KP_Add 0xffab
          key == LogicalKeyboardKey.numpadAdd ||
          // GDK_KP_Separator 0xffac
          key == LogicalKeyboardKey.numpadEnter ||
          // GDK_KP_Subtract 0xffad
          key == LogicalKeyboardKey.numpadSubtract ||
          // GDK_KP_Decimal 0xffae
          key == LogicalKeyboardKey.numpadDecimal ||
          // GDK_KP_Divide 0xffaf
          key == LogicalKeyboardKey.numpadDivide ||
          // GDK_KP_0 0xffb0
          key == LogicalKeyboardKey.numpad0 ||
          // GDK_KP_1 0xffb1
          key == LogicalKeyboardKey.numpad1 ||
          // GDK_KP_2 0xffb2
          key == LogicalKeyboardKey.numpad2 ||
          // GDK_KP_3 0xffb3
          key == LogicalKeyboardKey.numpad3 ||
          // GDK_KP_4 0xffb4
          key == LogicalKeyboardKey.numpad4 ||
          // GDK_KP_5 0xffb5
          key == LogicalKeyboardKey.numpad5 ||
          // GDK_KP_6 0xffb6
          key == LogicalKeyboardKey.numpad6 ||
          // GDK_KP_7 0xffb7
          key == LogicalKeyboardKey.numpad7 ||
          // GDK_KP_8 0xffb8
          key == LogicalKeyboardKey.numpad8 ||
          // GDK_KP_9 0xffb9
          key == LogicalKeyboardKey.numpad9);
}
