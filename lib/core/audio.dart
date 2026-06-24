import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Korean text-to-speech wrapper (replaces the MVP's Web Speech API).
class Speech {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> init() async {
    try {
      await _tts.setLanguage('ko-KR');
      await _tts.setSpeechRate(0.45); // gentle pace for kids
      await _tts.setPitch(1.1);
      await _tts.awaitSpeakCompletion(false);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      if (!_ready) await init();
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// A single oscillator voice for the synth (mirrors the JS `tone()` args).
class Tone {
  final double freq;
  final double dur;
  final String type; // 'sine' | 'square' | 'triangle'
  final double delay;
  final double gain;
  const Tone(this.freq, this.dur,
      {this.type = 'sine', this.delay = 0, this.gain = 0.12});
}

/// Sound effects synthesized to in-memory WAV and played via audioplayers.
/// Reproduces the MVP's good()/bad()/ding() Web Audio beeps with no asset files.
class SoundFx {
  static const int _sampleRate = 22050;
  final AudioPlayer _player = AudioPlayer(playerId: 'sfx');

  Future<void> init() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}
  }

  Future<void> _playTones(List<Tone> tones) async {
    try {
      final bytes = _synth(tones);
      await _player.stop();
      await _player.play(BytesSource(bytes, mimeType: 'audio/wav'),
          volume: 1.0);
    } catch (_) {}
  }

  void good() => _playTones(const [
        Tone(660, 0.12),
        Tone(880, 0.16, delay: 0.1),
      ]);

  void bad() => _playTones(const [
        Tone(200, 0.18, type: 'square', gain: 0.08),
      ]);

  void ding() => _playTones(const [
        Tone(523, 0.12, type: 'triangle'),
        Tone(784, 0.14, type: 'triangle', delay: 0.09),
        Tone(1046, 0.2, type: 'triangle', delay: 0.18),
      ]);

  void tap([double freq = 520]) =>
      _playTones([Tone(freq, 0.08)]);

  /// Build a 16-bit PCM mono WAV mixing all tones with exponential decay
  /// envelopes (matching Web Audio's exponentialRampToValueAtTime).
  Uint8List _synth(List<Tone> tones) {
    double total = 0;
    for (final t in tones) {
      total = math.max(total, t.delay + t.dur);
    }
    final n = (total * _sampleRate).ceil() + 1;
    final samples = Float64List(n);

    for (final t in tones) {
      final startN = (t.delay * _sampleRate).floor();
      final durN = (t.dur * _sampleRate).floor();
      for (int i = 0; i < durN; i++) {
        final idx = startN + i;
        if (idx >= n) break;
        final tau = i / _sampleRate;
        // exponential decay from gain -> ~0.0001 across the duration
        final env = t.gain * math.pow(0.0001 / t.gain, tau / t.dur);
        final phase = 2 * math.pi * t.freq * tau;
        double w;
        switch (t.type) {
          case 'square':
            w = math.sin(phase) >= 0 ? 1.0 : -1.0;
            break;
          case 'triangle':
            w = math.asin(math.sin(phase)) * 2 / math.pi;
            break;
          default: // sine
            w = math.sin(phase);
        }
        samples[idx] += env * w;
      }
    }

    // Convert to 16-bit PCM with WAV header.
    final dataBytes = n * 2;
    final out = BytesBuilder();
    void str(String s) => out.add(s.codeUnits);
    void u32(int v) => out.add([
          v & 0xFF,
          (v >> 8) & 0xFF,
          (v >> 16) & 0xFF,
          (v >> 24) & 0xFF
        ]);
    void u16(int v) => out.add([v & 0xFF, (v >> 8) & 0xFF]);

    str('RIFF');
    u32(36 + dataBytes);
    str('WAVE');
    str('fmt ');
    u32(16); // PCM chunk size
    u16(1); // PCM
    u16(1); // mono
    u32(_sampleRate);
    u32(_sampleRate * 2); // byte rate
    u16(2); // block align
    u16(16); // bits per sample
    str('data');
    u32(dataBytes);
    final pcm = Uint8List(dataBytes);
    final pd = ByteData.view(pcm.buffer);
    for (int i = 0; i < n; i++) {
      var v = samples[i];
      if (v > 1) v = 1;
      if (v < -1) v = -1;
      pd.setInt16(i * 2, (v * 32767).round(), Endian.little);
    }
    out.add(pcm);
    return out.toBytes();
  }
}

/// Global service singletons (initialized in main()).
final Speech speech = Speech();
final SoundFx sfx = SoundFx();
