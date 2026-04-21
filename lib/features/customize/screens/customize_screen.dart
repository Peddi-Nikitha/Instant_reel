import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../shared/models/reel_job.dart';
import '../../../shared/models/mood_model.dart';
import '../../../shared/widgets/gradient_button.dart';

class CustomizeScreen extends StatefulWidget {
  final String mood;
  final List<String> mediaIds;

  const CustomizeScreen({
    super.key,
    required this.mood,
    required this.mediaIds,
  });

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  final _titleController = TextEditingController();
  String _selectedVoice = 'warm';
  String _selectedMusic = 'auto';

  MoodModel get _mood => appMoods.firstWhere(
        (m) => m.id == widget.mood,
        orElse: () => appMoods.last,
      );

  final _voiceOptions = const [
    ('warm', '🎙️', 'Warm & Tender'),
    ('cinematic', '🎬', 'Cinematic'),
    ('energetic', '⚡', 'Energetic'),
    ('poetic', '📖', 'Poetic'),
  ];

  final _musicOptions = const [
    ('auto', '✨', 'Auto (AI picks best)'),
    ('orchestral', '🎻', 'Orchestral'),
    ('acoustic', '🎸', 'Acoustic'),
    ('hiphop', '🎤', 'Hip-Hop Beats'),
    ('ambient', '🌊', 'Ambient'),
    ('pop', '🎵', 'Upbeat Pop'),
  ];

  @override
  void initState() {
    super.initState();
    _titleController.text = '${_mood.label} Memories';
    _selectedVoice = _mood.voiceTone.split(',').first.trim();
    if (!['warm', 'cinematic', 'energetic', 'poetic'].contains(_selectedVoice)) {
      _selectedVoice = 'warm';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _generate() {
    final job = ReelJob(
      id: const Uuid().v4(),
      mood: widget.mood,
      mediaIds: widget.mediaIds,
      title: _titleController.text.trim().isEmpty
          ? '${_mood.label} Memories'
          : _titleController.text.trim(),
      voiceStyle: _selectedVoice,
      musicGenre: _selectedMusic,
      createdAt: DateTime.now(),
    );
    context.push(AppRoutes.generation, extra: job);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleInput().animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Voice Style').animate().fadeIn(delay: 150.ms),
                    const SizedBox(height: 12),
                    _buildVoiceOptions().animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Background Music').animate().fadeIn(delay: 250.ms),
                    const SizedBox(height: 12),
                    _buildMusicOptions().animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 28),
                    _buildSummaryCard().animate().fadeIn(delay: 350.ms),
                    const SizedBox(height: 32),
                    GradientButton(
                      label: '🎬  Generate My Reel',
                      onTap: _generate,
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.textPrimary, size: 18),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customize Reel',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Step 3 of 3 • ${widget.mediaIds.length} items selected',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Reel Title'),
        const SizedBox(height: 12),
        TextField(
          controller: _titleController,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'e.g. Our Paris Adventure 2024',
            hintStyle: const TextStyle(color: AppColors.textMuted),
            prefixIcon: Text(
              _mood.emoji,
              style: const TextStyle(fontSize: 20),
            ).paddingAll(12),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildVoiceOptions() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _voiceOptions.map((option) {
        final isSelected = _selectedVoice == option.$1;
        return GestureDetector(
          onTap: () => setState(() => _selectedVoice = option.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? _mood.primaryColor.withOpacity(0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? _mood.primaryColor
                    : AppColors.surfaceBorder,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(option.$2, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  option.$3,
                  style: TextStyle(
                    color: isSelected ? _mood.primaryColor : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMusicOptions() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _musicOptions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final option = _musicOptions[i];
        final isSelected = _selectedMusic == option.$1;
        return GestureDetector(
          onTap: () => setState(() => _selectedMusic = option.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? _mood.primaryColor.withOpacity(0.1)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? _mood.primaryColor : AppColors.surfaceBorder,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(option.$2, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    option.$3,
                    style: TextStyle(
                      color: isSelected ? _mood.primaryColor : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle_rounded,
                      color: _mood.primaryColor, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Reel Summary',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          _SummaryRow(icon: '🎭', label: 'Mood', value: _mood.label),
          _SummaryRow(
              icon: '🖼️',
              label: 'Media',
              value: '${widget.mediaIds.length} items'),
          _SummaryRow(
              icon: '🎙️',
              label: 'Voice',
              value: _voiceOptions
                  .firstWhere((v) => v.$1 == _selectedVoice)
                  .$3),
          _SummaryRow(
              icon: '🎵',
              label: 'Music',
              value: _musicOptions
                  .firstWhere((m) => m.$1 == _selectedMusic)
                  .$3),
          _SummaryRow(icon: '⏱️', label: 'Est. Duration', value: '~30–60 sec'),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension PaddingExtension on Widget {
  Widget paddingAll(double value) => Padding(
        padding: EdgeInsets.all(value),
        child: this,
      );
}
