enum ReelJobStatus {
  pending,
  processing,
  generatingStory,
  generatingVoice,
  renderingVideo,
  completed,
  failed,
}

class ReelJob {
  final String id;
  final String mood;
  final List<String> mediaIds;
  final String title;
  final String voiceStyle;
  final String musicGenre;
  final String customPrompt;
  final bool useAiVoice;
  final ReelJobStatus status;
  final double progress;
  final String? reelUrl;
  final String? storyText;
  final String? errorMessage;
  final DateTime createdAt;

  const ReelJob({
    required this.id,
    required this.mood,
    required this.mediaIds,
    required this.title,
    required this.voiceStyle,
    required this.musicGenre,
    this.customPrompt = '',
    this.useAiVoice = true,
    this.status = ReelJobStatus.pending,
    this.progress = 0.0,
    this.reelUrl,
    this.storyText,
    this.errorMessage,
    required this.createdAt,
  });

  ReelJob copyWith({
    String? id,
    String? mood,
    List<String>? mediaIds,
    String? title,
    String? voiceStyle,
    String? musicGenre,
    String? customPrompt,
    bool? useAiVoice,
    ReelJobStatus? status,
    double? progress,
    String? reelUrl,
    String? storyText,
    String? errorMessage,
    DateTime? createdAt,
  }) {
    return ReelJob(
      id: id ?? this.id,
      mood: mood ?? this.mood,
      mediaIds: mediaIds ?? this.mediaIds,
      title: title ?? this.title,
      voiceStyle: voiceStyle ?? this.voiceStyle,
      musicGenre: musicGenre ?? this.musicGenre,
      customPrompt: customPrompt ?? this.customPrompt,
      useAiVoice: useAiVoice ?? this.useAiVoice,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      reelUrl: reelUrl ?? this.reelUrl,
      storyText: storyText ?? this.storyText,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood,
        'media_ids': mediaIds,
        'title': title,
        'voice_style': voiceStyle,
        'music_genre': musicGenre,
        'custom_prompt': customPrompt,
        'use_ai_voice': useAiVoice,
        'status': status.name,
        'progress': progress,
        'reel_url': reelUrl,
        'story_text': storyText,
        'error_message': errorMessage,
        'created_at': createdAt.toIso8601String(),
      };

  factory ReelJob.fromJson(Map<String, dynamic> json) => ReelJob(
        id: json['id'] as String,
        mood: json['mood'] as String,
        mediaIds: (json['media_ids'] as List).cast<String>(),
        title: json['title'] as String,
        voiceStyle: json['voice_style'] as String,
        musicGenre: json['music_genre'] as String,
        customPrompt: json['custom_prompt'] as String? ?? '',
        useAiVoice: json['use_ai_voice'] as bool? ?? true,
        status: ReelJobStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ReelJobStatus.pending,
        ),
        progress: (json['progress'] as num).toDouble(),
        reelUrl: json['reel_url'] as String?,
        storyText: json['story_text'] as String?,
        errorMessage: json['error_message'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class SavedReel {
  final String id;
  final String title;
  final String mood;
  final String reelUrl;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final int durationSeconds;

  const SavedReel({
    required this.id,
    required this.title,
    required this.mood,
    required this.reelUrl,
    this.thumbnailUrl,
    required this.createdAt,
    this.durationSeconds = 30,
  });

  factory SavedReel.fromJson(Map<String, dynamic> json) => SavedReel(
        id: json['id'] as String,
        title: json['title'] as String,
        mood: json['mood'] as String,
        reelUrl: json['reel_url'] as String,
        thumbnailUrl: json['thumbnail_url'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        durationSeconds: json['duration_seconds'] as int? ?? 30,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mood': mood,
        'reel_url': reelUrl,
        'thumbnail_url': thumbnailUrl,
        'created_at': createdAt.toIso8601String(),
        'duration_seconds': durationSeconds,
      };
}
