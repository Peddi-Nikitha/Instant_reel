import 'package:flutter/material.dart';

class MoodModel {
  final String id;
  final String label;
  final String emoji;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;
  final String musicStyle;
  final String voiceTone;

  const MoodModel({
    required this.id,
    required this.label,
    required this.emoji,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
    required this.musicStyle,
    required this.voiceTone,
  });
}

final List<MoodModel> appMoods = [
  const MoodModel(
    id: 'wedding',
    label: 'Wedding',
    emoji: '💍',
    description: 'Romantic, timeless & tearfully beautiful',
    primaryColor: Color(0xFFD4A843),
    secondaryColor: Color(0xFFF8E8C0),
    musicStyle: 'orchestral romantic',
    voiceTone: 'warm, emotional',
  ),
  const MoodModel(
    id: 'birthday',
    label: 'Birthday',
    emoji: '🎂',
    description: 'Joyful, celebratory & full of love',
    primaryColor: Color(0xFFFF6B9D),
    secondaryColor: Color(0xFFFFB3D1),
    musicStyle: 'upbeat pop',
    voiceTone: 'cheerful, warm',
  ),
  const MoodModel(
    id: 'trip',
    label: 'Trip',
    emoji: '✈️',
    description: 'Adventure, wanderlust & new horizons',
    primaryColor: Color(0xFF06B6D4),
    secondaryColor: Color(0xFF67E8F9),
    musicStyle: 'indie adventure',
    voiceTone: 'excited, curious',
  ),
  const MoodModel(
    id: 'family',
    label: 'Family',
    emoji: '👨‍👩‍👧‍👦',
    description: 'Warmth, belonging & cherished moments',
    primaryColor: Color(0xFFFF7849),
    secondaryColor: Color(0xFFFFB899),
    musicStyle: 'heartfelt acoustic',
    voiceTone: 'tender, nostalgic',
  ),
  const MoodModel(
    id: 'gym',
    label: 'Gym / Fitness',
    emoji: '💪',
    description: 'Power, transformation & dedication',
    primaryColor: Color(0xFF22C55E),
    secondaryColor: Color(0xFF86EFAC),
    musicStyle: 'motivational hype',
    voiceTone: 'energetic, powerful',
  ),
  const MoodModel(
    id: 'graduation',
    label: 'Graduation',
    emoji: '🎓',
    description: 'Achievement, pride & new beginnings',
    primaryColor: Color(0xFF8B5CF6),
    secondaryColor: Color(0xFFC4B5FD),
    musicStyle: 'inspirational cinematic',
    voiceTone: 'proud, inspiring',
  ),
  const MoodModel(
    id: 'friendship',
    label: 'Friendship',
    emoji: '🤝',
    description: 'Laughs, bonds & unforgettable moments',
    primaryColor: Color(0xFFF59E0B),
    secondaryColor: Color(0xFFFCD34D),
    musicStyle: 'feel-good indie',
    voiceTone: 'fun, nostalgic',
  ),
  const MoodModel(
    id: 'breakup',
    label: 'Healing',
    emoji: '🌸',
    description: 'Growth, reflection & moving forward',
    primaryColor: Color(0xFFEC4899),
    secondaryColor: Color(0xFFF9A8D4),
    musicStyle: 'melancholic soft',
    voiceTone: 'reflective, healing',
  ),
  const MoodModel(
    id: 'memories',
    label: 'Just Memories',
    emoji: '🎞️',
    description: 'A beautiful chapter of your life',
    primaryColor: Color(0xFF64748B),
    secondaryColor: Color(0xFF94A3B8),
    musicStyle: 'cinematic ambient',
    voiceTone: 'poetic, timeless',
  ),
];
