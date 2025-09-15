// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// Utility class for managing named JavaScript channels and forwarding incoming
/// messages on the correct channel.
class JavascriptChannelRegistry {
  /// Constructs a [JavascriptChannelRegistry] initializing it with the given
  /// set of [JavaScriptChannelParams]s.
  JavascriptChannelRegistry(Set<JavaScriptChannelParams>? channels) {
    updateJavaScriptChannelsFromSet(channels);
  }

  /// Maps a channel name to a channel.
  final Map<String, JavaScriptChannelParams> channels = <String, JavaScriptChannelParams>{};

  /// Invoked when a JavaScript channel message is received.
  void onJavaScriptChannelMessage(String channel, String message) {
    final JavaScriptChannelParams? javascriptChannel = channels[channel];

    if (javascriptChannel == null) {
      throw ArgumentError('No channel registered with name $channel.');
    }

    javascriptChannel.onMessageReceived(JavaScriptMessage(message: message));
  }

  /// Updates the set of [JavaScriptChannelParams]s with the new set.
  void updateJavaScriptChannelsFromSet(Set<JavaScriptChannelParams>? channels) {
    this.channels.clear();
    if (channels == null) {
      return;
    }

    for (final JavaScriptChannelParams channel in channels) {
      this.channels[channel.name] = channel;
    }
  }
}
