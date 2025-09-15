// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-FileCopyrightText: Copyright 2014 Marshall A. Greenblatt. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

// This file is based on  https://bitbucket.org/chromiumembedded/cef/src/4664/include/internal/cef_types.h
// and translates some of the CEF types defined in it into Dart.

// Translation of cef_event_flags_t
///
/// Supported event bit flags.
///
enum CefEventFlags {
  EVENTFLAG_NONE(0),
  EVENTFLAG_CAPS_LOCK_ON(1 << 0),
  EVENTFLAG_SHIFT_DOWN(1 << 1),
  EVENTFLAG_CONTROL_DOWN(1 << 2),
  EVENTFLAG_ALT_DOWN(1 << 3),
  EVENTFLAG_LEFT_MOUSE_BUTTON(1 << 4),
  EVENTFLAG_MIDDLE_MOUSE_BUTTON(1 << 5),
  EVENTFLAG_RIGHT_MOUSE_BUTTON(1 << 6),
  // Mac OS-X command key.
  EVENTFLAG_COMMAND_DOWN(1 << 7),
  EVENTFLAG_NUM_LOCK_ON(1 << 8),
  EVENTFLAG_IS_KEY_PAD(1 << 9),
  EVENTFLAG_IS_LEFT(1 << 10),
  EVENTFLAG_IS_RIGHT(1 << 11),
  EVENTFLAG_ALTER_DOWN(1 << 12),
  EVENTFLAG_IS_REPEAT(1 << 13);

  final int value;
  const CefEventFlags(this.value);
}
