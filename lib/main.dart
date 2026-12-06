import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app.dart';
import 'core/network/connectivity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Background audio + lock-screen controls. Initialization is safe to run
  // on every platform; failure never blocks the app from starting.
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'app.qithara.audio',
      androidNotificationChannelName: 'QITHARA audio',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    );
  } on Exception {
    // Background audio unavailable (e.g., tests); foreground playback still works.
  }

  runApp(
    ProviderScope(
      overrides: <Override>[
        connectivityServiceProvider
            .overrideWithValue(ConnectivityService(Connectivity())),
      ],
      child: const QitharaApp(),
    ),
  );
}
