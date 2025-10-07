// lib/models/song.dart
class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String? albumArt;
  final String filePath;
  final Duration duration;
  final int? fileSize;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumArt,
    required this.filePath,
    required this.duration,
    this.fileSize,
  });

  factory Song.fromFile(Map<String, dynamic> data) {
    return Song(
      id: data['id'] ?? '',
      title: data['title'] ?? 'Unknown Title',
      artist: data['artist'] ?? 'Unknown Artist',
      album: data['album'] ?? 'Unknown Album',
      albumArt: data['albumArt'],
      filePath: data['filePath'],
      duration: data['duration'] ?? Duration.zero,
      fileSize: data['fileSize'],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}