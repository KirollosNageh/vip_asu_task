// 

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:emulator_checker/emulator_checker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool isEmulator = await EmulatorChecker.isEmulator();

  if (isEmulator) {
    // If it's an emulator, you can display a message and prevent the app from starting
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'This application cannot be run on an emulator.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
  } else {
    // If it's a physical device, run your main app
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VIP ASU',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const WebViewScreen(),
    );
  }
}


class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _webViewController;
  double _loadingProgress = 0.0;
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasLoadedSuccessfully = false;
  final String _initialUrl = 'https://vip-erp.anmka.com';

  @override
  void initState() {
    super.initState();
    _initializeWebViewController();
    _initializeScreenProtector();
  }

  void _initializeWebViewController() {
    late final PlatformWebViewControllerCreationParams params;
    if (defaultTargetPlatform == TargetPlatform.android) {
      params = AndroidWebViewControllerCreationParams();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _webViewController = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(true);

    // Platform-specific settings
    if (_webViewController.platform is AndroidWebViewController) {
      (_webViewController.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (url) {
          debugPrint('🚀 Page started loading: $url');
          debugPrint('📋 Request headers: X-App-Source: anmka');
          if (mounted) {
            setState(() {
              _loadingProgress = 0.0;
              _isLoading = true;
              _errorMessage = null;
            });
          }
        },
        onPageFinished: (url) {
          debugPrint('✅ Page finished loading: $url');
          // Enable media autoplay for all videos and iframes
          _webViewController.runJavaScript('''
              (function() {
                try {
                  // Enable autoplay for all video elements
                  var videos = document.querySelectorAll('video');
                  videos.forEach(function(video) {
                    video.setAttribute('playsinline', '');
                    video.setAttribute('webkit-playsinline', '');
                    video.setAttribute('x5-playsinline', '');
                    video.setAttribute('x5-video-player-type', 'h5');
                    video.setAttribute('x5-video-player-fullscreen', 'true');
                    video.setAttribute('x5-video-orientation', 'portraint');
                    video.muted = false;
                    video.controls = true;
                    // Try to play the video
                    video.play().catch(function(e) {
                      console.log('Video autoplay prevented:', e);
                    });
                  });
                  
                  // Enable autoplay for all iframes (YouTube, Vimeo, etc.)
                  var iframes = document.querySelectorAll('iframe');
                  iframes.forEach(function(iframe) {
                    var currentAllow = iframe.getAttribute('allow') || '';
                    var newAllow = 'autoplay; encrypted-media; picture-in-picture; fullscreen; accelerometer; gyroscope';
                    if (!currentAllow.includes('autoplay')) {
                      iframe.setAttribute('allow', newAllow);
                    }
                    // For YouTube iframes, ensure proper attributes
                    if (iframe.src && (iframe.src.includes('youtube.com') || iframe.src.includes('youtu.be'))) {
                      iframe.setAttribute('allowfullscreen', '');
                      iframe.setAttribute('frameborder', '0');
                    }
                  });
                  
                  // Enable autoplay for dynamically added videos
                  var observer = new MutationObserver(function(mutations) {
                    mutations.forEach(function(mutation) {
                      mutation.addedNodes.forEach(function(node) {
                        if (node.nodeType === 1) {
                          if (node.tagName === 'VIDEO') {
                            node.setAttribute('playsinline', '');
                            node.setAttribute('webkit-playsinline', '');
                            node.muted = false;
                            node.play().catch(function(e) {
                              console.log('Dynamic video autoplay prevented:', e);
                            });
                          } else if (node.tagName === 'IFRAME') {
                            var currentAllow = node.getAttribute('allow') || '';
                            if (!currentAllow.includes('autoplay')) {
                              node.setAttribute('allow', 'autoplay; encrypted-media; picture-in-picture; fullscreen');
                            }
                          }
                          // Check for videos/iframes inside added nodes
                          var videos = node.querySelectorAll && node.querySelectorAll('video');
                          if (videos) {
                            videos.forEach(function(video) {
                              video.setAttribute('playsinline', '');
                              video.setAttribute('webkit-playsinline', '');
                              video.muted = false;
                            });
                          }
                          var iframes = node.querySelectorAll && node.querySelectorAll('iframe');
                          if (iframes) {
                            iframes.forEach(function(iframe) {
                              var currentAllow = iframe.getAttribute('allow') || '';
                              if (!currentAllow.includes('autoplay')) {
                                iframe.setAttribute('allow', 'autoplay; encrypted-media; picture-in-picture; fullscreen');
                              }
                            });
                          }
                        }
                      });
                    });
                  });
                  
                  observer.observe(document.body, {
                    childList: true,
                    subtree: true
                  });
                  
                  console.log('Media autoplay enabled for', videos.length, 'videos and', iframes.length, 'iframes');
                } catch (e) {
                  console.error('Error enabling media autoplay:', e);
                }
              })();
            ''');
          if (mounted) {
            setState(() {
              _loadingProgress = 1.0;
              _isLoading = false;
              _hasLoadedSuccessfully = true;
              _errorMessage = null;
            });
          }
        },
        onWebResourceError: (error) {
          debugPrint('❌ WebView Error: ${error.description}');
          if (!_hasLoadedSuccessfully) {
            if (mounted) {
              setState(() {
                _errorMessage = 'خطأ في تحميل الصفحة: ${error.description}';
                _isLoading = false;
              });
            }
          }
        },
        onNavigationRequest: (request) async {
          final url = request.url;
          debugPrint('🧭 Navigation request: $url');

          // Handle Android Intent URLs specially
          if (url.startsWith('intent://')) {
            try {
              // Parse the intent URL to extract the actual scheme and package
              // Format: intent://...#Intent;scheme=SCHEME;package=PACKAGE;end
              final intentMatch = RegExp(
                r'intent://(.+)#Intent;scheme=([^;]+);package=([^;]+);end',
              ).firstMatch(url);

              if (intentMatch != null) {
                final scheme = intentMatch.group(2);
                final packageName = intentMatch.group(3);
                final path = intentMatch.group(1);

                // Try the app-specific scheme first (e.g., fb-messenger://)
                final appUrl = '$scheme://$path';
                debugPrint('🔄 Trying app URL: $appUrl');

                try {
                  final uri = Uri.parse(appUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                    debugPrint('✅ Opened with app scheme: $appUrl');
                    return NavigationDecision.prevent;
                  }
                } catch (e) {
                  debugPrint('⚠️ App scheme failed, trying package: $e');
                }

                // If app scheme fails, try opening the package directly
                final marketUrl = 'market://details?id=$packageName';
                try {
                  final uri = Uri.parse(marketUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                    debugPrint('✅ Opened Play Store for: $packageName');
                  }
                } catch (e) {
                  debugPrint('❌ Could not open app or Play Store: $e');
                }
              }
            } catch (e) {
              debugPrint('❌ Error parsing intent URL: $e');
            }
            return NavigationDecision.prevent;
          }

          // Allow YouTube URLs to load in WebView (for embedded videos)
          if (url.contains('youtube.com') || url.contains('youtu.be')) {
            debugPrint('📺 YouTube URL detected, allowing in WebView: $url');
            return NavigationDecision.navigate;
          }

          // Check if it's an external URL scheme (WhatsApp, tel, mailto, etc.)
          if (url.startsWith('whatsapp://') ||
              url.startsWith('tel:') ||
              url.startsWith('mailto:') ||
              url.startsWith('sms:') ||
              url.startsWith('fb://') ||
              url.startsWith('fb-messenger://') ||
              url.startsWith('instagram://') ||
              url.startsWith('twitter://') ||
              url.startsWith('tg://')) {
            // Try to launch the external app
            try {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
                debugPrint('✅ Opened external app: $url');
              } else {
                debugPrint('❌ Cannot launch: $url');
              }
            } catch (e) {
              debugPrint('❌ Error launching URL: $e');
            }
            return NavigationDecision.prevent;
          }

          return NavigationDecision.navigate;
        },
      ),
    );

    _webViewController.loadRequest(
      Uri.parse(_initialUrl),
      headers: {
        'X-App-Source': 'anmka', // <-- الهيدر اللي بيتأكد منه السيرفر
      },
    );

    // Print header when app opens
    debugPrint('🔧 WebView initialized');
    debugPrint('📋 Headers being sent: X-App-Source: anmka');
    debugPrint('🌐 Loading URL: $_initialUrl');
  }

  /// Initialize screen protection on Android/iOS
  Future<void> _initializeScreenProtector() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        debugPrint('🛡️ Enabling Android screen protection...');
        await ScreenProtector.protectDataLeakageOn();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        debugPrint('🛡️ Enabling iOS screenshot prevention...');
        await ScreenProtector.preventScreenshotOn();
      }
    } catch (e) {
      debugPrint('❌ ScreenProtector init error: $e');
    }
  }

  void _refreshWebView() {
    debugPrint('🔄 Refreshing WebView...');
    if (mounted) {
      setState(() {
        _loadingProgress = 0.0;
        _isLoading = true;
        _errorMessage = null;
        _hasLoadedSuccessfully = false;
      });
    }
    _webViewController.reload();
  }

  @override
  void dispose() {
    // Disable screen protection when leaving
    if (defaultTargetPlatform == TargetPlatform.android) {
      ScreenProtector.protectDataLeakageOff();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      ScreenProtector.preventScreenshotOff();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshWebView();
          },
          child: Stack(
            children: [
              WebViewWidget(controller: _webViewController),
              if (_errorMessage != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Material(
                    color: Colors.red.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                    ),
                  ),
                ),
              if (_isLoading && _loadingProgress < 1.0)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: _loadingProgress,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.blue[700]!,
                    ),
                    minHeight: 3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}