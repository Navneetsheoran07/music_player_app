// lib/screens/now_playing_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:music_player_app/models/song.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';

class NowPlayingScreen extends StatefulWidget {
  @override
  _NowPlayingScreenState createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  bool _isExpanded = false;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 20),
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159,
    ).animate(_animationController);

    final musicProvider = Provider.of<MusicProvider>(context, listen: false);
    if (musicProvider.isPlaying) {
      _animationController.repeat();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final currentSong = musicProvider.currentSong;

    // Control rotation animation based on playback state
    if (musicProvider.isPlaying && !_animationController.isAnimating) {
      _animationController.repeat();
    } else if (!musicProvider.isPlaying && _animationController.isAnimating) {
      _animationController.stop();
    }

    if (currentSong == null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.music_off_rounded, size: 80, color: Colors.grey[400]),
                    SizedBox(height: 20),
                    Text(
                      'No song playing',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          setState(() {
            _dragOffset += details.delta.dy;
            if (_dragOffset < -100) _isExpanded = true;
            if (_dragOffset > 100) _isExpanded = false;
          });
        },
        onVerticalDragEnd: (details) {
          setState(() {
            _dragOffset = 0.0;
          });
        },
        child: CustomScrollView(
          physics: _isExpanded ? AlwaysScrollableScrollPhysics() : NeverScrollableScrollPhysics(),
          slivers: [
            _buildAppBar(context),
            _buildAlbumArtSection(currentSong, musicProvider),
            if (_isExpanded) _buildExpandedContent(currentSong, musicProvider),
            if (!_isExpanded) _buildCollapsedContent(currentSong, musicProvider),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Container(
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(Icons.more_vert_rounded, color: Colors.white),
            onPressed: () {
              _showOptionsMenu(context);
            },
          ),
        ),
      ],
      expandedHeight: 0,
      floating: true,
      snap: true,
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.favorite_border_rounded, color: Colors.red),
                title: Text('Add to Favorites'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar(context, 'Added to Favorites');
                },
              ),
              ListTile(
                leading: Icon(Icons.playlist_add_rounded, color: Colors.blue),
                title: Text('Add to Playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar(context, 'Added to Playlist');
                },
              ),
              ListTile(
                leading: Icon(Icons.share_rounded, color: Colors.green),
                title: Text('Share Song'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar(context, 'Share feature coming soon');
                },
              ),
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: Colors.orange),
                title: Text('Song Info'),
                onTap: () {
                  Navigator.pop(context);
                  _showSongInfo(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSongInfo(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context, listen: false);
    final currentSong = musicProvider.currentSong;

    if (currentSong == null) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Song Information'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Title', currentSong.title),
              _buildInfoRow('Artist', currentSong.artist),
              _buildInfoRow('Album', currentSong.album),
              _buildInfoRow('Duration', _formatDuration(currentSong.duration)),
              _buildInfoRow('File Size', _formatFileSize(currentSong.fileSize)),
              _buildInfoRow('File Path', currentSong.filePath),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildAlbumArtSection(Song currentSong, MusicProvider musicProvider) {
    return SliverToBoxAdapter(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Album Art with Rotation
            Center(
              child: AnimatedContainer(
                duration: Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                width: _isExpanded ? 200 : 280,
                height: _isExpanded ? 200 : 280,
                child: AnimatedBuilder(
                  animation: _rotationAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotationAnimation.value,
                      child: child,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_isExpanded ? 100 : 140),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: _buildAlbumArt(currentSong),
                  ),
                ),
              ),
            ),

            // Drag Indicator
            if (!_isExpanded)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: Colors.grey[600],
                      size: 30,
                    ),
                    Text(
                      'Swipe up for more',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildCollapsedContent(Song currentSong, MusicProvider musicProvider) {
    return SliverToBoxAdapter(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Song Info
              _buildSongInfo(currentSong),
              SizedBox(height: 30),

              // Progress Bar
              _buildProgressBar(musicProvider),
              SizedBox(height: 40),

              // Music Controls
              _buildMusicControls(musicProvider),
            ],
          ),
        ),
      ),
    );
  }

  SliverList _buildExpandedContent(Song currentSong, MusicProvider musicProvider) {
    return SliverList(
      delegate: SliverChildListDelegate([
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Song Info
                _buildSongInfo(currentSong),
                SizedBox(height: 30),

                // Progress Bar
                _buildProgressBar(musicProvider),
                SizedBox(height: 40),

                // Music Controls
                _buildMusicControls(musicProvider),
                SizedBox(height: 40),

                // Additional Features
                _buildAdditionalFeatures(context),
                SizedBox(height: 30),

                // Lyrics Placeholder
                _buildLyricsSection(),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildSongInfo(Song song) {
    return Column(
      children: [
        // Song Title with Marquee
        Container(
          height: 36,
          child: _buildMarqueeText(
            song.title,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.blueGrey[900],
            ),
          ),
        ),
        SizedBox(height: 8),

        // Artist Name
        Text(
          song.artist,
          style: TextStyle(
            fontSize: 18,
            color: Colors.blueGrey[600],
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 4),

        // Album Name
        Text(
          song.album,
          style: TextStyle(
            fontSize: 14,
            color: Colors.blueGrey[400],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildProgressBar(MusicProvider musicProvider) {
    return StreamBuilder<Duration>(
      stream: musicProvider.audioService.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final total = musicProvider.totalDuration;
        final progress = total.inSeconds > 0 ? position.inSeconds / total.inSeconds : 0.0;

        return Column(
          children: [
            // Progress Bar with custom design
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.grey[200],
              ),
              child: Stack(
                children: [
                  // Background
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: Colors.grey[200],
                    ),
                  ),

                  // Progress
                  AnimatedContainer(
                    duration: Duration(milliseconds: 100),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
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
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  // Thumb
                  Positioned(
                    left: (MediaQuery.of(context).size.width - 48) * progress.clamp(0.0, 1.0),
                    top: -4,
                    child: GestureDetector(
                      onHorizontalDragUpdate: (details) {
                        final newProgress = (details.localPosition.dx / (MediaQuery.of(context).size.width - 48)).clamp(0.0, 1.0);
                        final newPosition = Duration(seconds: (newProgress * total.inSeconds).toInt());
                        musicProvider.seek(newPosition);
                      },
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12),

            // Time Labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(position),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey[500],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _formatDuration(total),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey[500],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMusicControls(MusicProvider musicProvider) {
    final songs = musicProvider.songs;
    final currentIndex = songs.indexWhere((song) => song.id == musicProvider.currentSong?.id);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle Button
        _buildControlButton(
          icon: Icons.shuffle_rounded,
          size: 24,
          onPressed: () {
            _showSnackBar(context, 'Shuffle feature coming soon');
          },
          isActive: false,
        ),

        // Previous Button
        _buildControlButton(
          icon: Icons.skip_previous_rounded,
          size: 32,
          onPressed: currentIndex > 0 ? () {
            final previousSong = songs[currentIndex - 1];
            musicProvider.playSong(previousSong);
          } : null,
        ),

        // Play/Pause Button
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: musicProvider.isPlaying
                  ? [Colors.red.shade400, Colors.orange.shade400]
                  : [Colors.green.shade500, Colors.green.shade600],
            ),
            boxShadow: [
              BoxShadow(
                color: (musicProvider.isPlaying ? Colors.red : Colors.green).withOpacity(0.4),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => musicProvider.togglePlayPause(),
              borderRadius: BorderRadius.circular(40),
              child: Container(
                width: 70,
                height: 70,
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  child: Icon(
                    musicProvider.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 34,
                    key: ValueKey(musicProvider.isPlaying),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Next Button
        _buildControlButton(
          icon: Icons.skip_next_rounded,
          size: 32,
          onPressed: currentIndex < songs.length - 1 ? () {
            final nextSong = songs[currentIndex + 1];
            musicProvider.playSong(nextSong);
          } : null,
        ),

        // Repeat Button
        _buildControlButton(
          icon: Icons.repeat_rounded,
          size: 24,
          onPressed: () {
            _showSnackBar(context, 'Repeat feature coming soon');
          },
          isActive: false,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required double size,
    required VoidCallback? onPressed,
    bool isActive = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            width: 50,
            height: 50,
            child: Icon(
              icon,
              color: onPressed != null
                  ? (isActive ? Colors.blueGrey[700] : Colors.grey[400])
                  : Colors.grey[300],
              size: size,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdditionalFeatures(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildFeatureButton(
          icon: Icons.favorite_border_rounded,
          label: 'Like',
          onPressed: () {
            _showSnackBar(context, 'Added to Favorites');
          },
        ),
        _buildFeatureButton(
          icon: Icons.playlist_add_rounded,
          label: 'Add to Playlist',
          onPressed: () {
            _showSnackBar(context, 'Added to Playlist');
          },
        ),
        _buildFeatureButton(
          icon: Icons.share_rounded,
          label: 'Share',
          onPressed: () {
            _showSnackBar(context, 'Share feature coming soon');
          },
        ),
        _buildFeatureButton(
          icon: Icons.equalizer_rounded,
          label: 'Equalizer',
          onPressed: () {
            _showSnackBar(context, 'Equalizer feature coming soon');
          },
        ),
      ],
    );
  }

  Widget _buildFeatureButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blueGrey[50],
          ),
          child: IconButton(
            icon: Icon(icon, size: 22),
            color: Colors.blueGrey[700],
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.blueGrey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLyricsSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueGrey[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lyrics_rounded, size: 18, color: Colors.blueGrey[600]),
              SizedBox(width: 8),
              Text(
                'Lyrics',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Lyrics not available for this track',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blueGrey[500],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(Song song) {
    Widget albumArtWidget;

    if (song.albumArt != null) {
      try {
        albumArtWidget = ClipRRect(
          borderRadius: BorderRadius.circular(_isExpanded ? 100 : 140),
          child: Image.memory(
            base64Decode(song.albumArt!.split(',').last),
            width: _isExpanded ? 200 : 280,
            height: _isExpanded ? 200 : 280,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholderArt();
            },
          ),
        );
      } catch (e) {
        albumArtWidget = _buildPlaceholderArt();
      }
    } else {
      albumArtWidget = _buildPlaceholderArt();
    }

    return Stack(
      children: [
        albumArtWidget,
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 8,
            ),
          ),
        ),
        Positioned(
          top: _isExpanded ? 80 : 120,
          left: _isExpanded ? 80 : 120,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: Colors.grey.shade300,
                width: 2,
              ),
            ),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderArt() {
    return Container(
      width: _isExpanded ? 200 : 280,
      height: _isExpanded ? 200 : 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade400,
            Colors.orange.shade400,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white,
          size: _isExpanded ? 40 : 60,
        ),
      ),
    );
  }

  Widget _buildMarqueeText(String text, {required TextStyle style}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: double.infinity);

        final textWidth = textPainter.size.width;
        final shouldScroll = textWidth > constraints.maxWidth;

        if (!shouldScroll) {
          return Text(
            text,
            style: style,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: BouncingScrollPhysics(),
          child: Text(
            text,
            style: style,
          ),
        );
      },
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

  String _formatFileSize(int? size) {
    if (size == null) return 'Unknown';

    if (size < 1024) {
      return '$size B';
    } else if (size < 1048576) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(size / 1048576).toStringAsFixed(1)} MB';
    }
  }
}