import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
/// Automatically generated for Firebase Project: aurawallpaper-edba8 (244601871714).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyApokE4KfCj0Natlt7l1TxZWi5VVWLSJZc',
    appId: '1:244601871714:web:a4404d3ac2d85071c8203b',
    messagingSenderId: '244601871714',
    projectId: 'aurawallpaper-edba8',
    authDomain: 'aurawallpaper-edba8.firebaseapp.com',
    storageBucket: 'aurawallpaper-edba8.firebasestorage.app',
    measurementId: 'G-2V56DBC2E6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC2V97OR10-BJAzZyMieSN8hKw1K0b7DmE',
    appId: '1:244601871714:android:81fb662ec2011303c8203b',
    messagingSenderId: '244601871714',
    projectId: 'aurawallpaper-edba8',
    storageBucket: 'aurawallpaper-edba8.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC7pRla3NgMANk8cwRn4Awdmj53msdMXSg',
    appId: '1:244601871714:ios:940301564ec8da1dc8203b',
    messagingSenderId: '244601871714',
    projectId: 'aurawallpaper-edba8',
    storageBucket: 'aurawallpaper-edba8.firebasestorage.app',
    iosBundleId: 'com.pyromagma.pyroMagma',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC7pRla3NgMANk8cwRn4Awdmj53msdMXSg',
    appId: '1:244601871714:ios:940301564ec8da1dc8203b',
    messagingSenderId: '244601871714',
    projectId: 'aurawallpaper-edba8',
    storageBucket: 'aurawallpaper-edba8.firebasestorage.app',
    iosBundleId: 'com.pyromagma.pyroMagma',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyApokE4KfCj0Natlt7l1TxZWi5VVWLSJZc',
    appId: '1:244601871714:web:a4404d3ac2d85071c8203b',
    messagingSenderId: '244601871714',
    projectId: 'aurawallpaper-edba8',
    authDomain: 'aurawallpaper-edba8.firebaseapp.com',
    storageBucket: 'aurawallpaper-edba8.firebasestorage.app',
    measurementId: 'G-2V56DBC2E6',
  );
}
