import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:just_audio/just_audio.dart';
import 'video_player_screen.dart';
import '../services/tracked_audio_activity.dart';

const Color _pink = Color(0xFF8B43D1);
const Color _orange = Color(0xFFB958DB);
const Color _black = Color(0xFF171536);
const Color _canvas = Color(0xFFFBF7FD);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _videoKey = GlobalKey<VideoPlayerScreenState>();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: _canvas,
      bottomNavigationBar: wide
          ? null
          : Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(
                  context,
                ).colorScheme.copyWith(primary: _pink, secondary: _pink),
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) =>
                    setState(() => _currentIndex = index),
                backgroundColor: Colors.white,
                indicatorColor: _pink.withValues(alpha: 0.15),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: "Home",
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.feedback_outlined),
                    selectedIcon: Icon(Icons.feedback),
                    label: "Feedback",
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: "Profile",
                  ),
                ],
              ),
            ),
      body: wide
          ? Row(
              children: [
                _buildSidebar(),
                Expanded(child: _pages[_currentIndex]),
              ],
            )
          : _pages[_currentIndex],
    );
  }

  Widget _buildSidebar() {
    final labels = ['Home', 'Feedback', 'Profile'];
    final icons = [
      Icons.home_outlined,
      Icons.feedback_outlined,
      Icons.person_outline,
    ];
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Color(0xFFF7F0FB),
        border: Border(right: BorderSide(color: Color(0xFFEFE4F5))),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 30, 20, 26),
              child: Row(
                children: [
                  Image.asset(
                    'assets/logo.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Caretaker\nPortal',
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: _black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Divider(color: Color(0xFFEDE2F3)),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: Material(
                  color: _currentIndex == i ? _pink : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => setState(() => _currentIndex = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            icons[i],
                            color: _currentIndex == i ? Colors.white : _black,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            labels[i],
                            style: TextStyle(
                              color: _currentIndex == i ? Colors.white : _black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> get _pages => [_buildHome(), _buildFeedback(), _buildProfile()];

  Widget _buildHome() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 40 : 20,
            vertical: wide ? 28 : 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: wide ? 32 : 30),
              _buildBanner(),
              const SizedBox(height: 28),
              _buildPageIndicator(),
              SizedBox(height: wide ? 28 : 30),
              _buildServicesSection(),
              const SizedBox(height: 20),
              _buildSectionTitle('Training Videos', 'See all'),
              const SizedBox(height: 14),
              _buildVideoSection(),
              const SizedBox(height: 32),
              _buildSectionTitle('Audio Resources', 'See all'),
              const SizedBox(height: 14),
              _buildAudioSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: _pink.withValues(alpha: 0.12),
          foregroundColor: _pink,
          child: const Icon(Icons.person, color: _pink),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Good Morning,",
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "Sarah Johnson",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _black,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.logout, color: _black),
          tooltip: 'Logout',
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (mounted) {
              Navigator.pushReplacementNamed(context, '/login');
            }
          },
        ),
      ],
    );
  }

  Widget _buildBanner() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Container(
      height: MediaQuery.sizeOf(context).width >= 900 ? 220 : 150,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_pink, _orange, Color(0xFFF18AD0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _pink.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Check your training",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 22 : 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "materials today",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 22 : 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Access your videos and audio resources anytime.",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 100),
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: MediaQuery.sizeOf(context).width >= 900 ? 190 : 130,
                height: MediaQuery.sizeOf(context).width >= 900 ? 245 : 180,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  child: Image.asset(
                    "assets/doctor.png",
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 20,
          height: 6,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(width: 6),
        _dot(),
        _dot(),
        _dot(),
        _dot(),
      ],
    );
  }

  Widget _dot() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildServicesSection() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Our Services', 'See all'),
        const SizedBox(height: 16),
        if (wide)
          Row(
            children: [
              for (final item in const [
                ('Scaling', true),
                ('Braces', false),
                ('Prosthetic', false),
                ('Whitening', false),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                      height: 60,
                      child: Center(child: _serviceChip(item.$1, item.$2)),
                    ),
                  ),
                ),
            ],
          )
        else
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _serviceChip("Scaling", true),
                _serviceChip("Braces", false),
                _serviceChip("Prosthetic", false),
                _serviceChip("Whitening", false),
              ],
            ),
          ),
      ],
    );
  }

  Widget _serviceChip(String text, bool selected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? _pink : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE4F2)),
        boxShadow: [
          BoxShadow(
            color: _black.withValues(alpha: selected ? .12 : .04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: selected ? Colors.white : _black,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _black,
          ),
        ),
        Text(
          action,
          style: TextStyle(
            color: _pink,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  final List<String> _videoAssets = ['assets/training_video.mp4'];
  static const _videoTitle =
      'Oral Cancer - causes, symptoms, diagnosis, treatment, pathology';

  Widget _buildVideoSection() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return SizedBox(
      height: wide ? 200 : 230,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 1,
        itemBuilder: (context, index) {
          return Container(
            width: wide ? MediaQuery.sizeOf(context).width - 330 : 250,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEDE3F3)),
              boxShadow: [
                BoxShadow(
                  color: _black.withValues(alpha: .04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: wide
                ? Row(
                    children: [
                      SizedBox(
                        width: 350,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: VideoPlayerScreen(
                                key: _videoKey,
                                inline: true,
                                videoAsset: _videoAssets[index],
                                title: _videoTitle,
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: GestureDetector(
                                onTap: () =>
                                    _videoKey.currentState?.enterFullScreen(),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.fullscreen,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Oral Cancer - causes, symptoms, diagnosis, treatment, pathology',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: _black,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Caretaker Training',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            VideoPlayerScreen(
                              key: _videoKey,
                              inline: true,
                              videoAsset: _videoAssets[index],
                              title: _videoTitle,
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: GestureDetector(
                                onTap: () =>
                                    _videoKey.currentState?.enterFullScreen(),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.fullscreen,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Oral Cancer - causes, symptoms, diagnosis, treatment, pathology',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Caretaker Training',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildAudioSection() {
    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _audioTracks.length,
        itemBuilder: (context, index) {
          final track = _audioTracks[index];
          return _AudioTrackCard(
            mediaId: track['id']!,
            title: track['title']!,
            asset: track['asset']!,
          );
        },
      ),
    );
  }

  static const List<Map<String, String>> _audioTracks = [
    {
      'id': 'audio_1',
      'title': 'KXL In Depth: Oral Cancer',
      'asset': 'assets/oral_cancer_audio.mp3',
    },
    {
      'id': 'audio_2',
      'title': 'Audio Recording Track 2',
      'asset': 'assets/audio_track_2.mp3',
    },
    {
      'id': 'audio_3',
      'title': 'Audio Recording Track 3',
      'asset': 'assets/audio_track_3.mp3',
    },
    {
      'id': 'audio_4',
      'title': 'Audio Recording Track 4',
      'asset': 'assets/audio_track_4.mp3',
    },
    {
      'id': 'audio_5',
      'title': 'Audio Recording Track 5',
      'asset': 'assets/audio_track_5.mp3',
    },
    {
      'id': 'audio_6',
      'title': 'Audio Recording Track 6',
      'asset': 'assets/audio_track_6.mp3',
    },
  ];

  Widget _buildFeedback() {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.feedback_outlined,
              size: 64,
              color: _pink.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Feedback',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No feedback available yet.',
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: _black,
                  child: const Icon(
                    Icons.person,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Sarah Johnson',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Professional Caretaker',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _ProfileTile(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: 'sarah.johnson@example.com',
            color: _pink,
          ),
          _ProfileTile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: '+1 (555) 123-4567',
            color: _pink,
          ),
          _ProfileTile(
            icon: Icons.location_on_outlined,
            title: 'Location',
            subtitle: 'New York, USA',
            color: _pink,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink.withValues(alpha: 0.1),
                foregroundColor: _pink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioTrackCard extends StatefulWidget {
  final String mediaId;
  final String title;
  final String asset;
  const _AudioTrackCard({
    required this.mediaId,
    required this.title,
    required this.asset,
  });

  @override
  State<_AudioTrackCard> createState() => _AudioTrackCardState();
}

class _AudioTrackCardState extends State<_AudioTrackCard> {
  late final AudioPlayer _player;
  TrackedAudioActivity? _tracker;
  bool _playing = false;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _tracker = TrackedAudioActivity(
      player: _player,
      mediaId: widget.mediaId,
      title: widget.title,
      allowBackground: false,
    );
    _player.positionStream.listen((_) {
      if (!mounted) return;
      final processing = _player.processingState;
      if (processing == ProcessingState.ready && !_ready) {
        setState(() => _ready = true);
      }
    });
    _init();
  }

  Future<void> _init() async {
    try {
      await _player.setAsset(widget.asset);
      if (mounted) setState(() => _ready = true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
        debugPrint(
          'AudioTrackCard: failed to load asset "${widget.asset}": $e',
        );
      }
    }
  }

  Future<void> _toggle() async {
    if (_error != null || !_ready) return;
    setState(() => _playing = !_playing);
    if (_playing) {
      await _player.play();
    } else {
      await _player.pause();
    }
  }

  @override
  void dispose() {
    _tracker?.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: _error == null
            ? _pink.withValues(alpha: 0.05)
            : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _error == null ? const Color(0xFFEFE4F5) : Colors.red.shade200,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 40,
            decoration: BoxDecoration(
              color: _pink,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.headphones, size: 28, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 10),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Audio asset not found',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red.shade600, fontSize: 10),
              ),
            )
          else
            IconButton(
              icon: Icon(
                _playing ? Icons.pause : Icons.play_arrow,
                color: _pink,
                size: 24,
              ),
              style: IconButton.styleFrom(
                backgroundColor: _pink.withValues(alpha: .10),
              ),
              onPressed: _ready ? _toggle : null,
              tooltip: _ready ? 'Play ${widget.title}' : 'Loading…',
            ),
          StreamBuilder<Duration>(
            stream: _player.positionStream,
            builder: (context, snapshot) {
              final total = _player.duration?.inMilliseconds ?? 0;
              final elapsed = (snapshot.data ?? Duration.zero).inMilliseconds
                  .clamp(0, total);
              String time(int ms) {
                final seconds = ms ~/ 1000;
                return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
              }

              return Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                    ),
                    child: Slider(
                      activeColor: _pink,
                      value: elapsed.toDouble(),
                      max: total > 0 ? total.toDouble() : 1,
                      onChanged: !_ready || total == 0
                          ? null
                          : (value) {
                              _tracker?.beforeSeek();
                              _player.seek(
                                Duration(milliseconds: value.round()),
                              );
                            },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(time(elapsed), style: const TextStyle(fontSize: 12)),
                      Text(time(total), style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

