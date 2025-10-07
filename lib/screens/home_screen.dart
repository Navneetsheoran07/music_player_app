// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:music_player_app/models/song.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../widgets/song_list.dart';
import '../widgets/now_playing_bar.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final musicProvider = Provider.of<MusicProvider>(context, listen: false);
      musicProvider.loadSongsFromDevice();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Custom App Bar
          _buildAppBar(),

          Expanded(
            child: Consumer<MusicProvider>(
              builder: (context, musicProvider, child) {
                return _buildBody(musicProvider);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: NowPlayingBar(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade600,
            Colors.purple.shade600,
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // App Title
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Music Player',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Your personal music library',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  // Action Buttons
                  Row(
                    children: [
                      // Refresh Button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.refresh_rounded, size: 22),
                          color: Colors.white,
                          onPressed: () {
                            final musicProvider = Provider.of<MusicProvider>(context, listen: false);
                            musicProvider.loadSongsFromDevice();
                          },
                          tooltip: 'Rescan Device',
                        ),
                      ),
                      SizedBox(width: 12),

                      // File Picker Button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.folder_open_rounded, size: 22),
                          color: Colors.white,
                          onPressed: () {
                            final musicProvider = Provider.of<MusicProvider>(context, listen: false);
                            musicProvider.pickAndLoadSongs();
                          },
                          tooltip: 'Pick Files',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Quick Stats
              Consumer<MusicProvider>(
                builder: (context, musicProvider, child) {
                  return _buildQuickStats(musicProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(MusicProvider musicProvider) {
    final totalSongs = musicProvider.songs.length;
    final totalDuration = _calculateTotalDuration(musicProvider.songs);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.music_note_rounded,
            value: totalSongs.toString(),
            label: 'Songs',
          ),
          _buildStatItem(
            icon: Icons.schedule_rounded,
            value: _formatTotalDuration(totalDuration),
            label: 'Total Time',
          ),
          _buildStatItem(
            icon: Icons.album_rounded,
            value: _countUniqueAlbums(musicProvider.songs).toString(),
            label: 'Albums',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({required IconData icon, required String value, required String label}) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBody(MusicProvider musicProvider) {
    if (musicProvider.isLoading) {
      return _buildLoadingState();
    }

    if (musicProvider.errorMessage.isNotEmpty) {
      return _buildErrorState(musicProvider);
    }

    if (musicProvider.songs.isEmpty) {
      return _buildEmptyState(musicProvider);
    }

    return _buildContent(musicProvider);
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Stack(
              children: [
                Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                    strokeWidth: 3,
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.music_note_rounded,
                    color: Colors.blue.shade600,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Scanning Your Music Library',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Finding all your audio files...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(MusicProvider musicProvider) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              color: Colors.red.shade400,
              size: 50,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Unable to Load Music',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              musicProvider.errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ),
          SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: Icon(Icons.refresh_rounded, size: 18),
                label: Text('Try Again'),
                onPressed: () => musicProvider.loadSongsFromDevice(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(width: 12),
              OutlinedButton.icon(
                icon: Icon(Icons.folder_open_rounded, size: 18),
                label: Text('Pick Files'),
                onPressed: () => musicProvider.pickAndLoadSongs(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue.shade600,
                  side: BorderSide(color: Colors.blue.shade600),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(MusicProvider musicProvider) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade100, Colors.purple.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.music_note_rounded,
              color: Colors.blue.shade600,
              size: 60,
            ),
          ),
          SizedBox(height: 32),
          Text(
            'No Music Found',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'We couldn\'t find any music files on your device. '
                  'Make sure you have audio files in your Music or Downloads folder, '
                  'or try picking files manually.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 32),
          Column(
            children: [
              ElevatedButton.icon(
                icon: Icon(Icons.folder_open_rounded, size: 20),
                label: Text('Pick Music Files Manually'),
                onPressed: () => musicProvider.pickAndLoadSongs(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              SizedBox(height: 12),
              TextButton.icon(
                icon: Icon(Icons.refresh_rounded, size: 18),
                label: Text('Scan Again'),
                onPressed: () => musicProvider.loadSongsFromDevice(),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue.shade600,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(MusicProvider musicProvider) {
    return Column(
      children: [
        // Header with song count
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Music Library',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${musicProvider.songs.length} songs • ${_countUniqueArtists(musicProvider.songs)} artists',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // Sort/Filter button (placeholder for future feature)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(Icons.sort_rounded, size: 22),
                  color: Colors.grey[600],
                  onPressed: () {
                    // Future: Implement sort/filter functionality
                  },
                  tooltip: 'Sort & Filter',
                ),
              ),
            ],
          ),
        ),

        // Song List
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SongList(),
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  // Helper methods
  Duration _calculateTotalDuration(List<Song> songs) {
    return songs.fold(Duration.zero, (total, song) => total + song.duration);
  }

  String _formatTotalDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  int _countUniqueAlbums(List<Song> songs) {
    final albums = songs.map((song) => song.album).toSet();
    return albums.length;
  }

  int _countUniqueArtists(List<Song> songs) {
    final artists = songs.map((song) => song.artist).toSet();
    return artists.length;
  }
}