// lib/screens/mosque_finder_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:geolocator/geolocator.dart';

class MosqueFinderScreen extends StatefulWidget {
  const MosqueFinderScreen({super.key});

  @override
  State<MosqueFinderScreen> createState() => _MosqueFinderScreenState();
}

class _MosqueFinderScreenState extends State<MosqueFinderScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    
    // Explicitly initialize the platform implementation if not already set
    _initializePlatform();
    
    // 1. Initialize the controller immediately
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent("Mozilla/5.0 (Linux; Android 12; SM-G991B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Mobile Safari/537.36")
      ..setBackgroundColor(const Color(0xFF0A0E1A))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (error) {
            debugPrint('WebView Error: ${error.description}');
            debugPrint('Error Code: ${error.errorCode}');
          },
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url.toLowerCase();
            if (url.startsWith('http://') || url.startsWith('https://')) {
              return NavigationDecision.navigate;
            }
            debugPrint('Blocking non-web navigation: ${request.url}');
            return NavigationDecision.prevent;
          },
        ),
      );

    // 1b. Enable location permissions for Android WebView
    if (Platform.isAndroid) {
      final androidController = _controller.platform as AndroidWebViewController;
      androidController.setGeolocationPermissionsPromptCallbacks(
        onShowPrompt: (request) async => const GeolocationPermissionsResponse(
          allow: true,
          retain: true,
        ),
      );
    }

    // 2. Start the location and loading process
    _startProcess();
  }

  void _initializePlatform() {
    if (WebViewPlatform.instance == null) {
      if (Platform.isAndroid) {
        WebViewPlatform.instance = AndroidWebViewPlatform();
      } else if (Platform.isIOS) {
        WebViewPlatform.instance = WebKitWebViewPlatform();
      }
    }
  }

  Future<void> _startProcess() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      
      debugPrint('DEBUG: Current position: ${position.latitude}, ${position.longitude}');
      
      if (mounted) {
        final url = 'https://www.google.com/maps/search/mosques/@${position.latitude},${position.longitude},14z';
        _controller.loadRequest(Uri.parse(url));
      }
    } catch (e) {
      // Fallback if GPS fails or timeout
      if (mounted) {
        _controller.loadRequest(Uri.parse('https://www.google.com/maps/search/mosques/'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        title: const Text('Nearby Mosques', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF1A2035),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C9EFF)),
            ),
        ],
      ),
    );
  }
}
