// lib/services/audio_file_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import '../models/song.dart';

class AudioFileService {
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus.isGranted;
      }
      return status.isGranted;
    }
    return true;
  }

  Future<List<Song>> getAudioFiles() async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      throw Exception('Storage permission denied');
    }

    final List<Song> songs = [];

    if (Platform.isAndroid) {
      await _scanCommonDirectories(songs);
    } else if (Platform.isIOS) {
      final documentsDir = await getApplicationDocumentsDirectory();
      await _scanDirectory(documentsDir, songs);
    }

    return songs;
  }

  Future<void> _scanCommonDirectories(List<Song> songs) async {
    final commonPaths = [
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Download',
      '/storage/emulated/0/DCIM',
      '/storage/emulated/0',
      '/sdcard/Music',
      '/sdcard/Download',
    ];

    for (final path in commonPaths) {
      final dir = Directory(path);
      if (await dir.exists()) {
        await _scanDirectory(dir, songs);
      }
    }

    // Also try external storage directories
    try {
      final externalDirs = await getExternalStorageDirectories();
      if (externalDirs != null) {
        for (final directory in externalDirs) {
          await _scanDirectory(directory, songs);

          final musicDir = Directory('${directory.path}/Music');
          if (await musicDir.exists()) {
            await _scanDirectory(musicDir, songs);
          }
        }
      }
    } catch (e) {
      print('Error scanning external directories: $e');
    }
  }

  Future<void> _scanDirectory(Directory directory, List<Song> songs) async {
    try {
      final List<FileSystemEntity> entities = await directory.list().toList();

      for (final entity in entities) {
        if (entity is Directory) {
          await _scanDirectory(entity, songs);
        } else if (entity is File) {
          final String path = entity.path.toLowerCase();
          if (_isAudioFile(path)) {
            try {
              final song = await _getSongInfo(entity);
              songs.add(song);
            } catch (e) {
              print('Error reading file ${entity.path}: $e');
            }
          }
        }
      }
    } catch (e) {
      print('Error scanning directory ${directory.path}: $e');
    }
  }

  bool _isAudioFile(String path) {
    return path.endsWith('.mp3') ||
        path.endsWith('.wav') ||
        path.endsWith('.m4a') ||
        path.endsWith('.aac') ||
        path.endsWith('.flac') ||
        path.endsWith('.ogg');
  }

  Future<Song> _getSongInfo(File file) async {
    try {
      // Get basic file info without metadata
      final fileName = _getFileName(file.path);
      final fileSize = await file.length();

      // Extract title and artist from filename if possible
      String title = fileName;
      String artist = 'Unknown Artist';
      String album = 'Unknown Album';

      // Try to parse artist and title from filename (common patterns)
      if (fileName.contains('-')) {
        final parts = fileName.split('-');
        if (parts.length >= 2) {
          artist = parts[0].trim();
          title = parts[1].trim();
        }
      } else if (fileName.contains('_')) {
        final parts = fileName.split('_');
        if (parts.length >= 2) {
          artist = parts[0].trim();
          title = parts[1].trim();
        }
      }

      // Remove common file prefixes
      title = _cleanTitle(title);

      return Song(
        id: file.path,
        title: title,
        artist: artist,
        album: album,
        albumArt: null, // No album art without metadata package
        filePath: file.path,
        duration: Duration.zero, // Duration will be updated when playing
        fileSize: fileSize,
      );
    } catch (e) {
      print('Error getting song info for ${file.path}: $e');
      // Fallback
      return Song(
        id: file.path,
        title: _getFileName(file.path),
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        filePath: file.path,
        duration: Duration.zero,
        fileSize: await file.length(),
      );
    }
  }

  String _cleanTitle(String title) {
    // Remove common prefixes and clean up the title
    return title
        .replaceAll(RegExp(r'^\d+\s*[.-]\s*'), '') // Remove track numbers
        .replaceAll(RegExp(r'\([^)]*\)'), '') // Remove parentheses content
        .replaceAll(RegExp(r'\[[^\]]*\]'), '') // Remove bracket content
        .trim();
  }

  String _getFileName(String path) {
    final fileName = path.split('/').last;
    return fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
  }

  Future<List<Song>> pickAudioFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final List<Song> songs = [];
        for (final platformFile in result.files) {
          if (platformFile.path != null) {
            final file = File(platformFile.path!);
            if (await file.exists()) {
              try {
                final song = await _getSongInfo(file);
                songs.add(song);
              } catch (e) {
                print('Error reading picked file: $e');
                // Add basic song info even if processing fails
                songs.add(Song(
                  id: file.path,
                  title: _getFileName(file.path),
                  artist: 'Unknown Artist',
                  album: 'Unknown Album',
                  filePath: file.path,
                  duration: Duration.zero,
                  fileSize: await file.length(),
                ));
              }
            }
          }
        }
        return songs;
      }
    } catch (e) {
      print('File picker error: $e');
    }
    return [];
  }
}