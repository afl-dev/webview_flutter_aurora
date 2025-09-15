// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'package:flutter/foundation.dart';

@immutable
class JavaScriptResult {
  final bool wasExecuted;
  final bool isException;
  final String result;
  final bool isUndefined;

  const JavaScriptResult({
    required this.wasExecuted,
    required this.isException,
    required this.result,
    required this.isUndefined,
  });
}
