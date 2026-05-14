import 'dart:io';
import 'package:path/path.dart' as p;

class Song {
  final String path;
  final String title;
  final String artist;
  int duration;

  Song({
    required this.path,
    required this.title,
    this.artist = 'Unknown Artist',
    this.duration = 0,
  });

  factory Song.fromFile(File file) {
    final name = p.basenameWithoutExtension(file.path);
    final parts = name.split(' - ');
    return Song(
      path: file.path,
      title: parts.length >= 2 ? parts.sublist(1).join(' - ').trim() : name,
      artist: parts.length >= 2 ? parts[0].trim() : 'Unknown Artist',
    );
  }

  String get formattedDuration {
    final minutes = (duration ~/ 60000);
    final seconds = ((duration % 60000) ~/ 1000);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) => other is Song && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
