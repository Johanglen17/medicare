import 'package:flutter/material.dart';
import 'video_player_screen.dart';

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
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: _canvas,
      bottomNavigationBar: wide ? null : Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: _pink,
                secondary: _pink,
              ),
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
          ? Row(children: [ _buildSidebar(), Expanded(child: _pages[_currentIndex]) ])
          : _pages[_currentIndex],
    );
  }

  Widget _buildSidebar() {
    final labels = ['Home', 'Feedback', 'Profile'];
    final icons = [Icons.home_outlined, Icons.feedback_outlined, Icons.person_outline];
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Color(0xFFF7F0FB),
        border: Border(right: BorderSide(color: Color(0xFFEFE4F5))),
      ),
      child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(28, 30, 20, 26), child: Row(children: [
          Image.asset('assets/logo.png', width: 48, height: 48, fit: BoxFit.contain),
          const SizedBox(width: 10),
          const Expanded(child: Text('Caretaker\nPortal', style: TextStyle(fontSize: 20, height: 1.1, fontWeight: FontWeight.w800, color: _black))),
        ])),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: Divider(color: Color(0xFFEDE2F3))),
        const SizedBox(height: 18),
        for (var i = 0; i < labels.length; i++)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Material(
            color: _currentIndex == i ? _pink : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(borderRadius: BorderRadius.circular(15), onTap: () => setState(() => _currentIndex = i),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15), child: Row(children: [
                Icon(icons[i], color: _currentIndex == i ? Colors.white : _black),
                const SizedBox(width: 16), Text(labels[i], style: TextStyle(color: _currentIndex == i ? Colors.white : _black, fontWeight: FontWeight.w600)),
              ])),
            ),
          )),
      ])),
    );
  }

  List<Widget> get _pages => [
        _buildHome(),
        _buildFeedback(),
        _buildProfile(),
      ];

  Widget _buildHome() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 20, vertical: wide ? 24 : 20),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: wide ? 22 : 30),
              _buildBanner(),
              const SizedBox(height: 20),
              _buildPageIndicator(),
              SizedBox(height: wide ? 24 : 30),
              _buildServicesSection(),
              const SizedBox(height: 16),
              _buildSectionTitle('Training Videos', 'See all'),
              const SizedBox(height: 14),
              _buildVideoSection(),
              const SizedBox(height: 30),
              _buildSectionTitle('Audio Resources', 'See all'),
              const SizedBox(height: 14),
              _buildAudioSection(),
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
          backgroundColor: _pink.withValues(alpha: 0.72),
          child: const Icon(Icons.person, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Good Morning,",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            Text(
              "Sarah Johnson",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _black),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.logout, color: _black),
          tooltip: 'Logout',
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: MediaQuery.sizeOf(context).width >= 900 ? 250 : 170,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_pink, _orange, Color(0xFFF18AD0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 20, right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Check your training\nmaterials today",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Access your videos\nand audio now!",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 120),
            ],
          ),
        ),
        Positioned(
          right: MediaQuery.sizeOf(context).width >= 900 ? 20 : -10,
          top: MediaQuery.sizeOf(context).width >= 900 ? -12 : -30,
          width: MediaQuery.sizeOf(context).width >= 900 ? 210 : 150,
          height: MediaQuery.sizeOf(context).width >= 900 ? 265 : 200,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomRight: Radius.circular(25),
            ),
            child: Image.asset(
              "assets/doctor.png",
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 18,
          height: 6,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(width: 5),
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
      children: [
        _buildSectionTitle('Our Services', 'See all'),
        const SizedBox(height: 16),
        if (wide)
          Row(children: [
            for (final item in const [('Scaling', true), ('Braces', false), ('Prosthetic', false), ('Whitening', false)])
              Expanded(child: Padding(padding: const EdgeInsets.only(right: 12), child: SizedBox(height: 64, child: Center(child: _serviceChip(item.$1, item.$2))))),
          ])
        else SizedBox(
          height: 44,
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
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDE4F2)),
      boxShadow: [BoxShadow(color: _pink.withValues(alpha: selected ? .18 : .08), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: selected ? Colors.white : _black,
          fontWeight: FontWeight.w600,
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
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: _black),
        ),
        Text(
          action,
          style: const TextStyle(color: _pink, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  final List<String> _videoAssets = [
    'assets/training_video.mp4',
  ];

  Widget _buildVideoSection() {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return SizedBox(
      height: wide ? 205 : 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 1,
        itemBuilder: (context, index) {
          return Container(
            width: wide ? MediaQuery.sizeOf(context).width - 310 : 260,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFEDE3F3)),
              boxShadow: [BoxShadow(color: _black.withValues(alpha: .06), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            clipBehavior: Clip.none,
            child: wide ? Row(children: [
              SizedBox(width: 370, child: Stack(children: [
                Positioned.fill(child: VideoPlayerScreen(inline: true, videoAsset: _videoAssets[index])),
                Positioned(right: 8, bottom: 8, child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoAsset: _videoAssets[index]))),
                  child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.fullscreen, color: Colors.white, size: 20)),
                )),
              ])),
              Expanded(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.start, children: [
                const Text('Oral Cancer - causes, symptoms, diagnosis, treatment, pathology', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19, color: _black)),
                const SizedBox(height: 8), Text('Caretaker Training', style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
              ]))),
            ]) : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      VideoPlayerScreen(
                        inline: true,
                        videoAsset: _videoAssets[index],
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VideoPlayerScreen(
                                videoAsset: _videoAssets[index],
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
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
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Caretaker Training',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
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
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            width: 220,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: _pink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  decoration: BoxDecoration(
                    color: _pink,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(12),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.headphones,
                        size: 32, color: Colors.white),
                  ),
                ),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      'Audio Recording\nTrack',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeedback() {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.feedback_outlined, size: 64, color: _pink.withValues(alpha: 0.3)),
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
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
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
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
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
