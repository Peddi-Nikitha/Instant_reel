import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/demo_gallery_items.dart';
import '../../../shared/models/mood_model.dart';
import '../../../shared/models/reel_job.dart';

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
  final _promptController = TextEditingController();

  final _videoBlocks = <_TimelineBlock>[];
  final _textBlocks = <_TimelineBlock>[];
  final _fxBlocks = <_TimelineBlock>[];
  final _musicBlocks = <_TimelineBlock>[];
  final _voiceBlocks = <_TimelineBlock>[];

  Timer? _playbackTimer;
  Timer? _aiStepTimer;

  String _selectedVideoTheme = 'cinematic';
  String _selectedVoiceStyle = 'warm';
  String _selectedMusic = 'auto';
  bool _isAiVoiceEnabled = true;

  bool _isPreviewPlaying = false;
  bool _isAiEditing = false;
  bool _aiEditCompleted = false;
  int _activeAiStep = -1;
  double _aiProgress = 0;
  double _playheadSeconds = 0;

  String _activeTool = 'media';
  String _selectedTrack = 'V1';
  String? _selectedBlockId;
  String _activeNarrativeText = '';
  String _aiStatusMessage =
      'AI editor ready. Add manually or click Edit with AI.';

  int _manualInsertCounter = 0;

  MoodModel get _mood => appMoods.firstWhere(
        (m) => m.id == widget.mood,
        orElse: () => appMoods.last,
      );

  static const _videoThemeOptions = [
    ('cinematic', 'Cinematic Film'),
    ('warm', 'Classic Memories'),
    ('energetic', 'Travel Montage'),
    ('poetic', 'Dreamy Story'),
  ];

  static const _voiceOptions = [
    ('warm', 'Warm & Tender'),
    ('cinematic', 'Cinematic'),
    ('energetic', 'Energetic'),
    ('poetic', 'Poetic'),
  ];

  static const _musicOptions = [
    ('auto', 'Auto'),
    ('orchestral', 'Orchestral'),
    ('acoustic', 'Acoustic'),
    ('hiphop', 'Hip-Hop'),
    ('ambient', 'Ambient'),
    ('pop', 'Pop'),
  ];

  static const _sidebarTools = [
    _EditorTool(
      key: 'media',
      label: 'Media',
      icon: Icons.video_collection_outlined,
    ),
    _EditorTool(
      key: 'audio',
      label: 'Audio',
      icon: Icons.library_music_outlined,
    ),
    _EditorTool(
      key: 'text',
      label: 'Text',
      icon: Icons.text_fields_rounded,
    ),
    _EditorTool(
      key: 'animation',
      label: 'Animation',
      icon: Icons.animation_outlined,
    ),
    _EditorTool(
      key: 'transition',
      label: 'Transition',
      icon: Icons.compare_arrows_rounded,
    ),
    _EditorTool(
      key: 'effects',
      label: 'Effects',
      icon: Icons.auto_awesome_outlined,
    ),
    _EditorTool(
      key: 'sticker',
      label: 'Stickers',
      icon: Icons.emoji_emotions_outlined,
    ),
    _EditorTool(
      key: 'filter',
      label: 'Filters',
      icon: Icons.color_lens_outlined,
    ),
  ];

  static final Map<String, List<_EditorAsset>> _assetLibrary = {
    'audio': const [
      _EditorAsset(
        id: 'audio1',
        title: 'Trending Pop Beat',
        subtitle: '120 BPM, Gen Z',
        track: 'A1',
        duration: 12,
        color: Color(0xFF28426A),
      ),
      _EditorAsset(
        id: 'audio2',
        title: 'Wedding Piano',
        subtitle: 'Soft emotional',
        track: 'A1',
        duration: 14,
        color: Color(0xFF3A3560),
      ),
      _EditorAsset(
        id: 'audio3',
        title: 'Travel Vlog Drums',
        subtitle: 'Energetic',
        track: 'A1',
        duration: 10,
        color: Color(0xFF304D73),
      ),
      _EditorAsset(
        id: 'audio4',
        title: 'Lo-Fi Night',
        subtitle: 'Ambient chill',
        track: 'A1',
        duration: 15,
        color: Color(0xFF2E3A57),
      ),
      _EditorAsset(
        id: 'audio5',
        title: 'Cinematic Rise',
        subtitle: 'Trailer style',
        track: 'A1',
        duration: 8,
        color: Color(0xFF3E2F55),
      ),
    ],
    'text': const [
      _EditorAsset(
        id: 'text1',
        title: 'Bold Hook Title',
        subtitle: 'TikTok opener',
        track: 'T1',
        duration: 3,
        color: Color(0xFF55335A),
      ),
      _EditorAsset(
        id: 'text2',
        title: 'Story Caption',
        subtitle: 'Narrative line',
        track: 'T1',
        duration: 3.8,
        color: Color(0xFF643A5F),
      ),
      _EditorAsset(
        id: 'text3',
        title: 'Typewriter Lower Third',
        subtitle: 'Cinematic',
        track: 'T1',
        duration: 2.8,
        color: Color(0xFF573B73),
      ),
      _EditorAsset(
        id: 'text4',
        title: 'Neon Subtitle',
        subtitle: 'Reels style',
        track: 'T1',
        duration: 2.5,
        color: Color(0xFF643D6A),
      ),
    ],
    'animation': const [
      _EditorAsset(
        id: 'anim1',
        title: 'Ken Burns Zoom',
        subtitle: 'Subtle in/out',
        track: 'FX',
        duration: 3.5,
        color: Color(0xFF6A5A2B),
      ),
      _EditorAsset(
        id: 'anim2',
        title: '3D Camera Push',
        subtitle: 'Parallax feel',
        track: 'FX',
        duration: 3,
        color: Color(0xFF6F5F38),
      ),
      _EditorAsset(
        id: 'anim3',
        title: 'Bounce Intro',
        subtitle: 'Beat synced',
        track: 'FX',
        duration: 2,
        color: Color(0xFF6C4F2F),
      ),
      _EditorAsset(
        id: 'anim4',
        title: 'Slow Motion 40%',
        subtitle: 'Hero shot',
        track: 'FX',
        duration: 2.8,
        color: Color(0xFF745C3B),
      ),
    ],
    'transition': const [
      _EditorAsset(
        id: 'tr1',
        title: 'Whip Pan',
        subtitle: 'Fast movement',
        track: 'FX',
        duration: 1.2,
        color: Color(0xFF6A4A2F),
      ),
      _EditorAsset(
        id: 'tr2',
        title: 'Film Dissolve',
        subtitle: 'Classic cinematic',
        track: 'FX',
        duration: 1.5,
        color: Color(0xFF655A33),
      ),
      _EditorAsset(
        id: 'tr3',
        title: 'Flash Cut',
        subtitle: 'High-energy',
        track: 'FX',
        duration: 0.9,
        color: Color(0xFF66483A),
      ),
      _EditorAsset(
        id: 'tr4',
        title: 'Glitch Swipe',
        subtitle: 'Gen Z style',
        track: 'FX',
        duration: 1.1,
        color: Color(0xFF704341),
      ),
    ],
    'effects': const [
      _EditorAsset(
        id: 'fx1',
        title: 'Light Leak',
        subtitle: 'Vintage warm',
        track: 'FX',
        duration: 3,
        color: Color(0xFF755A38),
      ),
      _EditorAsset(
        id: 'fx2',
        title: 'Glow Bloom',
        subtitle: 'Dreamy highlight',
        track: 'FX',
        duration: 2.6,
        color: Color(0xFF6A4F59),
      ),
      _EditorAsset(
        id: 'fx3',
        title: 'Motion Blur',
        subtitle: 'Action sequence',
        track: 'FX',
        duration: 2,
        color: Color(0xFF5C5A62),
      ),
      _EditorAsset(
        id: 'fx4',
        title: 'Grain Overlay',
        subtitle: 'Film texture',
        track: 'FX',
        duration: 4,
        color: Color(0xFF524E42),
      ),
    ],
    'sticker': const [
      _EditorAsset(
        id: 'stk1',
        title: 'Sparkle Burst',
        subtitle: 'Celebration',
        track: 'T1',
        duration: 1.8,
        color: Color(0xFF724D6B),
      ),
      _EditorAsset(
        id: 'stk2',
        title: 'Travel Pin',
        subtitle: 'Location marker',
        track: 'T1',
        duration: 2.3,
        color: Color(0xFF6D4F7A),
      ),
      _EditorAsset(
        id: 'stk3',
        title: 'Heart Frame',
        subtitle: 'Wedding moment',
        track: 'T1',
        duration: 2.5,
        color: Color(0xFF7C4D60),
      ),
      _EditorAsset(
        id: 'stk4',
        title: 'Retro Emoji Pack',
        subtitle: 'Playful',
        track: 'T1',
        duration: 2,
        color: Color(0xFF66538A),
      ),
    ],
    'filter': const [
      _EditorAsset(
        id: 'flt1',
        title: 'Teal & Orange',
        subtitle: 'Blockbuster look',
        track: 'FX',
        duration: 6,
        color: Color(0xFF3E5C63),
      ),
      _EditorAsset(
        id: 'flt2',
        title: 'Warm Skin Tone',
        subtitle: 'Portrait boost',
        track: 'FX',
        duration: 5,
        color: Color(0xFF6F5B44),
      ),
      _EditorAsset(
        id: 'flt3',
        title: 'Vibrant Social',
        subtitle: 'Insta pop',
        track: 'FX',
        duration: 4,
        color: Color(0xFF4E596A),
      ),
      _EditorAsset(
        id: 'flt4',
        title: 'Monochrome Film',
        subtitle: 'Black and white',
        track: 'FX',
        duration: 4,
        color: Color(0xFF4F4F58),
      ),
    ],
  };

  List<DemoGalleryItem> get _selectedMedia {
    final mediaById = {for (final item in demoGalleryItems) item.id: item};
    final selected = widget.mediaIds
        .map((id) => mediaById[id])
        .whereType<DemoGalleryItem>()
        .toList();
    return selected.isEmpty ? demoGalleryItems.take(4).toList() : selected;
  }

  List<_EditorAsset> get _activeAssets {
    if (_activeTool == 'media') {
      return _selectedMedia
          .map(
            (item) => _EditorAsset(
              id: item.id,
              title: item.title,
              subtitle: item.category,
              track: 'V1',
              duration: 2.4,
              color: const Color(0xFF3A5E8D),
            ),
          )
          .toList();
    }
    return _assetLibrary[_activeTool] ?? const [];
  }

  List<_AiEditStep> get _aiSteps {
    return [
      const _AiEditStep(
        title: 'Analyzing scenes',
        subtitle: 'Detecting faces, emotion, and composition.',
      ),
      const _AiEditStep(
        title: 'Arranging story order',
        subtitle: 'Optimizing pacing and visual rhythm.',
      ),
      const _AiEditStep(
        title: 'Adding transitions and animation',
        subtitle: 'Applying smooth cuts, zooms, and motion curves.',
      ),
      const _AiEditStep(
        title: 'Creating text narrative',
        subtitle: 'Writing catchy captions and story titles.',
      ),
      const _AiEditStep(
        title: 'Mixing music',
        subtitle: 'Matching beats and balancing audio levels.',
      ),
      if (_isAiVoiceEnabled)
        const _AiEditStep(
          title: 'Generating AI voice',
          subtitle: 'Recording narration and syncing with cuts.',
        ),
      const _AiEditStep(
        title: 'Final polish pass',
        subtitle: 'Color tune, transitions cleanup, export prep.',
      ),
    ];
  }

  double get _timelineDurationSeconds {
    final all = [
      ..._videoBlocks,
      ..._textBlocks,
      ..._fxBlocks,
      ..._musicBlocks,
      ..._voiceBlocks,
    ];
    if (all.isEmpty) return 12;
    return all
        .map((b) => b.endSeconds)
        .reduce((a, b) => math.max(a, b))
        .clamp(8, 120)
        .toDouble();
  }

  DemoGalleryItem? get _activeMedia {
    if (_selectedMedia.isEmpty) return null;
    final activeVideo = _videoBlocks.where((block) {
      return _playheadSeconds >= block.startSeconds &&
          _playheadSeconds < block.endSeconds;
    }).toList();
    if (activeVideo.isEmpty) return _selectedMedia.first;
    final mediaById = {for (final item in _selectedMedia) item.id: item};
    return mediaById[activeVideo.first.mediaId] ?? _selectedMedia.first;
  }

  String get _activeFxLabel {
    final active = _fxBlocks.where((block) {
      return _playheadSeconds >= block.startSeconds &&
          _playheadSeconds < block.endSeconds;
    }).toList();
    return active.isEmpty ? 'None' : active.first.label;
  }

  String get _timeCode {
    final ms = (_playheadSeconds * 1000).toInt();
    final minutes = (ms ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((ms % 60000) ~/ 1000).toString().padLeft(2, '0');
    final centi = ((ms % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds:$centi';
  }

  @override
  void initState() {
    super.initState();
    _titleController.text = '${_mood.label} Memories';
    _promptController.text =
        'Create a premium emotional reel with smooth cuts, cinematic vibe, and social-ready hooks.';
    _selectedVoiceStyle = _mood.voiceTone.split(',').first.trim();
    if (!_voiceOptions.any((voice) => voice.$1 == _selectedVoiceStyle)) {
      _selectedVoiceStyle = 'warm';
    }
    _selectedVideoTheme = _selectedVoiceStyle;
    _seedInitialTimeline();
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _aiStepTimer?.cancel();
    _titleController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _seedInitialTimeline() {
    _videoBlocks.clear();
    _textBlocks.clear();
    _fxBlocks.clear();
    _musicBlocks.clear();
    _voiceBlocks.clear();

    var cursor = 0.0;
    for (final item in _selectedMedia) {
      _videoBlocks.add(
        _TimelineBlock(
          id: 'seed_video_${item.id}',
          label: item.title,
          startSeconds: cursor,
          durationSeconds: 2.4,
          color: const Color(0xFF365B84),
          mediaId: item.id,
        ),
      );
      cursor += 2.4;
    }
    _musicBlocks.add(
      _TimelineBlock(
        id: 'seed_music',
        label: 'Guide Track',
        startSeconds: 0,
        durationSeconds: cursor,
        color: const Color(0xFF2D3E63),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  void _togglePlayback() {
    if (_isPreviewPlaying) {
      _playbackTimer?.cancel();
      setState(() => _isPreviewPlaying = false);
      return;
    }
    _isPreviewPlaying = true;
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _playheadSeconds += 0.08;
        if (_playheadSeconds >= _timelineDurationSeconds) {
          _playheadSeconds = 0;
        }
        _syncNarrativeToPlayhead();
      });
    });
  }

  void _rewind() {
    setState(() {
      _playheadSeconds = 0;
      _syncNarrativeToPlayhead();
    });
  }

  void _syncNarrativeToPlayhead() {
    final activeText = _textBlocks.where((block) {
      return _playheadSeconds >= block.startSeconds &&
          _playheadSeconds < block.endSeconds;
    }).toList();
    _activeNarrativeText = activeText.isEmpty ? '' : activeText.first.label;
  }

  void _addAssetToTimeline(_EditorAsset asset) {
    final track = _getTrack(asset.track);
    final insertAt = _playheadSeconds;
    final block = _TimelineBlock(
      id: 'manual_${asset.id}_${_manualInsertCounter++}',
      label: asset.title,
      startSeconds: insertAt,
      durationSeconds: asset.duration,
      color: asset.color,
      mediaId: asset.track == 'V1'
          ? _selectedMedia[_manualInsertCounter % _selectedMedia.length].id
          : null,
    );
    track.add(block);
    track.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    setState(() {
      _selectedTrack = asset.track;
      _selectedBlockId = block.id;
      _aiStatusMessage = '${asset.title} added on ${asset.track}.';
      _syncNarrativeToPlayhead();
    });
  }

  List<_TimelineBlock> _getTrack(String track) {
    switch (track) {
      case 'V1':
        return _videoBlocks;
      case 'T1':
        return _textBlocks;
      case 'FX':
        return _fxBlocks;
      case 'A1':
        return _musicBlocks;
      case 'A2':
        return _voiceBlocks;
      default:
        return _videoBlocks;
    }
  }

  _TimelineBlock? _getSelectedBlock() {
    if (_selectedBlockId == null) return null;
    final track = _getTrack(_selectedTrack);
    try {
      return track.firstWhere((block) => block.id == _selectedBlockId);
    } catch (_) {
      return null;
    }
  }

  void _splitSelectedBlock() {
    final track = _getTrack(_selectedTrack);
    final selected = _getSelectedBlock();
    if (selected == null) return _showMessage('Select a clip first');
    if (_playheadSeconds <= selected.startSeconds ||
        _playheadSeconds >= selected.endSeconds) {
      return _showMessage('Move playhead inside selected clip');
    }
    final first = selected.copyWith(
      id: '${selected.id}_a',
      durationSeconds: _playheadSeconds - selected.startSeconds,
      label: '${selected.label} A',
    );
    final second = selected.copyWith(
      id: '${selected.id}_b',
      startSeconds: _playheadSeconds,
      durationSeconds: selected.endSeconds - _playheadSeconds,
      label: '${selected.label} B',
    );
    track.removeWhere((block) => block.id == selected.id);
    track.addAll([first, second]);
    track.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    setState(() {
      _selectedBlockId = second.id;
      _aiStatusMessage = 'Split applied on $_selectedTrack.';
    });
  }

  void _deleteSelectedBlock() {
    final track = _getTrack(_selectedTrack);
    final selected = _getSelectedBlock();
    if (selected == null) return _showMessage('Select a clip first');
    track.removeWhere((block) => block.id == selected.id);
    setState(() {
      _selectedBlockId = null;
      _aiStatusMessage = 'Clip removed from $_selectedTrack.';
    });
  }

  void _duplicateSelectedBlock() {
    final track = _getTrack(_selectedTrack);
    final selected = _getSelectedBlock();
    if (selected == null) return _showMessage('Select a clip first');
    final duplicate = selected.copyWith(
      id: '${selected.id}_copy',
      startSeconds: selected.endSeconds + 0.15,
      label: '${selected.label} Copy',
    );
    track.add(duplicate);
    track.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    setState(() {
      _selectedBlockId = duplicate.id;
      _aiStatusMessage = 'Clip duplicated in $_selectedTrack.';
    });
  }

  void _rippleTrack() {
    final track = _getTrack(_selectedTrack);
    if (track.isEmpty) return;
    track.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    var cursor = 0.0;
    for (var i = 0; i < track.length; i++) {
      final block = track[i];
      track[i] = block.copyWith(startSeconds: cursor);
      cursor += block.durationSeconds + 0.05;
    }
    setState(
        () => _aiStatusMessage = 'Ripple align applied on $_selectedTrack.');
  }

  void _trimSelected(double delta) {
    final track = _getTrack(_selectedTrack);
    final selected = _getSelectedBlock();
    if (selected == null) return _showMessage('Select a clip first');
    final nextDuration = (selected.durationSeconds + delta).clamp(0.6, 30.0);
    final updated = selected.copyWith(durationSeconds: nextDuration.toDouble());
    final index = track.indexWhere((block) => block.id == selected.id);
    if (index == -1) return;
    track[index] = updated;
    setState(() {
      _selectedBlockId = updated.id;
      _aiStatusMessage = delta > 0 ? 'Clip extended.' : 'Clip trimmed.';
    });
  }

  void _startAiEditDemo() {
    if (_isAiEditing) return;
    _aiStepTimer?.cancel();
    _aiEditCompleted = false;
    _isAiEditing = true;
    _activeAiStep = -1;
    _aiProgress = 0;
    _aiStatusMessage = 'AI demo started. Preparing the editor pipeline.';
    if (!_isPreviewPlaying) {
      _togglePlayback();
    }

    _aiStepTimer = Timer.periodic(const Duration(milliseconds: 1150), (timer) {
      if (!mounted) return timer.cancel();
      final nextStep = _activeAiStep + 1;
      if (nextStep >= _aiSteps.length) {
        timer.cancel();
        setState(() {
          _isAiEditing = false;
          _aiEditCompleted = true;
          _aiProgress = 1;
          _aiStatusMessage = 'AI demo finished. Timeline fully auto-edited.';
        });
        return;
      }

      setState(() {
        _activeAiStep = nextStep;
        _aiProgress = (nextStep + 1) / _aiSteps.length;
        _aiStatusMessage =
            '${_aiSteps[nextStep].title} • ${_aiSteps[nextStep].subtitle}';
        _applyAiStep(nextStep);
      });
    });
  }

  void _applyAiStep(int step) {
    switch (step) {
      case 0:
        for (var i = 0; i < _videoBlocks.length; i++) {
          final block = _videoBlocks[i];
          _videoBlocks[i] = block.copyWith(
            label: '${block.label} • ${95 - (i * 2)}%',
            color: const Color(0xFF4174AA),
          );
        }
        break;
      case 1:
        _selectedTrack = 'V1';
        _rippleTrack();
        break;
      case 2:
        _fxBlocks
          ..clear()
          ..addAll([
            const _TimelineBlock(
              id: 'ai_fx_zoom',
              label: 'Ken Burns Zoom',
              startSeconds: 0.6,
              durationSeconds: 3.2,
              color: Color(0xFF6E5C2E),
            ),
            _TimelineBlock(
              id: 'ai_fx_slowmo',
              label: 'SlowMo 40%',
              startSeconds: _timelineDurationSeconds * 0.48,
              durationSeconds: 2.4,
              color: const Color(0xFF755B84),
            ),
            _TimelineBlock(
              id: 'ai_fx_glow',
              label: 'Glow Bloom',
              startSeconds: _timelineDurationSeconds - 3.0,
              durationSeconds: 2.6,
              color: const Color(0xFF615764),
            ),
          ]);
        _selectedTrack = 'FX';
        break;
      case 3:
        _textBlocks
          ..clear()
          ..addAll([
            const _TimelineBlock(
              id: 'ai_text_1',
              label: 'A story crafted by moments',
              startSeconds: 0.4,
              durationSeconds: 2.7,
              color: Color(0xFF5A3762),
            ),
            _TimelineBlock(
              id: 'ai_text_2',
              label: 'Every frame keeps your memory alive',
              startSeconds: _timelineDurationSeconds * 0.40,
              durationSeconds: 3.4,
              color: const Color(0xFF5A3762),
            ),
            _TimelineBlock(
              id: 'ai_text_3',
              label: 'Made with love and AI creativity',
              startSeconds: _timelineDurationSeconds - 3.2,
              durationSeconds: 2.8,
              color: const Color(0xFF5A3762),
            ),
          ]);
        _activeNarrativeText = _textBlocks.first.label;
        _selectedTrack = 'T1';
        break;
      case 4:
        _musicBlocks
          ..clear()
          ..add(
            _TimelineBlock(
              id: 'ai_music',
              label: '${_selectedMusic.toUpperCase()} MIX + Auto Ducking',
              startSeconds: 0,
              durationSeconds: _timelineDurationSeconds,
              color: const Color(0xFF2C426A),
            ),
          );
        _selectedTrack = 'A1';
        break;
      case 5:
        if (_isAiVoiceEnabled) {
          _voiceBlocks
            ..clear()
            ..add(
              _TimelineBlock(
                id: 'ai_voice',
                label: 'AI Voice • ${_selectedVoiceStyle.toUpperCase()}',
                startSeconds: 0.5,
                durationSeconds: _timelineDurationSeconds - 1.0,
                color: const Color(0xFF2C5E53),
              ),
            );
          _selectedTrack = 'A2';
        }
        break;
      default:
        _selectedTrack = 'V1';
    }
  }

  void _openProjectSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Project Settings',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Title',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                TextField(controller: _titleController),
                const SizedBox(height: 14),
                const Text('Video theme',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _videoThemeOptions.map((option) {
                    final selected = _selectedVideoTheme == option.$1;
                    return ChoiceChip(
                      label: Text(option.$2),
                      selected: selected,
                      selectedColor: _mood.primaryColor.withValues(alpha: 0.2),
                      onSelected: (_) =>
                          setState(() => _selectedVideoTheme = option.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                const Text('Music',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _musicOptions.map((option) {
                    final selected = _selectedMusic == option.$1;
                    return ChoiceChip(
                      label: Text(option.$2),
                      selected: selected,
                      selectedColor: _mood.primaryColor.withValues(alpha: 0.2),
                      onSelected: (_) =>
                          setState(() => _selectedMusic = option.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isAiVoiceEnabled,
                  activeThumbColor: _mood.primaryColor,
                  title: const Text('AI voice narration'),
                  subtitle: const Text('Enable smart voiceover on A2 track'),
                  onChanged: (value) =>
                      setState(() => _isAiVoiceEnabled = value),
                ),
                if (_isAiVoiceEnabled) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _voiceOptions.map((option) {
                      return ChoiceChip(
                        label: Text(option.$2),
                        selected: _selectedVoiceStyle == option.$1,
                        selectedColor:
                            _mood.primaryColor.withValues(alpha: 0.2),
                        onSelected: (_) =>
                            setState(() => _selectedVoiceStyle = option.$1),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 14),
                const Text('Custom prompt',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                TextField(
                  controller: _promptController,
                  minLines: 3,
                  maxLines: 4,
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  void _generate() {
    final job = ReelJob(
      id: const Uuid().v4(),
      mood: widget.mood,
      mediaIds: _selectedMedia.map((item) => item.id).toList(),
      title: _titleController.text.trim().isEmpty
          ? '${_mood.label} Memories'
          : _titleController.text.trim(),
      voiceStyle: _isAiVoiceEnabled ? _selectedVoiceStyle : 'warm',
      musicGenre: _selectedMusic,
      customPrompt: _promptController.text.trim(),
      useAiVoice: _isAiVoiceEnabled,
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Row(
                          children: [
                            _buildLeftSidebar(),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(
                                      flex: 4, child: _buildProgramMonitor()),
                                  const SizedBox(height: 8),
                                  _buildTimelineToolbar(),
                                  const SizedBox(height: 8),
                                  _buildAssetShelf(),
                                  const SizedBox(height: 8),
                                  Expanded(
                                      flex: 6, child: _buildTimelinePanel()),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildBottomFixedBar(),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.textPrimary, size: 17),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Video Editor',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                Text(
                  '${_selectedMedia.length} clips • CapCut-style layout • Manual + AI edit',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _openProjectSettings,
            icon:
                const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftSidebar() {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF151522),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        children: _sidebarTools.map((tool) {
          final selected = _activeTool == tool.key;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: GestureDetector(
              onTap: () => setState(() => _activeTool = tool.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? _mood.primaryColor.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? _mood.primaryColor : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      tool.icon,
                      size: 20,
                      color: selected
                          ? _mood.primaryColor
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tool.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        color: selected
                            ? _mood.primaryColor
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgramMonitor() {
    final media = _activeMedia;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                media == null
                    ? Container(color: AppColors.surfaceElevated)
                    : Image.network(
                        media.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textMuted,
                            size: 30,
                          ),
                        ),
                      ),
                const DecoratedBox(
                  decoration:
                      BoxDecoration(gradient: AppColors.cinematicOverlay),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: _monitorBadge('FX: $_activeFxLabel'),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _monitorBadge(_timeCode),
                ),
                if (_activeNarrativeText.isNotEmpty)
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _activeNarrativeText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: const Color(0xFF161624),
            child: Row(
              children: [
                const Text(
                  'Program Monitor',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                _controlButton(
                  icon: Icons.skip_previous_rounded,
                  onTap: _rewind,
                ),
                const SizedBox(width: 6),
                _controlButton(
                  icon: _isPreviewPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  onTap: _togglePlayback,
                  isPrimary: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _monitorBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: label == _timeCode ? _mood.primaryColor : Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTimelineToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _actionChip('Split', Icons.call_split_rounded, _splitSelectedBlock),
            _actionChip('Cut', Icons.content_cut_rounded, _deleteSelectedBlock),
            _actionChip(
                'Duplicate', Icons.copy_all_rounded, _duplicateSelectedBlock),
            _actionChip(
                'Trim -', Icons.remove_rounded, () => _trimSelected(-0.4)),
            _actionChip('Trim +', Icons.add_rounded, () => _trimSelected(0.4)),
            _actionChip('Ripple', Icons.waves_rounded, _rippleTrack),
            _actionChip('Settings', Icons.tune_rounded, _openProjectSettings),
          ],
        ),
      ),
    );
  }

  Widget _actionChip(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF242437),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Row(
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssetShelf() {
    final assets = _activeAssets;
    return Container(
      height: 92,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF131320),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF1B1B2B),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Text(
              _activeTool.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mood.primaryColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final asset = assets[index];
                return GestureDetector(
                  onTap: () => _addAssetToTimeline(asset),
                  child: Container(
                    width: 170,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: asset.color.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: asset.color.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          asset.subtitle,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Text(
                              '${asset.track} • ${asset.duration.toStringAsFixed(1)}s',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.add_circle_rounded,
                                size: 16, color: Colors.white),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: assets.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelinePanel() {
    final timelineWidth =
        (_timelineDurationSeconds * 110).clamp(900, 2400).toDouble();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1018),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Timeline • Horizontal scroll enabled',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: timelineWidth,
                child: Stack(
                  children: [
                    Column(
                      children: [
                        _buildTimeRuler(timelineWidth),
                        const SizedBox(height: 6),
                        _buildTrackRow('V1', Icons.movie_outlined, _videoBlocks,
                            timelineWidth),
                        const SizedBox(height: 6),
                        _buildTrackRow('T1', Icons.subtitles_outlined,
                            _textBlocks, timelineWidth),
                        const SizedBox(height: 6),
                        _buildTrackRow('FX', Icons.auto_awesome_outlined,
                            _fxBlocks, timelineWidth),
                        const SizedBox(height: 6),
                        _buildTrackRow('A1', Icons.music_note_rounded,
                            _musicBlocks, timelineWidth),
                        const SizedBox(height: 6),
                        _buildTrackRow('A2', Icons.record_voice_over_rounded,
                            _voiceBlocks, timelineWidth),
                      ],
                    ),
                    Positioned(
                      left: (_playheadSeconds / _timelineDurationSeconds) *
                          timelineWidth,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 2, color: _mood.primaryColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRuler(double width) {
    final total = _timelineDurationSeconds.ceil();
    return SizedBox(
      height: 20,
      child: Stack(
        children: List.generate(total + 1, (i) {
          final left = (i / _timelineDurationSeconds) * width;
          return Positioned(
            left: left.clamp(0, width - 20),
            child: Column(
              children: [
                Container(width: 1, height: 6, color: AppColors.surfaceBorder),
                const SizedBox(height: 2),
                Text('$i',
                    style: const TextStyle(
                        fontSize: 8, color: AppColors.textMuted)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTrackRow(
    String trackId,
    IconData icon,
    List<_TimelineBlock> blocks,
    double timelineWidth,
  ) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => _selectedTrack = trackId),
            child: Container(
              width: 64,
              decoration: BoxDecoration(
                color: _selectedTrack == trackId
                    ? _mood.primaryColor.withValues(alpha: 0.2)
                    : const Color(0xFF1A1A27),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedTrack == trackId
                      ? _mood.primaryColor
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    trackId,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF141420),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Stack(
                children: blocks.map((block) {
                  final left =
                      ((block.startSeconds / _timelineDurationSeconds) *
                              timelineWidth)
                          .clamp(0, timelineWidth - 28)
                          .toDouble();
                  final width =
                      ((block.durationSeconds / _timelineDurationSeconds) *
                              timelineWidth)
                          .clamp(28, timelineWidth)
                          .toDouble();
                  final isSelected = _selectedBlockId == block.id;
                  return Positioned(
                    left: left,
                    top: 5,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedTrack = trackId;
                        _selectedBlockId = block.id;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: width,
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: block.color,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? _mood.primaryColor
                                : Colors.white.withValues(alpha: 0.15),
                            width: isSelected ? 1.6 : 1,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            block.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomFixedBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF141421),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _aiStatusMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        backgroundColor: AppColors.surfaceBorder,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(_mood.primaryColor),
                        value: _aiProgress,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _controlButton(
                icon: Icons.settings_suggest_rounded,
                onTap: _openProjectSettings,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isAiEditing ? null : _startAiEditDemo,
                  icon: Icon(
                    _isAiEditing
                        ? Icons.autorenew_rounded
                        : _aiEditCompleted
                            ? Icons.check_circle_rounded
                            : Icons.auto_awesome_rounded,
                  ),
                  label: Text(
                    _isAiEditing
                        ? 'AI Editing...'
                        : _aiEditCompleted
                            ? 'AI Edit Complete'
                            : 'Edit with AI',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _mood.primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.movie_creation_outlined),
                  label: const Text('Generate Reel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E314B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isPrimary ? 32 : 28,
        height: isPrimary ? 32 : 28,
        decoration: BoxDecoration(
          color: isPrimary ? _mood.primaryColor : const Color(0xFF2A2A3A),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: isPrimary ? 19 : 16,
          color: isPrimary ? Colors.black : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _EditorTool {
  final String key;
  final String label;
  final IconData icon;

  const _EditorTool({
    required this.key,
    required this.label,
    required this.icon,
  });
}

class _EditorAsset {
  final String id;
  final String title;
  final String subtitle;
  final String track;
  final double duration;
  final Color color;

  const _EditorAsset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.track,
    required this.duration,
    required this.color,
  });
}

class _TimelineBlock {
  final String id;
  final String label;
  final double startSeconds;
  final double durationSeconds;
  final Color color;
  final String? mediaId;

  const _TimelineBlock({
    required this.id,
    required this.label,
    required this.startSeconds,
    required this.durationSeconds,
    required this.color,
    this.mediaId,
  });

  double get endSeconds => startSeconds + durationSeconds;

  _TimelineBlock copyWith({
    String? id,
    String? label,
    double? startSeconds,
    double? durationSeconds,
    Color? color,
    String? mediaId,
  }) {
    return _TimelineBlock(
      id: id ?? this.id,
      label: label ?? this.label,
      startSeconds: startSeconds ?? this.startSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      color: color ?? this.color,
      mediaId: mediaId ?? this.mediaId,
    );
  }
}

class _AiEditStep {
  final String title;
  final String subtitle;

  const _AiEditStep({required this.title, required this.subtitle});
}
