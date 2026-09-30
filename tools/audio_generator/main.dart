import 'dart:io';
import 'dart:math';

const sampleRate = 44100;
const outputDir = 'flutter_app/assets/audio';

void main() {
  final dir = Directory(outputDir);
  if (!dir.existsSync()) dir.createSync(recursive: true);

  final sounds = <String, SoundDef>{

    // ── UI Events ───────────────────────────────────────
    'ui_click': SoundDef(
      desc: 'Clean soft click',
      layers: [LayerDef.sine(800, 0.3, 60)],
    ),
    'ui_back': SoundDef(
      desc: 'Slight downward pitch',
      layers: [
        LayerDef.sine(500, 0.3, 60, pitchEnd: 350),
      ],
    ),
    'ui_open': SoundDef(
      desc: 'Rising confirmation',
      layers: [LayerDef.sine(600, 0.25, 100, pitchEnd: 900)],
    ),
    'ui_close': SoundDef(
      desc: 'Falling close',
      layers: [LayerDef.sine(900, 0.25, 80, pitchEnd: 600)],
    ),

    // ── Gameplay Events ──────────────────────────────────
    'number_placed': SoundDef(
      desc: 'Clean positive placement',
      layers: [LayerDef.sine(880, 0.2, 80)],
    ),
    'number_wrong': SoundDef(
      desc: 'Soft error buzz',
      layers: [LayerDef.triangle(250, 0.15, 150)],
    ),
    'note_placed': SoundDef(
      desc: 'Light pencil mark',
      layers: [LayerDef.sine(1200, 0.12, 40)],
    ),
    'note_removed': SoundDef(
      desc: 'Very light remove',
      layers: [LayerDef.sine(600, 0.08, 30)],
    ),
    'row_completed': SoundDef(
      desc: 'Ascending arpeggio',
      layers: [
        LayerDef.sine(523, 0.2, 100),
        LayerDef.sine(659, 0.2, 100, delayMs: 100),
        LayerDef.sine(784, 0.2, 150, delayMs: 200),
      ],
    ),
    'column_completed': SoundDef(
      desc: 'Same as row',
      layers: [
        LayerDef.sine(523, 0.2, 100),
        LayerDef.sine(659, 0.2, 100, delayMs: 100),
        LayerDef.sine(784, 0.2, 150, delayMs: 200),
      ],
    ),
    'subgrid_completed': SoundDef(
      desc: 'Rich chord',
      layers: [
        LayerDef.sine(523, 0.15, 400),
        LayerDef.sine(659, 0.15, 400),
        LayerDef.sine(784, 0.15, 400),
      ],
    ),
    'digit_completed': SoundDef(
      desc: 'Two-note ascending',
      layers: [
        LayerDef.sine(784, 0.2, 200),
        LayerDef.sine(1047, 0.25, 350, delayMs: 200),
      ],
    ),
    'puzzle_completed': SoundDef(
      desc: 'Victory fanfare',
      layers: [
        LayerDef.sine(523, 0.25, 250),
        LayerDef.sine(659, 0.25, 250, delayMs: 200),
        LayerDef.sine(784, 0.25, 300, delayMs: 400),
        LayerDef.sine(1047, 0.3, 400, delayMs: 600),
        LayerDef.sine(1319, 0.35, 600, delayMs: 900),
      ],
    ),

    // ── Progression Events ──────────────────────────────
    'level_up': SoundDef(
      desc: 'Ascending power-up',
      layers: [
        LayerDef.sine(523, 0.25, 120),
        LayerDef.sine(659, 0.25, 120, delayMs: 120),
        LayerDef.sine(784, 0.25, 120, delayMs: 240),
        LayerDef.sine(1047, 0.3, 300, delayMs: 360),
      ],
    ),
    'mission_completed': SoundDef(
      desc: 'Clean mission done',
      layers: [
        LayerDef.sine(659, 0.25, 150),
        LayerDef.sine(784, 0.3, 300, delayMs: 150),
      ],
    ),
    'achievement_unlocked': SoundDef(
      desc: 'Fanfare achievement',
      layers: [
        LayerDef.sine(523, 0.2, 200),
        LayerDef.sine(659, 0.2, 200, delayMs: 150),
        LayerDef.sine(784, 0.25, 250, delayMs: 300),
        LayerDef.sine(1047, 0.3, 400, delayMs: 500),
      ],
    ),
    'reward_unlocked': SoundDef(
      desc: 'Sparkle reward',
      layers: [
        LayerDef.sine(1200, 0.15, 80),
        LayerDef.sine(1600, 0.15, 80, delayMs: 60),
        LayerDef.sine(2000, 0.15, 80, delayMs: 120),
        LayerDef.sine(2400, 0.2, 200, delayMs: 180),
      ],
    ),
    'cosmetic_unlocked': SoundDef(
      desc: 'Magical unlock sequence',
      layers: [
        LayerDef.sine(800, 0.15, 100),
        LayerDef.sine(1000, 0.15, 100, delayMs: 80),
        LayerDef.sine(1200, 0.15, 100, delayMs: 160),
        LayerDef.sine(1600, 0.2, 150, delayMs: 260),
        LayerDef.sine(2000, 0.25, 400, delayMs: 400),
      ],
    ),
    'streak_reward': SoundDef(
      desc: 'Streak collected',
      layers: [
        LayerDef.sine(440, 0.2, 120),
        LayerDef.sine(554, 0.2, 120, delayMs: 120),
        LayerDef.sine(659, 0.3, 300, delayMs: 240),
      ],
    ),
    'purchase_success': SoundDef(
      desc: 'Shop success',
      layers: [LayerDef.sine(784, 0.25, 150), LayerDef.sine(1047, 0.3, 200, delayMs: 150)],
    ),
    'purchase_fail': SoundDef(
      desc: 'Shop error buzz',
      layers: [LayerDef.triangle(200, 0.2, 300, pitchEnd: 150)],
    ),
    'daily_claim': SoundDef(
      desc: 'Daily reward claim',
      layers: [
        LayerDef.sine(659, 0.2, 100),
        LayerDef.sine(784, 0.25, 250, delayMs: 100),
      ],
    ),
    'hint_shown': SoundDef(
      desc: 'Soft ping hint',
      layers: [LayerDef.sine(1047, 0.15, 100)],
    ),
    'campaign_advance': SoundDef(
      desc: 'Campaign progress',
      layers: [
        LayerDef.sine(523, 0.2, 120),
        LayerDef.sine(659, 0.2, 120, delayMs: 120),
        LayerDef.sine(784, 0.3, 350, delayMs: 240),
      ],
    ),
  };

  for (final entry in sounds.entries) {
    final path = '$outputDir/${entry.key}.wav';
    generateWav(path, entry.value);
    print('  ✓ $path  (${entry.value.desc})');
  }

  print('\nDone — ${sounds.length} sounds generated in $outputDir/');
}

// ── WAV Generator ─────────────────────────────────────────

void generateWav(String path, SoundDef def) {
  final totalDurationMs = def.layers
      .map((l) => l.delayMs + l.durationMs)
      .reduce(max)
      .ceil();
  final totalSamples = (totalDurationMs * sampleRate / 1000).ceil();
  final buffer = List.filled(totalSamples, 0.0);

  for (final layer in def.layers) {
    final startSample = (layer.delayMs * sampleRate / 1000).ceil();
    final layerSamples = (layer.durationMs * sampleRate / 1000).ceil();

    for (int i = 0; i < layerSamples; i++) {
      final t = i / sampleRate;
      final pos = startSample + i;
      if (pos >= totalSamples) break;

      final freq = layer.pitchEnd != null
          ? layer.freq + (layer.pitchEnd! - layer.freq) * (i / layerSamples)
          : layer.freq;
      final amp = layer.amplitude * adsrEnvelope(i, layerSamples);
      buffer[pos] += amp * waveFunction(layer.waveType, t, freq);
    }
  }

  // Normalize to avoid clipping
  final maxAmp = buffer.map((v) => v.abs()).reduce(max);
  final norm = maxAmp > 1.0 ? 1.0 / maxAmp : 1.0;

  final bytes = BytesBuilder();
  // RIFF header
  bytes.add([0x52, 0x49, 0x46, 0x46]); // "RIFF"
  final dataSize = totalSamples * 2;
  bytes.add(_le32(36 + dataSize));
  bytes.add([0x57, 0x41, 0x56, 0x45]); // "WAVE"
  bytes.add([0x66, 0x6D, 0x74, 0x20]); // "fmt "
  bytes.add(_le32(16)); // chunk size
  bytes.add(_le16(1)); // PCM
  bytes.add(_le16(1)); // mono
  bytes.add(_le32(sampleRate));
  bytes.add(_le32(sampleRate * 2)); // byte rate
  bytes.add(_le16(2)); // block align
  bytes.add(_le16(16)); // bits per sample
  bytes.add([0x64, 0x61, 0x74, 0x61]); // "data"
  bytes.add(_le32(dataSize));
  for (final v in buffer) {
    final s = (v * norm * 32767).clamp(-32768, 32767).toInt();
    bytes.add(_le16(s));
  }
  File(path).writeAsBytesSync(bytes.toBytes());
}

double adsrEnvelope(int sample, int totalSamples) {
  final t = sample / totalSamples;
  // attack 5%, decay 10%, sustain 60%, release 25%
  if (t < 0.05) return t / 0.05;
  if (t < 0.15) return 1.0 - 0.4 * (t - 0.05) / 0.10;
  if (t < 0.75) return 0.6;
  return 0.6 * (1.0 - (t - 0.75) / 0.25);
}

double waveFunction(WaveType type, double t, double freq) {
  switch (type) {
    case WaveType.sine:
      return sin(2 * pi * freq * t);
    case WaveType.triangle:
      final p = freq * t;
      return 2.0 * (p - p.floor()) - 1.0;
    case WaveType.square:
      return sin(2 * pi * freq * t) >= 0 ? 1.0 : -1.0;
  }
}

List<int> _le32(int v) => [v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF];
List<int> _le16(int v) => [v & 0xFF, (v >> 8) & 0xFF];

// ── Data classes ─────────────────────────────────────────

enum WaveType { sine, triangle, square }

class SoundDef {
  final String desc;
  final List<LayerDef> layers;
  const SoundDef({required this.desc, required this.layers});
}

class LayerDef {
  final WaveType waveType;
  final double freq;
  final double amplitude;
  final double durationMs;
  final double delayMs;
  final double? pitchEnd;

  const LayerDef({
    required this.waveType,
    required this.freq,
    required this.amplitude,
    required this.durationMs,
    this.delayMs = 0,
    this.pitchEnd,
  });

  factory LayerDef.sine(double freq, double amp, double durMs,
          {double delayMs = 0, double? pitchEnd}) =>
      LayerDef(
        waveType: WaveType.sine,
        freq: freq,
        amplitude: amp,
        durationMs: durMs,
        delayMs: delayMs,
        pitchEnd: pitchEnd,
      );

  factory LayerDef.triangle(double freq, double amp, double durMs,
          {double delayMs = 0, double? pitchEnd}) =>
      LayerDef(
        waveType: WaveType.triangle,
        freq: freq,
        amplitude: amp,
        durationMs: durMs,
        delayMs: delayMs,
        pitchEnd: pitchEnd,
      );
}
