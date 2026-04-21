import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import '../shared/models/reel_job.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: '${AppConstants.baseUrl}${AppConstants.apiVersion}',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(minutes: 5),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // TODO: Attach auth token
          // options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  /// Upload media files and get back media IDs
  Future<List<String>> uploadMedia({
    required List<String> filePaths,
    void Function(double progress)? onProgress,
  }) async {
    final formData = FormData();
    for (final path in filePaths) {
      formData.files.add(
        MapEntry('files', await MultipartFile.fromFile(path)),
      );
    }

    final response = await _dio.post(
      '/media/upload',
      data: formData,
      onSendProgress: (sent, total) {
        if (total > 0) onProgress?.call(sent / total);
      },
    );

    return (response.data['media_ids'] as List).cast<String>();
  }

  /// Submit a reel generation job
  Future<ReelJob> submitReelJob(ReelJob job) async {
    final response = await _dio.post(
      '/reels/generate',
      data: job.toJson(),
    );
    return ReelJob.fromJson(response.data as Map<String, dynamic>);
  }

  /// Poll job status
  Future<ReelJob> getJobStatus(String jobId) async {
    final response = await _dio.get('/reels/status/$jobId');
    return ReelJob.fromJson(response.data as Map<String, dynamic>);
  }

  /// Get all reels for current user
  Future<List<SavedReel>> getUserReels() async {
    final response = await _dio.get('/reels/my');
    return (response.data as List)
        .map((r) => SavedReel.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Delete a reel
  Future<void> deleteReel(String reelId) async {
    await _dio.delete('/reels/$reelId');
  }
}

// Singleton provider
final apiService = ApiService();
