import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> with TickerProviderStateMixin {
  late AnimationController _waveCtrl;
  late AnimationController _butterflyCtrl;
  late AnimationController _bgCtrl;
  late AnimationController _wingCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _butterflyCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
    _wingCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _butterflyCtrl.dispose();
    _bgCtrl.dispose();
    _wingCtrl.dispose();
    super.dispose();
  }

  Color _getAccent(String path) {
    final hue = (path.hashCode * 137.508).abs() % 360;
    return HSLColor.fromAHSL(1, hue, 0.7, 0.55).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(builder: (ctx, provider, _) {
      final song = provider.currentSong;
      if (song == null) return const Scaffold(backgroundColor: Color(0xFF060612));
      final accent = _getAccent(song.path);
      final hue = (song.path.hashCode * 137.508).abs() % 360;
      final c1 = HSLColor.fromAHSL(1, hue, 0.7, 0.12).toColor();
      final c2 = HSLColor.fromAHSL(1, (hue + 50) % 360, 0.6, 0.07).toColor();

      return Scaffold(
        backgroundColor: const Color(0xFF060612),
        body: Stack(children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(_bgCtrl.value * 0.4 - 0.2, -0.3),
                  radius: 1.3,
                  colors: [c1, c2, const Color(0xFF060612)],
                ),
              ),
            ),
          ),
          // Floating butterflies
          ..._buildFloatingButterflies(accent),
          // Main content
          SafeArea(child: Column(children: [
            _buildTopBar(context),
            Expanded(child: _buildVisualizer(provider, song, accent)),
            _buildSongInfo(song, accent),
            const SizedBox(height: 20),
            _buildProgress(provider, accent),
            const SizedBox(height: 20),
            _buildControls(provider, accent),
            const SizedBox(height: 24),
          ])),
        ]),
      );
    });
  }

  List<Widget> _buildFloatingButterflies(Color accent) {
    return List.generate(4, (i) {
      return AnimatedBuilder(
        animation: _butterflyCtrl,
        builder: (_, __) {
          final t = (_butterflyCtrl.value + i * 0.25) % 1.0;
          final angle = t * 2 * math.pi;
          final rx = 0.35 + i * 0.04;
          final ry = 0.18 + i * 0.03;
          final x = 0.5 + rx * math.cos(angle + i);
          final y = 0.38 + ry * math.sin(angle * 1.3 + i);
          final scale = 0.18 + i * 0.04;
          final opacity = 0.15 + 0.1 * math.sin(angle + i);
          return Positioned(
            left: MediaQuery.of(context).size.width * x - 20,
            top: MediaQuery.of(context).size.height * y - 20,
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: scale,
                child: AnimatedBuilder(
                  animation: _wingCtrl,
                  builder: (_, __) => SizedBox(
                    width: 120, height: 120,
                    child: CustomPaint(
                      painter: _MiniButterfly(
                        _wingCtrl.value * 2 - 1, accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 22),
          ),
        ),
        const Spacer(),
        Text('NOW PLAYING', style: TextStyle(
          color: Colors.white.withOpacity(0.4), fontSize: 10,
          letterSpacing: 4, fontWeight: FontWeight.w600,
        )),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 22),
        ),
      ]),
    );
  }

  Widget _buildVisualizer(MusicProvider provider, Song song, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.03),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(color: accent.withOpacity(0.25), blurRadius: 50, spreadRadius: 5),
            ],
          ),
          child: Stack(alignment: Alignment.center, children: [
            // Animated wave rings
            AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) => CustomPaint(
                painter: _WaveRingPainter(_waveCtrl.value, accent, provider.isPlaying),
                size: Size.infinite,
              ),
            ),
            // Center content
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              // Letter art
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [accent.withOpacity(0.8), accent.withOpacity(0.3)],
                  ),
                  boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 20)],
                ),
                child: Center(child: Text(
                  song.title.isNotEmpty ? song.title[0].toUpperCase() : '♪',
                  style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.w300),
                )),
              ),
              const SizedBox(height: 16),
              // Equalizer bars
              _EqualizerBars(isPlaying: provider.isPlaying, color: accent),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _buildSongInfo(Song song, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(children: [
        ShaderMask(
          shaderCallback: (b) => LinearGradient(
            colors: [Colors.white, accent.withOpacity(0.9)],
          ).createShader(b),
          child: Text(song.title,
            textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: 0.3)),
        ),
        const SizedBox(height: 6),
        Text(song.artist,
          textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 14,
              fontWeight: FontWeight.w400, letterSpacing: 1)),
      ]),
    );
  }

  Widget _buildProgress(MusicProvider provider, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: accent,
            inactiveTrackColor: Colors.white.withOpacity(0.1),
            thumbColor: Colors.white,
            overlayColor: accent.withOpacity(0.2),
          ),
          child: Slider(value: provider.progress, onChanged: (v) => provider.seekTo(v)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(provider.formatDuration(provider.position),
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
            Text(provider.formatDuration(provider.duration),
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildControls(MusicProvider provider, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _CtrlBtn(
            icon: provider.isShuffled ? Icons.shuffle_rounded : Icons.shuffle_rounded,
            isActive: provider.isShuffled, accent: accent,
            onTap: provider.toggleShuffle,
          ),
          _SeekBtn(icon: Icons.replay_10_rounded, onTap: () => provider.seekBySeconds(-10)),
          _PlayBtn(isPlaying: provider.isPlaying, accent: accent, onTap: provider.togglePlayPause),
          _SeekBtn(icon: Icons.forward_10_rounded, onTap: () => provider.seekBySeconds(10)),
          _CtrlBtn(
            icon: provider.loopMode == LoopMode.one
                ? Icons.repeat_one_rounded : Icons.repeat_rounded,
            isActive: provider.loopMode != LoopMode.off, accent: accent,
            onTap: provider.toggleLoopMode,
          ),
        ]),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _NavBtn(icon: Icons.skip_previous_rounded, onTap: provider.playPrevious),
          const SizedBox(width: 64),
          _NavBtn(icon: Icons.skip_next_rounded, onTap: provider.playNext),
        ]),
      ]),
    );
  }
}

// Wave ring visualizer painter
class _WaveRingPainter extends CustomPainter {
  final double t;
  final Color accent;
  final bool isPlaying;
  _WaveRingPainter(this.t, this.accent, this.isPlaying);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width * 0.48;

    for (int ring = 0; ring < 4; ring++) {
      final phase = t * 2 * math.pi + ring * math.pi / 2;
      final baseR = maxR * (0.45 + ring * 0.18);
      final paint = Paint()
        ..color = accent.withOpacity(isPlaying ? (0.3 - ring * 0.06) : 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isPlaying ? 1.5 : 0.8;

      final path = Path();
      final steps = 120;
      for (int i = 0; i <= steps; i++) {
        final angle = (i / steps) * 2 * math.pi;
        final waveAmp = isPlaying ? (3 + ring * 1.5) : 1.0;
        final waves = 6 + ring * 2;
        final r = baseR + waveAmp * math.sin(waves * angle + phase);
        final x = cx + r * math.cos(angle);
        final y = cy + r * math.sin(angle);
        if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    // Glow dot at top
    if (isPlaying) {
      final dotAngle = t * 2 * math.pi;
      final dotR = maxR * 0.45;
      final dx = cx + dotR * math.cos(dotAngle);
      final dy = cy + dotR * math.sin(dotAngle);
      canvas.drawCircle(Offset(dx, dy), 4,
          Paint()..color = accent..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      canvas.drawCircle(Offset(dx, dy), 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_WaveRingPainter old) => true;
}

class _MiniButterfly extends CustomPainter {
  final double wing;
  final Color accent;
  _MiniButterfly(this.wing, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final wf = wing.abs();

    final paint = Paint()
      ..color = accent.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    final darkPaint = Paint()
      ..color = accent.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Wings using perspective
    for (int side in [-1, 1]) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(side.toDouble() * (0.5 + wf * 0.5), 1);
      final upperPath = Path()
        ..moveTo(0, 0)
        ..cubicTo(-5, -12, -28, -22, -32, -12)
        ..cubicTo(-36, -2, -20, 6, 0, 2)
        ..close();
      canvas.drawPath(upperPath, paint);
      final lowerPath = Path()
        ..moveTo(0, 2)
        ..cubicTo(-4, 8, -20, 16, -22, 10)
        ..cubicTo(-24, 4, -12, -1, 0, 2)
        ..close();
      canvas.drawPath(lowerPath, darkPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MiniButterfly old) => old.wing != wing;
}

class _EqualizerBars extends StatefulWidget {
  final bool isPlaying;
  final Color color;
  const _EqualizerBars({required this.isPlaying, required this.color});
  @override
  State<_EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<_EqualizerBars> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24, width: 60,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(5, (i) {
            final phase = i / 5;
            final h = widget.isPlaying
                ? 4 + 18 * (0.3 + 0.7 * (0.5 + 0.5 * math.sin((_ctrl.value + phase) * math.pi * 2)))
                : 4.0;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 4, height: h,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _PlayBtn extends StatelessWidget {
  final bool isPlaying;
  final Color accent;
  final VoidCallback onTap;
  const _PlayBtn({required this.isPlaying, required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 68, height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent,
        boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 24, spreadRadius: 2)],
      ),
      child: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white, size: 34),
    ),
  );
}

class _SeekBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SeekBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 46, height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Icon(icon, color: Colors.white.withOpacity(0.75), size: 24),
    ),
  );
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 50, height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    ),
  );
}

class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final Color accent;
  final VoidCallback onTap;
  const _CtrlBtn({required this.icon, required this.isActive, required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? accent.withOpacity(0.2) : Colors.white.withOpacity(0.05),
        border: Border.all(color: isActive ? accent.withOpacity(0.5) : Colors.transparent),
      ),
      child: Icon(icon, color: isActive ? accent : Colors.white.withOpacity(0.45), size: 20),
    ),
  );
}
