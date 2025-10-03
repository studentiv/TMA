import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

enum ModalPosition {
  min(0.1),
  init(0.5),
  max(1);

  final double position;

  const ModalPosition(this.position);

  bool get isMin => this == min;

  static ModalPosition fromValue(double value) =>
      ModalPosition.values.firstWhere(
        (pos) => pos.position == value,
        orElse: () => ModalPosition.init,
      );

  ModalPosition get upNext => switch (this) {
    min => init,
    _ => max,
  };

  ModalPosition get downNext => switch (this) {
    max => init,
    _ => min,
  };
}

class ModalSheet extends StatefulWidget {
  const ModalSheet();

  @override
  State<ModalSheet> createState() => _ModalSheetState();
}

class _ModalSheetState extends State<ModalSheet> {
  late final WebViewController web;

  ModalPosition _pos = ModalPosition.init;

  double? _dragDirectionVal;
  bool _loading = false;

  double get _factor => (_dragDirectionVal ?? _pos.position).clamp(
    ModalPosition.min.position,
    ModalPosition.max.position,
  );

  @override
  void initState() {
    super.initState();

    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
        ),
      )
      ..loadRequest(Uri.parse('https://flutter.dev'));
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        SizedBox.expand(
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            onTap: () => Navigator.pop(context),
          ),
        ),

        Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: screenH * _factor,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black26)],
            ),
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: (_) => _dragDirectionVal = _pos.position,
                  onVerticalDragUpdate: (d) =>
                      setState(() => _dragDirectionVal = d.delta.dy),
                  onVerticalDragEnd: (_) {
                    setState(() {
                      _pos = _dragDirectionVal?.isNegative == true
                          ? _pos.upNext
                          : _pos.downNext;

                      _dragDirectionVal = null;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 8,
                      left: 12,
                      right: 12,
                    ),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            if (_pos.isMin) {
                              Navigator.pop(context);
                            } else {
                              setState(() => _pos = ModalPosition.min);
                            }
                          },
                          child: Text(_pos.isMin ? 'Done' : 'Hide'),
                        ),
                        const Spacer(flex: 1),
                        Container(
                          height: 5,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const Spacer(flex: 2),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      if (_loading)
                        const Center(
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      WebViewWidget(controller: web),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
