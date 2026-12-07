import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const QuranApp());

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'القرآن الكريم - ماجد برهوت',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF176B55),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const QuranHome(),
      );
}

class QuranHome extends StatefulWidget {
  const QuranHome({super.key});
  @override
  State<QuranHome> createState() => _QuranHomeState();
}

class _QuranHomeState extends State<QuranHome> {
  late final WebViewController controller;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF7F8F4))
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => loading = false);
        },
        onWebResourceError: (e) {
          if (mounted && e.isForMainFrame == true) {
            setState(() {
              loading = false;
              error = 'تعذّر تحميل الصفحة. تحقق من اتصال الإنترنت ثم أعد المحاولة.';
            });
          }
        },
      ))
      ..loadFlutterAsset('assets/web/index.html');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Stack(children: [
            WebViewWidget(controller: controller),
            if (loading)
              const ColoredBox(
                color: Color(0xFFF7F8F4),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (error != null)
              ColoredBox(
                color: const Color(0xFFF7F8F4),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48),
                        const SizedBox(height: 12),
                        Text(error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              loading = true;
                              error = null;
                            });
                            controller.reload();
                          },
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
}
