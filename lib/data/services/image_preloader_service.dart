import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ImagePreloaderService {
  /// Preloads a list of image URLs into the cache using DefaultCacheManager.
  /// This does not require a BuildContext.
  Future<void> preloadImages(List<String> urls) async {
    for (final url in urls) {
      if (url.isEmpty) continue;
      try {
        // Download the file to cache it.
        // We don't need the file result, just the caching side-effect.
        DefaultCacheManager().downloadFile(url).then((_) {
          debugPrint('Preloaded: $url');
        }).catchError((e) {
          debugPrint('Preload failed for $url: $e');
        });
      } catch (e) {
        debugPrint('Preload error: $e');
      }
    }
  }
}
