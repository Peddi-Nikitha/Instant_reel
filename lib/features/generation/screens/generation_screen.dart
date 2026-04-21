import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../shared/models/reel_job.dart';
import '../../../shared/models/mood_model.dart';

class GenerationScreen extends StatefulWidget {
  final ReelJob job;

  const GenerationScreen({super.key, required this.job});

  @override
  State<GenerationScreen> createState() => _GenerationScreenState();
}

class _GenerationScreenState extends State<GenerationScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _progressController;
  // ignore: unused_field
  ReelJobStatus _status = ReelJobStatus.pending;
  double _progress = 0.0;
  int _currentStepIndex = 0;
  Timer? _simulationTimer;

  MoodModel get _mood => appMoods.firstWhere(
        (m) => m.id == widget.job.mood,
        orElse: () => appMoods.last,
      );

  final _steps = [
    (ReelJobStatus.generatingStory, '✍️', 'Writing your story...', 0.25),
    (ReelJobStatus.generatingVoice, '🎙️', 'Generating voiceover...', 0.50),
    (ReelJobStatus.renderingVideo, '🎬', 'Rendering your cinematic reel...', 0.85),
    (ReelJobStatus.completed, '✨', 'Your reel is ready!', 1.0),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _progressController = AnimationController(vsync: this, duration: 1.seconds);
    _startSimulation();
  }

  void _startSimulation() {
    // In production: poll backend job status endpoint
    // Here we simulate the pipeline for demo
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final targetProgress = _currentStepIndex < _steps.length
          ? _steps[_currentStepIndex].$4
          : 1.0;

      if (_progress < targetProgress) {
        setState(() {
          _progress = (_progress + 0.004).clamp(0.0, targetProgress);
        });
      } else if (_currentStepIndex < _steps.length - 1) {
        setState(() {
          _currentStepIndex++;
          _status = _steps[_currentStepIndex].$1;
        });
      } else if (_progress >= 1.0) {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) _onCompleted();
        });
      }
    });
  }

  void _onCompleted() {
    context.pushReplacement(
      AppRoutes.reelPlayer,
      extra: {
        'reelUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        'reelTitle': widget.job.title,
      },
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    _simulationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [
                _mood.primaryColor.withOpacity(0.12),
                AppColors.background,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  _buildPulsingIcon(),
                  const SizedBox(height: 48),
                  _buildTitle(),
                  const SizedBox(height: 32),
                  _buildProgressBar(),
                  const SizedBox(height: 24),
                  _buildStepsList(),
                  const Spacer(),
                  _buildDisclaimer(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPulsingIcon() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 1.0 + (_pulseController.value * 0.08);
        final glow = 20.0 + (_pulseController.value * 20.0);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_mood.primaryColor, _mood.secondaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: _mood.primaryColor.withOpacity(0.5),
                  blurRadius: glow,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _mood.emoji,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),
        );
      },
    ).animate().scale(
          begin: const Offset(0.5, 0.5),
          curve: Curves.elasticOut,
          duration: 900.ms,
        );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          widget.job.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Cinzel',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
        const SizedBox(height: 8),
        const Text(
          'AI is creating your cinematic story',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(_progress * 100).toInt()}%',
              style: TextStyle(
                color: _mood.primaryColor,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            Text(
              _currentStepIndex < _steps.length
                  ? _steps[_currentStepIndex].$3
                  : 'Done!',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: AppColors.surfaceBorder,
            valueColor: AlwaysStoppedAnimation(_mood.primaryColor),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildStepsList() {
    return Column(
      children: _steps.asMap().entries.map((entry) {
        final i = entry.key;
        final step = entry.value;
        final isDone = _progress >= step.$4;
        final isCurrent = i == _currentStepIndex && !isDone;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: i <= _currentStepIndex ? 1.0 : 0.35,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? _mood.primaryColor
                        : isCurrent
                            ? _mood.primaryColor.withOpacity(0.2)
                            : AppColors.surfaceElevated,
                    border: Border.all(
                      color: isDone || isCurrent
                          ? _mood.primaryColor
                          : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded, color: Colors.black, size: 18)
                        : isCurrent
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _mood.primaryColor,
                                ),
                              )
                            : Text(
                                step.$2,
                                style: const TextStyle(fontSize: 14),
                              ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  step.$3,
                  style: TextStyle(
                    color: isDone
                        ? AppColors.textPrimary
                        : isCurrent
                            ? _mood.primaryColor
                            : AppColors.textMuted,
                    fontWeight: isCurrent || isDone
                        ? FontWeight.w600
                        : FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: _mood.primaryColor, size: 18),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Please keep the app open while your reel is being created. This usually takes 30–90 seconds.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }
}
