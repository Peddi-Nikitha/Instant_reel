import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../shared/models/mood_model.dart';

// Static mock media item
class _MockMedia {
  final String id;
  final bool isVideo;
  final Color color;
  final String emoji;

  const _MockMedia({
    required this.id,
    required this.isVideo,
    required this.color,
    required this.emoji,
  });
}

final _mockMediaList = [
  _MockMedia(id: '1',  isVideo: false, color: const Color(0xFF2D1F3A), emoji: '🌅'),
  _MockMedia(id: '2',  isVideo: false, color: const Color(0xFF1A2D2A), emoji: '🌿'),
  _MockMedia(id: '3',  isVideo: true,  color: const Color(0xFF1F1A2D), emoji: '🎬'),
  _MockMedia(id: '4',  isVideo: false, color: const Color(0xFF2D2A1A), emoji: '🌸'),
  _MockMedia(id: '5',  isVideo: false, color: const Color(0xFF1A1F2D), emoji: '🏔️'),
  _MockMedia(id: '6',  isVideo: true,  color: const Color(0xFF2D1A1A), emoji: '🎭'),
  _MockMedia(id: '7',  isVideo: false, color: const Color(0xFF1A2A1F), emoji: '🌊'),
  _MockMedia(id: '8',  isVideo: false, color: const Color(0xFF2A1A2D), emoji: '🌙'),
  _MockMedia(id: '9',  isVideo: false, color: const Color(0xFF2D2D1A), emoji: '☀️'),
  _MockMedia(id: '10', isVideo: true,  color: const Color(0xFF1A2D1A), emoji: '🎵'),
  _MockMedia(id: '11', isVideo: false, color: const Color(0xFF2A1F1A), emoji: '🏠'),
  _MockMedia(id: '12', isVideo: false, color: const Color(0xFF1A1A2D), emoji: '🎉'),
  _MockMedia(id: '13', isVideo: false, color: const Color(0xFF2D1A2A), emoji: '🥂'),
  _MockMedia(id: '14', isVideo: true,  color: const Color(0xFF1F2D1A), emoji: '💃'),
  _MockMedia(id: '15', isVideo: false, color: const Color(0xFF2A2D1A), emoji: '🌺'),
  _MockMedia(id: '16', isVideo: false, color: const Color(0xFF1A2D2D), emoji: '⛅'),
  _MockMedia(id: '17', isVideo: false, color: const Color(0xFF2D1F1A), emoji: '🎂'),
  _MockMedia(id: '18', isVideo: true,  color: const Color(0xFF1A1F1A), emoji: '🤝'),
];

class MediaPickerScreen extends StatefulWidget {
  final String selectedMood;

  const MediaPickerScreen({super.key, required this.selectedMood});

  @override
  State<MediaPickerScreen> createState() => _MediaPickerScreenState();
}

class _MediaPickerScreenState extends State<MediaPickerScreen> {
  final Set<String> _selected = {};

  MoodModel get _mood => appMoods.firstWhere(
        (m) => m.id == widget.selectedMood,
        orElse: () => appMoods.last,
      );

  void _toggleSelect(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        if (_selected.length < 20) {
          _selected.add(id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Maximum 20 items allowed'),
              backgroundColor: AppColors.error,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  void _proceed() {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least 1 photo or video'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    context.push(
      AppRoutes.customize,
      extra: {'mood': widget.selectedMood, 'mediaIds': _selected.toList()},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildGrid()),
            if (_selected.isNotEmpty) _buildBottomBar(),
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
                Row(
                  children: [
                    Text(_mood.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      _mood.label,
                      style: TextStyle(
                        color: _mood.primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Select up to 20 photos & videos  •  ${_selected.length} selected',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (_selected.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _selected.clear()),
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: _mockMediaList.length,
      itemBuilder: (context, index) {
        final item = _mockMediaList[index];
        final isSelected = _selected.contains(item.id);
        final selectionIndex = _selected.toList().indexOf(item.id);

        return GestureDetector(
          onTap: () => _toggleSelect(item.id),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Placeholder colored tile
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                color: isSelected
                    ? Color.lerp(item.color, _mood.primaryColor, 0.3)
                    : item.color,
                child: Center(
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 34),
                  ),
                ),
              ),

              // Selected colour tint
              if (isSelected)
                Container(
                  color: _mood.primaryColor.withAlpha(60),
                ),

              // Video badge
              if (item.isVideo)
                const Positioned(
                  bottom: 6,
                  left: 6,
                  child: Icon(Icons.play_circle_filled_rounded,
                      color: Colors.white70, size: 20),
                ),

              // Selection number badge
              Positioned(
                top: 6,
                right: 6,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? _mood.primaryColor : Colors.black45,
                    border: Border.all(
                      color: isSelected
                          ? _mood.primaryColor
                          : Colors.white54,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Text(
                            '${selectionIndex + 1}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        )
            .animate(
              delay: Duration(milliseconds: index < 18 ? index * 35 : 0),
            )
            .fadeIn(duration: 300.ms)
            .scale(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1.0, 1.0),
              duration: 300.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_selected.length} item${_selected.length == 1 ? '' : 's'} selected',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const Text(
                  'Next: Customize your reel',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _proceed,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(100),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, color: Colors.black, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1, end: 0, curve: Curves.easeOutCubic);
  }
}
