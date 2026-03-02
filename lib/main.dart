import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

// ==========================================
// GLOBAL STATE
// ==========================================
final AudioPlayer globalAudioPlayer = AudioPlayer();
int? currentPlayingSongId;

// This keeps track of our liked songs globally!
final ValueNotifier<Set<int>> favoriteSongsNotifier =
    ValueNotifier<Set<int>>({});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ggplayer.channel.audio',
    androidNotificationChannelName: 'Audio Playback',
    androidNotificationOngoing: true,
    androidShowNotificationBadge: true,
  );

  runApp(const GGPlayerApp());
}

class GGPlayerApp extends StatelessWidget {
  const GGPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GG Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A84F6),
          brightness: Brightness.dark,
          background: const Color(0xFF0F1423),
          surface: const Color(0xFF1E2538),
        ),
        fontFamily: 'Roboto',
      ),
      home: const WelcomePage(),
    );
  }
}

// ==========================================
// 1. WELCOME PAGE
// ==========================================
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  int _currentPage = 0;
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<void> _requestRealPermissions(BuildContext context) async {
    await Permission.notification.request();
    bool hasStoragePermission =
        await _audioQuery.checkAndRequest(retryRequest: true);

    if (hasStoragePermission) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigationPage()),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Storage permission is required.'),
              backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: 3,
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.music_note_rounded,
                          size: 120, color: Color(0xFF4A84F6)),
                      const SizedBox(height: 40),
                      const Text('Welcome to\nGG Player',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              height: 1.2)),
                      const SizedBox(height: 16),
                      if (index != 0)
                        const Text('Swipe to discover more features.',
                            style:
                                TextStyle(fontSize: 16, color: Colors.white70)),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? const Color(0xFF4A84F6)
                        : Colors.white24,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2A4A8E),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28)),
                  ),
                  onPressed: () {
                    if (_currentPage == 2) {
                      _requestRealPermissions(context);
                    } else {
                      setState(() => _currentPage++);
                    }
                  },
                  child: Text(_currentPage == 2 ? 'Get Started' : 'Next',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. MAIN NAVIGATION
// ==========================================
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    const HomePage(),
    const PlaylistsPage(),
    const ArtistsPage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.background,
        indicatorColor: const Color(0xFF4A84F6).withOpacity(0.3),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.library_music), label: 'Library'),
          NavigationDestination(
              icon: Icon(Icons.queue_music), label: 'Playlists'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Artists'),
        ],
      ),
    );
  }
}

// ==========================================
// REUSABLE EMPTY STATE WIDGET
// ==========================================
class CustomEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const CustomEmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.surface),
              child: Icon(icon,
                  size: 80, color: const Color(0xFF4A84F6).withOpacity(0.6)),
            ),
            const SizedBox(height: 24),
            Text(title,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(subtitle,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 16, height: 1.4),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3A. HOME PAGE (Library)
// ==========================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<List<SongModel>> _fetchSongs() async {
    bool hasPermission = await _audioQuery.checkAndRequest(retryRequest: true);
    if (!hasPermission) return [];
    return await _audioQuery.querySongs(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('GG Player',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsPage()))
                .then((_) => setState(() {})),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<SongModel>>(
        future: _fetchSongs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4A84F6)));
          if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const CustomEmptyState(
                icon: Icons.music_off_rounded,
                title: 'No Music Found',
                subtitle: 'Download some audio files to your device.');
          }

          List<SongModel> songs = snapshot.data!;
          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              return SongTile(song: songs[index]);
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// REUSABLE SONG TILE
// ==========================================
class SongTile extends StatelessWidget {
  final SongModel song;
  const SongTile({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: QueryArtworkWidget(
          id: song.id,
          type: ArtworkType.AUDIO,
          nullArtworkWidget: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: const Color(0xFF2A4A8E).withOpacity(0.4),
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.music_note, color: Color(0xFF4A84F6)),
          ),
        ),
        title: Text(song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        subtitle: Text(song.artist ?? 'Unknown Artist',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54)),
        trailing: ValueListenableBuilder<Set<int>>(
          valueListenable: favoriteSongsNotifier,
          builder: (context, favorites, child) {
            final isFav = favorites.contains(song.id);
            return Icon(isFav ? Icons.favorite : Icons.more_vert,
                color: isFav ? Colors.redAccent : Colors.white54);
          },
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlayerPage(
                songTitle: song.title,
                artistName: song.artist ?? 'Unknown Artist',
                songId: song.id,
                songPath: song.data,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 3B. PLAYLISTS PAGE (With Liked Songs)
// ==========================================
class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OnAudioQuery audioQuery = OnAudioQuery();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Playlists',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22))),
      body: Column(
        children: [
          // LIKED SONGS STATIC TILE
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Card(
              color: const Color(0xFF2A4A8E), // Standout color
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: const Icon(Icons.favorite,
                    color: Colors.redAccent, size: 30),
                title: const Text("Liked Songs",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.white54),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LikedSongsPage())),
              ),
            ),
          ),
          const Divider(color: Colors.white10, indent: 16, endIndent: 16),

          // DEVICE PLAYLISTS
          Expanded(
            child: FutureBuilder<List<PlaylistModel>>(
              future: audioQuery.queryPlaylists(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF4A84F6)));
                if (snapshot.data == null || snapshot.data!.isEmpty) {
                  return const CustomEmptyState(
                      icon: Icons.queue_music_rounded,
                      title: 'No Local Playlists',
                      subtitle:
                          'Create a playlist on your device to see it here.');
                }

                List<PlaylistModel> playlists = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.queue_music,
                          color: Color(0xFF4A84F6)),
                      title: Text(playlists[index].playlist,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${playlists[index].numOfSongs} songs"),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// LIKED SONGS DEDICATED PAGE
// ==========================================
class LikedSongsPage extends StatelessWidget {
  const LikedSongsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OnAudioQuery audioQuery = OnAudioQuery();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Liked Songs',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ValueListenableBuilder<Set<int>>(
          valueListenable: favoriteSongsNotifier,
          builder: (context, favorites, child) {
            if (favorites.isEmpty) {
              return const CustomEmptyState(
                  icon: Icons.heart_broken,
                  title: 'No Favorites Yet',
                  subtitle:
                      'Tap the heart icon in the player to save songs here.');
            }

            return FutureBuilder<List<SongModel>>(
              future: audioQuery.querySongs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData) return const SizedBox();

                // Filter to only show favorited songs
                List<SongModel> likedSongs = snapshot.data!
                    .where((song) => favorites.contains(song.id))
                    .toList();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  itemCount: likedSongs.length,
                  itemBuilder: (context, index) =>
                      SongTile(song: likedSongs[index]),
                );
              },
            );
          }),
    );
  }
}

// ==========================================
// 3C. ARTISTS PAGE
// ==========================================
class ArtistsPage extends StatelessWidget {
  const ArtistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OnAudioQuery audioQuery = OnAudioQuery();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Artists',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22))),
      body: FutureBuilder<List<ArtistModel>>(
        future: audioQuery.queryArtists(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4A84F6)));
          if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const CustomEmptyState(
                icon: Icons.recent_actors_rounded,
                title: 'No Artists Found',
                subtitle: 'Your device currently has no music.');
          }

          List<ArtistModel> artists = snapshot.data!;
          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: artists.length,
            itemBuilder: (context, index) {
              return Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surface,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF2A4A8E),
                    child: Icon(Icons.person, color: Color(0xFF4A84F6)),
                  ),
                  title: Text(artists[index].artist,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${artists[index].numberOfTracks} Tracks"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 4. SETTINGS PAGE
// ==========================================
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _pickMusicFolder(BuildContext context) async {
    String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
    if (selectedDirectory != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Selected: $selectedDirectory'),
          backgroundColor: const Color(0xFF4A84F6)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
          backgroundColor: Colors.transparent, title: const Text('Settings')),
      body: ListView(
        children: [
          const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Library',
                  style: TextStyle(
                      color: Color(0xFF4A84F6), fontWeight: FontWeight.bold))),
          ListTile(
              leading: const Icon(Icons.sync, color: Colors.white70),
              title: const Text('Resync Library'),
              onTap: () => Navigator.pop(context)),
          ListTile(
              leading: const Icon(Icons.folder_open, color: Colors.white70),
              title: const Text('Choose Music Folder'),
              onTap: () => _pickMusicFolder(context)),
        ],
      ),
    );
  }
}

// ==========================================
// 5. PLAYER PAGE (Fully Functional)
// ==========================================
class PlayerPage extends StatefulWidget {
  final String songTitle;
  final String artistName;
  final int songId;
  final String songPath;

  const PlayerPage({
    super.key,
    required this.songTitle,
    required this.artistName,
    required this.songId,
    required this.songPath,
  });

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;

  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;

  @override
  void initState() {
    super.initState();
    _initAudioPlayer();
  }

  Future<void> _initAudioPlayer() async {
    if (currentPlayingSongId != widget.songId) {
      currentPlayingSongId = widget.songId;

      final mediaItem = MediaItem(
        id: widget.songId.toString(),
        album: "GG Player",
        title: widget.songTitle,
        artist: widget.artistName,
      );

      final audioSource =
          AudioSource.uri(Uri.parse(widget.songPath), tag: mediaItem);

      try {
        await globalAudioPlayer.setAudioSource(audioSource);
        globalAudioPlayer.play();
      } catch (e) {
        debugPrint("Error: $e");
      }
    }

    _playerStateSubscription =
        globalAudioPlayer.playerStateStream.listen((state) {
      if (mounted) setState(() => _isPlaying = state.playing);
    });
    _durationSubscription =
        globalAudioPlayer.durationStream.listen((newDuration) {
      if (mounted) setState(() => _duration = newDuration ?? Duration.zero);
    });
    _positionSubscription =
        globalAudioPlayer.positionStream.listen((newPosition) {
      if (mounted) setState(() => _position = newPosition);
    });
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  // Toggle global favorites
  void _toggleFavorite() {
    final currentFavorites = Set<int>.from(favoriteSongsNotifier.value);
    if (currentFavorites.contains(widget.songId)) {
      currentFavorites.remove(widget.songId);
    } else {
      currentFavorites.add(widget.songId);
    }
    favoriteSongsNotifier.value = currentFavorites;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Now Playing', style: TextStyle(fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // FAVORITE BUTTON
          ValueListenableBuilder<Set<int>>(
            valueListenable: favoriteSongsNotifier,
            builder: (context, favorites, child) {
              final isFavorite = favorites.contains(widget.songId);
              return IconButton(
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.redAccent : Colors.white),
                onPressed: _toggleFavorite,
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // BLINKING FIX: Added key: ValueKey and keepOldArtwork: true
            Hero(
              tag: 'album_art_${widget.songId}',
              child: QueryArtworkWidget(
                key: ValueKey(widget.songId),
                keepOldArtwork: true,
                id: widget.songId,
                type: ArtworkType.AUDIO,
                artworkWidth: MediaQuery.of(context).size.width - 60,
                artworkHeight: MediaQuery.of(context).size.width - 60,
                artworkBorder: BorderRadius.circular(30),
                nullArtworkWidget: Container(
                  width: MediaQuery.of(context).size.width - 60,
                  height: MediaQuery.of(context).size.width - 60,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10))
                    ],
                  ),
                  child: const Icon(Icons.music_note,
                      size: 100, color: Color(0xFF4A84F6)),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(widget.songTitle,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Text('${widget.artistName} • GG Player',
                style: const TextStyle(fontSize: 16, color: Colors.white60),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 30),

            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF4A84F6),
                inactiveTrackColor: Colors.white12,
                thumbColor: const Color(0xFF4A84F6),
              ),
              child: Slider(
                min: 0.0,
                max: _duration.inSeconds.toDouble() > 0
                    ? _duration.inSeconds.toDouble()
                    : 1.0,
                value: _position.inSeconds.toDouble().clamp(
                    0.0,
                    _duration.inSeconds.toDouble() > 0
                        ? _duration.inSeconds.toDouble()
                        : 1.0),
                onChanged: (double value) {
                  setState(() => _position = Duration(seconds: value.toInt()));
                  globalAudioPlayer.seek(_position);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(_position),
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                  Text(_formatDuration(_duration),
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                    icon: const Icon(Icons.shuffle, color: Colors.white54),
                    onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.skip_previous, size: 40),
                    onPressed: () {}),
                FloatingActionButton(
                  elevation: 0,
                  backgroundColor: const Color(0xFF4A84F6),
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  onPressed: () {
                    if (_isPlaying) {
                      globalAudioPlayer.pause();
                    } else {
                      globalAudioPlayer.play();
                    }
                  },
                  child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 30),
                ),
                IconButton(
                    icon: const Icon(Icons.skip_next, size: 40),
                    onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.repeat, color: Colors.white54),
                    onPressed: () {}),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
