import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:path_provider/path_provider.dart';

/// Task 4.8 — wraps the `audioplayers` plugin behind a bytes-in
/// interface, same seam reasoning as [AudioRecorderSource]. A priority
/// voice message's audio needs the login token to download
/// (`GET /messages/{id}/audio` — messaging_contract.md is explicit that
/// "a plain audio player URL will not work"), so it's always fetched as
/// bytes through the normal `ApiClient` first, never handed to the
/// plugin as a bare URL.
abstract class AudioPlayerSource {
  /// Writes [bytes] to a temp file and starts playback from it.
  Future<void> playBytes(Uint8List bytes);

  Future<void> stop();

  /// Fires once when the current playback finishes on its own (not via
  /// [stop]).
  Stream<void> get onComplete;

  void dispose();
}

class AudioplayersSource implements AudioPlayerSource {
  final ap.AudioPlayer _player = ap.AudioPlayer();
  // Bug fix (SEC-28, Sarim's 23 Nov security review): [playBytes] writes
  // the decrypted voice message to a new, uniquely-named temp file every
  // single time it's called (so a received message can be replayed
  // without re-downloading), but nothing ever deleted that file — each
  // playback left one more `humsafar_playback_*.m4a` sitting in temp
  // storage indefinitely. Tracking the current one here so it can be
  // removed (a) before the next playback starts, (b) when playback
  // finishes on its own, (c) on an explicit [stop], and (d) on
  // [dispose] — covers every path this file's lifetime can end on.
  String? _currentPlaybackPath;

  AudioplayersSource() {
    _player.onPlayerComplete.listen((_) => _deleteCurrentPlaybackFile());
  }

  @override
  Future<void> playBytes(Uint8List bytes) async {
    _deleteCurrentPlaybackFile();
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/humsafar_playback_${DateTime.now().microsecondsSinceEpoch}.m4a';
    await File(path).writeAsBytes(bytes);
    _currentPlaybackPath = path;
    await _player.play(ap.DeviceFileSource(path));
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _deleteCurrentPlaybackFile();
  }

  void _deleteCurrentPlaybackFile() {
    final path = _currentPlaybackPath;
    _currentPlaybackPath = null;
    if (path == null) return;
    try {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    } catch (_) {
      // Best-effort: a failed delete shouldn't crash playback or
      // disposal — worst case this one file is left behind, not a
      // regression from today's "never deleted" baseline.
    }
  }

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  void dispose() {
    _deleteCurrentPlaybackFile();
    _player.dispose();
  }
}
