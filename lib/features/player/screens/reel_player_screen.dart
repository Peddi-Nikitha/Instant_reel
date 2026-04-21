import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../shared/models/mood_model.dart';

class ReelPlayerScreen extends StatefulWidget {
  final String reelUrl;
  final String reelTitle;

  const ReelPlayerScreen({
    super.key,
    required this.reelUrl,
    required this.reelTitle,
  });

  @override
  State<ReelPlayerScreen> createState() => _ReelPlayerScreenState();
}

class _ReelPlayerScreenState extends State<ReelPlayerScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _progressController;
  bool _isPlaying = false;
  bool _showShareBanner = false;

  // Detect mood from URL / title for styling
  MoodModel get _mood {
    final title = widget.reelTitle.toLowerCase();
    for (final m in appMoods) {
      if (title.contains(m.id) || title.contains(m.label.toLowerCase())) {
        return m;
      }
    }
    return appMoods.last;
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 32),
    );

    // Auto-start "playback" after a short delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isPlaying = true);
        _progressController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _progressController.forward();
      } else {
        _progressController.stop();
      }
    });
  }

  Future<void> _shareReel() async {
    setState(() => _showShareBanner = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showShareBanner = false);
    });
    await Share.share(
      '🎬 Check out my cinematic memory reel — "${widget.reelTitle}" — created with Memory Reel AI!',
      subject: widget.reelTitle,
    );
  }

  void _saveToGallery() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Saved to gallery!'),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Cinematic background
          _buildCinematicBackground(),

          // Letterbox top fade
          _buildLetterboxTop(),

          // Letterbox bottom fade
          _buildLetterboxBottom(),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const Spacer(),
                _buildCenterVisual(),
                const Spacer(),
                _buildProgressBar(),
                const SizedBox(height: 20),
                _buildActionButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Success share banner
          if (_showShareBanner) _buildShareBanner(),
        ],
      ),
    );
  }

  Widget _buildCinematicBackground() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2 + (_pulseController.value * 0.15),
              colors: [
                _mood.primaryColor.withAlpha(
                    (30 + (_pulseController.value * 20)).toInt()),
                Colors.black,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLetterboxTop() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 100,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  Widget _buildLetterboxBottom() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 200,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go(AppRoutes.home),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.close_rounded, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.reelTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Text(_mood.emoji,
                        style: const TextStyle(fontSize: 11)),
                    const SizedBox(width: 4),
                    Text(
                      _mood.label,
                      style: TextStyle(
                          color: _mood.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.success.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withAlpha(80)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 12),
                SizedBox(width: 4),
                Text(
                  'Ready',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3);
  }

  Widget _buildCenterVisual() {
    return Column(
      children: [
        // Play/Pause button with glow
        GestureDetector(
          onTap: _togglePlay,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final glow = 20.0 + (_pulseController.value * 30.0);
              return Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [_mood.primaryColor, _mood.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _mood.primaryColor.withAlpha(
                          _isPlaying ? 120 : 60),
                      blurRadius: glow,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  _isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.black,
                  size: 44,
                ),
              );
            },
          ),
        ).animate().scale(
              curve: Curves.elasticOut,
              duration: 700.ms,
              delay: 300.ms,
            ),

        const SizedBox(height: 28),

        // Reel title cinematic style
        Text(
          widget.reelTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            height: 1.3,
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),

        const SizedBox(height: 10),

        // Animated "captions" ticker
        _buildCaptionTicker(),
      ],
    );
  }

  Widget _buildCaptionTicker() {
    final captions = [
      '"Every moment tells a story..."',
      '"A journey worth remembering..."',
      '"Time flies, memories stay..."',
      '"The best chapters of your life..."',
    ];

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: captions.length - 1),
      duration: const Duration(seconds: 12),
      builder: (context, value, _) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          child: Text(
            captions[value % captions.length],
            key: ValueKey(value),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withAlpha(180),
              fontSize: 14,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.3,
            ),
          ),
        );
      },
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AnimatedBuilder(
                animation: _progressController,
                builder: (context, _) {
                  final seconds =
                      (_progressController.value * 32).toInt();
                  final m = seconds ~/ 60;
                  final s = seconds % 60;
                  return Text(
                    '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 12),
                  );
                },
              ),
              const Text(
                '0:32',
                style: TextStyle(color: Colors.white30, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progressController.value,
                  backgroundColor: Colors.white12,
                  valueColor:
                      AlwaysStoppedAnimation(_mood.primaryColor),
                  minHeight: 4,
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Save
          _CircleAction(
            icon: Icons.download_rounded,
            label: 'Save',
            onTap: _saveToGallery,
          ),
          const SizedBox(width: 12),

          // Share (main CTA)
          Expanded(
            child: GestureDetector(
              onTap: _shareReel,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_mood.primaryColor, _mood.secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _mood.primaryColor.withAlpha(100),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share_rounded,
                        color: Colors.black, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Share Reel',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Redo
          _CircleAction(
            icon: Icons.refresh_rounded,
            label: 'Redo',
            onTap: () => context.go(AppRoutes.moodSelector),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.4);
  }

  Widget _buildShareBanner() {
    return Positioned(
      top: 80,
      left: 24,
      right: 24,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.success.withAlpha(230),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              'Reel shared successfully!',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ).animate().slideY(begin: -0.5).fadeIn(),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
