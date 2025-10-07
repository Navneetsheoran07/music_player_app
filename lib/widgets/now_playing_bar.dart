// lib/widgets/now_playing_bar.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:music_player_app/models/song.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../screens/now_playing_screen.dart';

class NowPlayingBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final currentSong = musicProvider.currentSong;

    if (currentSong == null) {
      return SizedBox.shrink();
    }

    return Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.purple.shade50,
          ],
        ),
        border: Border(
          top: BorderSide(color: Colors.grey.shade300, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, -4),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NowPlayingScreen(),
              ),
            );
          },
          highlightColor: Colors.transparent,
          splashColor: Colors.blue.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                // Album Art with playing animation
                _buildAlbumArtWithAnimation(currentSong, musicProvider.isPlaying),
                SizedBox(width: 16),

                // Song Info
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Song Title
                          Text(
                            currentSong.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.blue.shade900,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                      
                          // Artist Name
                          Text(
                            currentSong.artist,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blueGrey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      
                          // Progress Bar (Mini version)
                          SizedBox(height: 6),
                          _buildMiniProgressBar(musicProvider),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),

                // Play/Pause Button with better design
                _buildPlayPauseButton(musicProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumArtWithAnimation(Song song, bool isPlaying) {
    return Stack(
      children: [
        // Album Art Container with shadow
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildAlbumArt(song),
          ),
        ),

        // Playing animation overlay
        if (isPlaying)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.green.shade500,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 8,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAlbumArt(Song song) {
    if (song.albumArt != null) {
      try {
        return Image.memory(
          base64Decode(song.albumArt!.split(',').last),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholderArt();
          },
        );
      } catch (e) {
        return _buildPlaceholderArt();
      }
    }
    return _buildPlaceholderArt();
  }

  Widget _buildPlaceholderArt() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade400,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          Icons.music_note,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildMiniProgressBar(MusicProvider musicProvider) {
    final progress = musicProvider.totalDuration.inSeconds > 0
        ? musicProvider.currentPosition.inSeconds / musicProvider.totalDuration.inSeconds
        : 0.0;

    return Column(
      children: [
        // Progress bar
        Container(
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: Colors.grey.shade300,
          ),
          child: Stack(
            children: [
              // Background
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: Colors.grey.shade200,
                ),
              ),

              // Progress
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.shade500,
                      Colors.purple.shade500,
                    ],
                  ),
                ),
                child: FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Time indicators
        SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatDuration(musicProvider.currentPosition),
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              _formatDuration(musicProvider.totalDuration),
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayPauseButton(MusicProvider musicProvider) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => musicProvider.togglePlayPause(),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: musicProvider.isPlaying
                    ? [
                  Colors.red.shade400,
                  Colors.orange.shade400,
                ]
                    : [
                  Colors.green.shade500,
                  Colors.green.shade600,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: Icon(
                musicProvider.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 20,
                key: ValueKey(musicProvider.isPlaying),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds == 0) return '--:--';

    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (duration.inHours > 0) {
      final hours = twoDigits(duration.inHours);
      return "$hours:$minutes:$seconds";
    }
    return "$minutes:$seconds";
  }
}