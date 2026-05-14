import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';
import 'player_screen.dart';

class SongListScreen extends StatefulWidget {
  const SongListScreen({super.key});
  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  late AnimationController _headerCtrl;
  late Animation<double> _headerAnim;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
    _headerAnim = Tween<double>(begin: 0, end: 1).animate(_headerCtrl);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MusicProvider>().loadSongs();
    });
  }

  @override
  void dispose() { _headerCtrl.dispose(); _searchCtrl.dispose(); super.dispose(); }

  List<Song> _filtered(List<Song> songs) {
    if (_searchQuery.isEmpty) return songs;
    final q = _searchQuery.toLowerCase();
    return songs.where((s) =>
      s.title.toLowerCase().contains(q) || s.artist.toLowerCase().contains(q)).toList();
  }

  void _openPlayer(BuildContext ctx) {
    Navigator.push(ctx, PageRouteBuilder(
      pageBuilder: (_, a, __) => const PlayerScreen(),
      transitionsBuilder: (_, a, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 450),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(builder: (ctx, provider, _) {
      final filtered = _filtered(provider.songs);
      return Scaffold(
        backgroundColor: const Color(0xFF060612),
        body: Column(children: [
          _buildHeader(ctx, provider),
          if (provider.isLoading)
            const Expanded(child: _Loader())
          else if (provider.songs.isEmpty)
            _buildEmpty(provider)
          else ...[
            _buildSearch(),
            _buildStats(provider),
            Expanded(child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final song = filtered[i];
                final isPlaying = provider.currentSong?.path == song.path && provider.isPlaying;
                final isCurrent = provider.currentSong?.path == song.path;
                return _SongTile(
                  song: song, isPlaying: isPlaying, isCurrent: isCurrent,
                  index: i,
                  onTap: () {
                    final idx = provider.songs.indexOf(song);
                    provider.playSong(song, index: idx < 0 ? i : idx);
                    _openPlayer(ctx);
                  },
                );
              },
            )),
          ],
          if (provider.currentSong != null)
            _MiniPlayer(provider: provider, onTap: () => _openPlayer(ctx)),
        ]),
      );
    });
  }

  Widget _buildHeader(BuildContext ctx, MusicProvider provider) {
    return AnimatedBuilder(
      animation: _headerAnim,
      builder: (_, __) => Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(ctx).padding.top + 14,
          left: 24, right: 24, bottom: 18,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF1A0A3E), const Color(0xFF0A1A3E), _headerAnim.value)!,
              const Color(0xFF060612),
            ],
          ),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShaderMask(
              shaderCallback: (b) => LinearGradient(
                colors: [
                  Color.lerp(const Color(0xFFE8C5FF), const Color(0xFFB5D5FF), _headerAnim.value)!,
                  const Color(0xFF9B5DE5),
                ],
              ).createShader(b),
              child: const Text('My Playlist',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w300,
                    color: Colors.white, letterSpacing: 4, fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 2),
            Text('your music', style: TextStyle(
              color: Colors.white.withOpacity(0.3), fontSize: 11, letterSpacing: 3,
            )),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: provider.toggleShuffle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: provider.isShuffled
                    ? const LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFFF6B9D)])
                    : null,
                color: provider.isShuffled ? null : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: provider.isShuffled
                      ? Colors.transparent : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Row(children: [
                Icon(Icons.shuffle_rounded, color: Colors.white.withOpacity(0.9), size: 16),
                const SizedBox(width: 6),
                Text('Shuffle', style: TextStyle(
                  color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500,
                )),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search songs, artists...',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.25), size: 18),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); },
                    child: Icon(Icons.close_rounded, color: Colors.white.withOpacity(0.3), size: 16))
                : null,
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
      ),
    );
  }

  Widget _buildStats(MusicProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
      child: Row(children: [
        Text('${provider.songs.length} tracks',
          style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 11, letterSpacing: 1)),
        const Spacer(),
        if (provider.isShuffled)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF9B5DE5).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('SHUFFLE ON', style: TextStyle(
              color: const Color(0xFF9B5DE5).withOpacity(0.8), fontSize: 9, letterSpacing: 1.5,
            )),
          ),
      ]),
    );
  }

  Widget _buildEmpty(MusicProvider provider) {
    return Expanded(child: Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.music_off_rounded, color: Colors.white.withOpacity(0.1), size: 70),
        const SizedBox(height: 20),
        Text('No music found', style: TextStyle(
          color: Colors.white.withOpacity(0.4), fontSize: 17, fontWeight: FontWeight.w300)),
        const SizedBox(height: 8),
        Text('Add music to Downloads or Music folder',
          style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 12)),
        const SizedBox(height: 28),
        GestureDetector(
          onTap: provider.loadSongs,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFF7B4FD4)]),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Text('Scan Again', style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w500, letterSpacing: 1)),
          ),
        ),
      ],
    )));
  }
}

class _SongTile extends StatelessWidget {
  final Song song;
  final bool isPlaying, isCurrent;
  final int index;
  final VoidCallback onTap;
  const _SongTile({required this.song, required this.isPlaying,
    required this.isCurrent, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hue = (song.path.hashCode * 137.508).abs() % 360;
    final c1 = HSLColor.fromAHSL(1, hue, 0.6, 0.32).toColor();
    final c2 = HSLColor.fromAHSL(1, (hue + 35) % 360, 0.6, 0.22).toColor();

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isCurrent
              ? Colors.white.withOpacity(0.06)
              : Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.04),
          ),
        ),
        child: Row(children: [
          // Art
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [c1, c2],
              ),
            ),
            child: Center(child: Text(
              song.title.isNotEmpty ? song.title[0].toUpperCase() : '♪',
              style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600),
            )),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isCurrent ? Colors.white : Colors.white.withOpacity(0.85),
                fontSize: 14, fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
              )),
            const SizedBox(height: 3),
            Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 12)),
          ])),
          const SizedBox(width: 10),
          if (isPlaying)
            _WaveBars(color: HSLColor.fromAHSL(1, hue, 0.7, 0.55).toColor())
          else
            Text(song.formattedDuration,
              style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 11)),
        ]),
      ),
    );
  }
}

class _WaveBars extends StatefulWidget {
  final Color color;
  const _WaveBars({required this.color});
  @override
  State<_WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<_WaveBars> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat(reverse: true);
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => SizedBox(width: 22, height: 18,
    child: AnimatedBuilder(animation: _c, builder: (_, __) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final h = 4.0 + 12 * (0.4 + 0.6 * (0.5 + 0.5 * math.sin((_c.value + i * 0.3) * math.pi * 2)));
        return Container(width: 3.5, height: h,
          decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(2)));
      }),
    )),
  );
}

class _MiniPlayer extends StatelessWidget {
  final MusicProvider provider;
  final VoidCallback onTap;
  const _MiniPlayer({required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final song = provider.currentSong!;
    final hue = (song.path.hashCode * 137.508).abs() % 360;
    final accent = HSLColor.fromAHSL(1, hue, 0.7, 0.55).toColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.fromLTRB(12, 0, 12, MediaQuery.of(context).padding.bottom + 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF12102A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(color: accent.withOpacity(0.15), blurRadius: 24, spreadRadius: 2),
          ],
        ),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [accent.withOpacity(0.8), accent.withOpacity(0.4)],
              ),
            ),
            child: Center(child: Text(
              song.title.isNotEmpty ? song.title[0].toUpperCase() : '♪',
              style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
            )),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
          ])),
          Row(children: [
            GestureDetector(onTap: provider.playPrevious,
              child: Icon(Icons.skip_previous_rounded, color: Colors.white.withOpacity(0.6), size: 26)),
            const SizedBox(width: 6),
            GestureDetector(onTap: provider.togglePlayPause,
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                child: Icon(
                  provider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white, size: 20,
                ),
              )),
            const SizedBox(width: 6),
            GestureDetector(onTap: provider.playNext,
              child: Icon(Icons.skip_next_rounded, color: Colors.white.withOpacity(0.6), size: 26)),
          ]),
        ]),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader();
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(width: 36, height: 36,
        child: CircularProgressIndicator(
          color: const Color(0xFF9B5DE5), strokeWidth: 2,
          backgroundColor: Colors.white.withOpacity(0.05),
        )),
      const SizedBox(height: 18),
      Text('Discovering your music...',
        style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 14, letterSpacing: 0.5)),
    ],
  ));
}
