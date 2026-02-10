import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import '../controllers/reader_settings_controller.dart';
import '../models/chapter_model.dart';

class HtmlReaderWebView extends StatefulWidget {
  final String title;
  final String htmlContent;
  final String fileName;

  const HtmlReaderWebView({
    super.key,
    required this.title,
    required this.htmlContent,
    required this.fileName,
  });

  @override
  State<HtmlReaderWebView> createState() => _HtmlReaderWebViewState();
}

class _HtmlReaderWebViewState extends State<HtmlReaderWebView> {
  RxBool isLoading = true.obs;
  final ReaderSettingsController settings = Get.put(ReaderSettingsController());
  InAppWebViewController? controller;
  RxBool showRightMenu = false.obs;
  Timer? hideTimer;
  var customFontCss = ''.obs;
  bool _webReady = false;


  @override
  void initState() {
    super.initState();
    settings.setCurrentFile(widget.fileName);

    everAll([
      settings.fontSize,
      settings.lineHeight,
      settings.margin,
      settings.backgroundColor,
      settings.textColor,
      settings.fontFamily,
      settings.pagedMode,
    ], (_) {
      _applyStyle();
    });
  }

  @override
  void dispose() {
    hideTimer?.cancel();
    super.dispose();
  }


  void _showTools() {
    settings.showTools.value = true;
    _autoHide();
  }

  void _autoHide() {
    hideTimer?.cancel();

    hideTimer = Timer(const Duration(seconds: 5), () {
      settings.showTools.value = false;
    });
  }

  void _openReaderSettings() {
    settings.showTools.value = true;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "ReaderSettings",
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.75,
              height: double.infinity,
              decoration: BoxDecoration(
                color: settings.backgroundColor.value,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _ReaderToolsPanel(
                    settings,
                    controller,
                    onClose: () => Navigator.pop(context),
                    onShowTOC: () {
                      Navigator.pop(context);
                      _showTOC();
                    },
                    updateProgress: _updateProgress,
                    jumpToBookmark: _jumpToBookmark,
                  ),
                ),
              ),
            ),
          ),
        );
      },

      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        final offsetAnimation = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }


  void _openSearchSheet() {
    final TextEditingController searchCtrl = TextEditingController();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Search",
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.72,
              margin: const EdgeInsets.only(top: 72),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 6,
                    color: Colors.black26,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// SEARCH FIELD
                  TextField(
                    controller: searchCtrl,
                    decoration: InputDecoration(
                      hintText: "Search for a word or phrase",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      isDense: true,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          _searchInWebView(searchCtrl.text);
                        },
                      ),
                    ),
                    onSubmitted: (v) => _searchInWebView(v),
                  ),

                  const SizedBox(height: 8),

                  /// NAVIGATION BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_up),
                        onPressed: _findPrev,
                      ),
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down),
                        onPressed: _findNext,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        final offset = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(anim);

        return SlideTransition(position: offset, child: child);
      },
    );
  }

  Future<void> _searchInWebView(String query) async {
    if (controller == null || query.trim().isEmpty) return;

    final safeQuery = query
        .replaceAllMapped(
      RegExp(r'[.*+?^${}()|[\]\\]'),
          (m) => '\\${m[0]}',
    )
        .replaceAll('"', '\\"')
        .replaceAll("'", "\\'");

    await controller!.evaluateJavascript(source: """
(() => {
  // 1️⃣ Clear old highlights
  document.querySelectorAll('mark.__search_mark').forEach(m => {
    m.replaceWith(document.createTextNode(m.textContent));
  });

  window.__matches = [];
  window.__searchIndex = 0;

  const regex = new RegExp("$safeQuery", "gi");

  const walker = document.createTreeWalker(
    document.body,
    NodeFilter.SHOW_TEXT,
    {
      acceptNode(node) {
        if (!node.nodeValue || !node.nodeValue.trim())
          return NodeFilter.FILTER_REJECT;

        const tag = node.parentNode.tagName;
        if (['SCRIPT', 'STYLE', 'A', 'MARK'].includes(tag))
          return NodeFilter.FILTER_REJECT;

        return NodeFilter.FILTER_ACCEPT;
      }
    }
  );

  const textNodes = [];
  let node;
  while ((node = walker.nextNode())) {
    textNodes.push(node); // 👈 collect first
  }

  // 2️⃣ Process AFTER traversal (critical)
  textNodes.forEach(node => {
    let match;
    while ((match = regex.exec(node.nodeValue)) !== null) {
      const range = document.createRange();
      range.setStart(node, match.index);
      range.setEnd(node, match.index + match[0].length);

      const mark = document.createElement('mark');
      mark.className = '__search_mark';

      range.surroundContents(mark);
      window.__matches.push(mark);

      // Reset regex index after DOM change
      regex.lastIndex = 0;
    }
  });

  // 3️⃣ Scroll to first result
  if (window.__matches.length > 0) {
    window.__matches[0].scrollIntoView({
      behavior: 'smooth',
      block: 'center',
      inline: 'center'
    });
  }
})();
""");
  }

  Future<void> _findNext() async {
    if (controller == null) return;

    await controller!.evaluateJavascript(source: """
(() => {
  if (!window.__matches || window.__matches.length === 0) return;
  window.__searchIndex = (window.__searchIndex + 1) % window.__matches.length;
  window.__matches[window.__searchIndex]
    .scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'center' });
})();
""");
  }

  Future<void> _findPrev() async {
    if (controller == null) return;

    await controller!.evaluateJavascript(source: """
(() => {
  if (!window.__matches || window.__matches.length === 0) return;
  window.__searchIndex =
    (window.__searchIndex - 1 + window.__matches.length) % window.__matches.length;
  window.__matches[window.__searchIndex]
    .scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'center' });
})();
""");
  }


  String _hex(Color c) => '#${c.value.toRadixString(16).substring(2)}';

  String _wrapHtml(String html) => """
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
html, body {
  margin: 0;
  padding: 0;
}

body {
  visibility: hidden;
}
</style>
</head>
<body>
  <div id="reader-root">
    $html
  </div>
</body>
</html>
""";

  Future<void> _applyStyle() async {
    if (controller == null) return;

    final font = settings.fontSize.value;
    final line = settings.lineHeight.value;
    final margin = settings.margin.value;
    final bg = _hex(settings.backgroundColor.value);
    final color = _hex(settings.textColor.value);
    final family = settings.fontFamily.value;
    final customCss = settings.customFontCss.value;
    final paged = settings.pagedMode.value;

    double currentScroll = 0;
    try {
      currentScroll = double.tryParse(
        (await controller!.evaluateJavascript(
          source: paged ? "window.scrollX" : "window.scrollY",
        ))
            .toString(),
      ) ?? 0;
    } catch (_) {}

    final js = """
(() => {
  let style = document.getElementById('reader-style');
  if (!style) {
    style = document.createElement('style');
    style.id = 'reader-style';
    document.head.appendChild(style);
  }

  style.innerHTML = \`
    ${customCss}

    html, body {
      margin: 0 !important;
      padding: 0 !important;
      background: ${bg} !important;
      color: ${color} !important;
      font-family: '${family}' !important;
      height: 100vh;
      overflow-x: ${paged ? 'scroll' : 'hidden'};
      overflow-y: ${paged ? 'hidden' : 'auto'};
      scroll-snap-type: ${paged ? 'x mandatory' : 'none'};
    }

    body {
  padding: ${margin}px ${margin}px ${margin + 56}px ${margin}px !important;
}

    body * {
      font-size: ${font}px !important;
      line-height: ${line} !important;
      font-family: '${family}' !important;
      color: inherit !important;
    }

    /* SEARCH HIGHLIGHT */
    mark.__search_mark {
      background: #ffe066;
      color: black;
      padding: 2px;
      border-radius: 2px;
    }

    /* FIXED IMAGE SIZE (FULL IMAGE VISIBLE) */
    img {
         display: block;
         max-width: 100%;
         width: auto;
         height: auto;        /* 🔥 let image keep its natural ratio */
         object-fit: contain;
         margin: 12px auto;
        }


    ${paged ? '''
    #reader-root {
  column-width: 100vw;
  column-gap: 0;
  height: 100vh;
}

    ''' : ''}
  \`;

  if (${paged}) {
    const children = document.body.children;
    for (let i = 0; i < children.length; i++) {
      children[i].style.width = window.innerWidth + 'px';
      children[i].style.height = window.innerHeight + 'px';
    }
  }

  window.scrollTo(${paged ? currentScroll : 0}, ${paged ? 0 : currentScroll});

  /* REVEAL CONTENT ONLY AFTER STYLE */
  document.body.style.visibility = 'visible';
})();
""";

    await controller!.evaluateJavascript(source: js);
  }

  Future<void> _updateProgress() async {
    if (controller == null) return;

    if (settings.pagedMode.value) {
      final x = await controller!.evaluateJavascript(source: "window.scrollX");
      final max = await controller!.evaluateJavascript(
          source: "document.documentElement.scrollWidth - window.innerWidth");

      final offset = double.tryParse(x.toString()) ?? 0;
      final total = double.tryParse(max.toString()) ?? 1;

      settings.progress.value =
      total <= 0 ? 0 : (offset / total).clamp(0.0, 1.0);
    } else {
      final y = await controller!.evaluateJavascript(source: "window.scrollY");
      final max = await controller!.evaluateJavascript(
          source: "document.body.scrollHeight - window.innerHeight");

      final offset = double.tryParse(y.toString()) ?? 0;
      final total = double.tryParse(max.toString()) ?? 1;

      settings.progress.value =
      total <= 0 ? 0 : (offset / total).clamp(0.0, 1.0);
    }

    settings.saveSettings();
  }

  Future<void> _syncCurrentChapter() async {
    if (controller == null || settings.chapters.isEmpty) return;

    final pos = settings.pagedMode.value
        ? double.tryParse(
      (await controller!.evaluateJavascript(source: "window.scrollX"))
          .toString(),
    ) ??
        0
        : double.tryParse(
      (await controller!.evaluateJavascript(source: "window.scrollY"))
          .toString(),
    ) ??
        0;

    for (int i = settings.chapters.length - 1; i >= 0; i--) {
      if (pos >= settings.chapters[i].offset) {
        settings.currentChapterIndex.value = i;
        break;
      }
    }
  }


  Future<void> jumpTo(double progress) async {
    if (controller == null) return;

    if (settings.pagedMode.value) {
      final max = await controller!.evaluateJavascript(
        source: "document.body.scrollWidth - window.innerWidth",
      );

      final total = double.tryParse(max.toString()) ?? 1;

      await controller!.evaluateJavascript(
        source: "window.scrollTo(${total * progress}, 0)",
      );
    } else {
      final max = await controller!.evaluateJavascript(
          source: "document.body.scrollHeight - window.innerHeight"
      );

      final total = double.tryParse(max.toString()) ?? 1;

      await controller!.evaluateJavascript(
        source: "window.scrollTo(0, ${total * progress})",
      );
    }
  }

  Future<void> _jumpToBookmark() async {
    final p = settings.getBookmarkProgressSafe();
    if (p == null || controller == null) return;

    if (settings.pagedMode.value) {
      final max = await controller!.evaluateJavascript(
          source: "document.documentElement.scrollWidth - window.innerWidth"
      );

      final total = double.tryParse(max.toString()) ?? 1;

      await controller!.evaluateJavascript(
        source: "window.scrollTo(${total * p}, 0)",
      );
    } else {
      final max = await controller!.evaluateJavascript(
        source: "document.body.scrollHeight - window.innerHeight",
      );

      final total = double.tryParse(max.toString()) ?? 1;

      await controller!.evaluateJavascript(
        source: "window.scrollTo(0, ${total * p})",
      );
    }
  }

  Future<void> _extractChapters() async {
    if (controller == null) return;

    final result = await controller!.evaluateJavascript(source: r"""
(() => {
  const chapters = [];

  const romanRegex = /^\s*chapter\s+[ivxlcdm]+\s*$/i;

  const nodes = document.querySelectorAll(
    'p, div, span, h1, h2, h3, strong'
  );

  nodes.forEach(el => {
    const text = el.innerText?.trim();
    if (!text) return;

    if (romanRegex.test(text)) {
      const rect = el.getBoundingClientRect();

      chapters.push({
        title: text.toUpperCase(),
        y: rect.top + window.scrollY,
        x: rect.left + window.scrollX
      });
    }
  });

  return chapters;
})();
""");

    if (result is List && result.isNotEmpty) {
      settings.chapters.value = result.map((e) => Chapter(
        title: e['title'],
        offset: settings.pagedMode.value
            ? (e['x'] ?? 0).toDouble()
            : (e['y'] ?? 0).toDouble(),
      )).toList();
    }
  }

  void _showTOC() {
    Get.bottomSheet(
      Container(
        color: settings.backgroundColor.value,
        child: Obx(() {
          final chapters = settings.chapters;
          if (chapters.isEmpty) return const SizedBox();
          return ListView.builder(
            shrinkWrap: true,
            itemCount: chapters.length,
            itemBuilder: (_, index) {
              final chapter = chapters[index];
              return ListTile(
                title: Text(
                  chapter.title,
                  style: TextStyle(color: settings.textColor.value),
                ),
                onTap: () async {
                  if (settings.pagedMode.value) {
                    await controller!.evaluateJavascript(source: """
      const page = Math.floor(${chapter.offset} / window.innerWidth);
      window.scrollTo(page * window.innerWidth, 0);
    """);
                  } else {
                    await controller!.evaluateJavascript(source: """
      window.scrollTo({ top: ${chapter.offset}, behavior:'smooth' });
    """);
                  }

                  await Future.delayed(const Duration(milliseconds: 150));
                  await _syncCurrentChapter();
                  Get.back();
                },
              );
            },
          );
        }),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final iconSize = w * 0.07;
    final textScale = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: settings.backgroundColor.value,
      body: Obx(() => Stack(
        children: [

          // LOADING INDICATOR
          if (isLoading.value)
            Container(
              color: settings.backgroundColor.value,
              child: Center(child: CircularProgressIndicator()),
            ),

          // WEBVIEW
          Offstage(
            offstage: isLoading.value,
            child: InAppWebView(
              initialSettings: InAppWebViewSettings(
                useHybridComposition: false,
                transparentBackground: true,
              ),
              initialData: InAppWebViewInitialData(
                data: _wrapHtml(widget.htmlContent),
                baseUrl: WebUri("about:blank"),
              ),
              onWebViewCreated: (c) => controller = c,
              onLoadStop: (_, __) async {
                _webReady = true;

                await _applyStyle();
                await _extractChapters();
                Future.delayed(const Duration(milliseconds: 300), () {
                  _jumpToBookmark();
                });

                isLoading.value = false;
              },
              onScrollChanged: (_, __, ___) async {
                await _updateProgress();
                await _syncCurrentChapter();
              },
            ),
          ),

          // TAP LAYER TO SHOW/HIDE TOOLS
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (settings.showTools.value) {
                  settings.showTools.value = false;
                  hideTimer?.cancel();
                } else {
                  _showTools();
                }
              },
            ),
          ),

          // RIGHT SCROLL INDICATOR
          Obx(() {
            final progress = settings.progress.value.clamp(0.0, 1.0);
            return Positioned(
              top: h * 0.12,
              bottom: h * 0.1,
              right: w * 0.015,
              child: IgnorePointer(
                child: Container(
                  width: w * 0.006,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(w * 0.003),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      heightFactor: progress == 0 ? 0.04 : progress,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(w * 0.003),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),

          // TOP APPBAR
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            top: settings.showTools.value ? 0 : -h * 0.12,
            left: 0,
            right: 0,
            child: Container(
              height: h * 0.12,
              padding: EdgeInsets.symmetric(horizontal: w * 0.02),
              color: Colors.white,
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.black, size: iconSize),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: w * 0.01),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: h * 0.015),
                        child: Text(
                          _cleanTitle(widget.title),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: w * 0.045,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),

                    IconButton(
                      icon: Icon(Icons.search, color: Colors.black, size: iconSize),
                      onPressed: _openSearchSheet,
                    ),

                    TextButton(
                      onPressed: _openReaderSettings,
                      child: Text(
                        "Aa",
                        style: TextStyle(
                          fontSize: w * 0.04,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // BOTTOM CHAPTER BAR
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            bottom: settings.showTools.value ? 0 : -h * 0.08,
            left: 0,
            right: 0,
            child: Container(
              height: h * 0.08,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                border: Border(top: BorderSide(color: Colors.black12)),
              ),
              child: SafeArea(
                top: false,
                child: Obx(() {
                  final chapterIndex = settings.currentChapter + 1;
                  return Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_left, size: w * 0.07),
                        onPressed: () async {
                          settings.previousChapter(controller);
                          await Future.delayed(const Duration(milliseconds: 200));
                          await _syncCurrentChapter();
                        },
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Chapter $chapterIndex',
                            style: TextStyle(
                              fontSize: w * 0.045,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.arrow_right, size: w * 0.07),
                        onPressed: () async {
                          settings.nextChapter(controller);
                          await Future.delayed(const Duration(milliseconds: 200));
                          await _syncCurrentChapter();
                        },
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      )),
    );
  }

  String _cleanTitle(String title) {
    final name = title.split('/').last; // handles paths
    return name.replaceAll(RegExp(r'\.html?$'), '');
  }

}


class _ReaderToolsPanel extends StatelessWidget {
  final ReaderSettingsController settings;
  final InAppWebViewController? controller;
  final VoidCallback onClose;
  final VoidCallback onShowTOC;
  final Future<void> Function() updateProgress;
  final Future<void> Function() jumpToBookmark;

  const _ReaderToolsPanel(
      this.settings,
      this.controller, {
        required this.onClose,
        required this.onShowTOC,
        required this.updateProgress,
        required this.jumpToBookmark,
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = MediaQuery.of(context).size.width;

    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Reading Settings",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: settings.textColor.value,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 24),

          /// FONT SIZE
          _section("Font Size"),
          Row(
            children: [
              _circleButton(Icons.remove, settings.decreaseFont),
              SizedBox(width: 12),
              Text(
                "${settings.fontSize.value.toInt()}",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 12),
              _circleButton(Icons.add, settings.increaseFont),
            ],
          ),

          /// LINE HEIGHT
          _section("Line Height"),
          Slider(
            value: settings.lineHeight.value,
            min: 1.2,
            max: 2.5,
            activeColor: theme.primaryColor,
            onChanged: (v) => settings.lineHeight.value = v,
          ),

          /// MARGIN
          _section("Margin"),
          Slider(
            value: settings.margin.value,
            min: 8,
            max: 40,
            activeColor: theme.primaryColor,
            onChanged: (v) => settings.margin.value = v,
          ),

          /// THEMES
          _section("Theme"),
          Row(
            children: [
              _themeChip("Day", settings.dayTheme, Colors.white, Colors.black),
              _themeChip("Sepia", settings.sepiaTheme, const Color(0xFFf4ecd8), Colors.brown),
              _themeChip("Night", settings.nightTheme, Colors.black, Colors.white),
            ],
          ),

          /// FONT FAMILY
          _section("Font"),
          Wrap(
            spacing: 8,
            children: [
              _fontChip("Serif", settings.fontFamily.value == "serif", () => settings.setFont("serif")),
              _fontChip("Sans", settings.fontFamily.value == "sans-serif", () => settings.setFont("sans-serif")),
              _fontChip("Mono", settings.fontFamily.value == "monospace", () => settings.setFont("monospace")),
            ],
          ),

          /// PAGED MODE
          _section("Reading Mode"),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Paged Mode", style: TextStyle(fontWeight: FontWeight.w500)),
              Switch(
                value: settings.pagedMode.value,
                onChanged: (_) => settings.togglePagedMode(),
                activeColor: theme.primaryColor,
              ),
            ],
          ),

          /// BOOKMARKS & TOC
          const SizedBox(height: 16),
          _actionTile(
            icon: settings.isBookmarked() ? Icons.bookmark : Icons.bookmark_border,
            title: settings.isBookmarked() ? "Remove Bookmark" : "Add Bookmark",
            color: theme.primaryColor,
            onTap: () async {
              await updateProgress();
              settings.toggleBookmark();
              Get.snackbar(
                "Bookmark",
                settings.isBookmarked() ? "Added" : "Removed",
                duration: const Duration(milliseconds: 800),
              );
            },
          ),
          if (settings.isBookmarked())
            _actionTile(
              icon: Icons.my_location,
              title: "Go to Bookmark",
              color: Colors.green,
              onTap: () async {
                Navigator.pop(context);
                await jumpToBookmark();
              },
            ),
          _actionTile(
            icon: Icons.menu_book,
            title: "Table of Contents",
            color: Colors.orange,
            onTap: () {
              Navigator.pop(context);
              onShowTOC();
            },
          ),
        ],
      );
    });
  }

  /// ================= HELPERS =================

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 16),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  Widget _circleButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade300,
      ),
      padding: const EdgeInsets.all(8),
      child: Icon(icon, size: 20),
    ),
  );

  Widget _themeChip(String text, RxBool active, Color bg, Color fg) {
    return Obx(() {
      final isActive = active.value;
      return GestureDetector(
        onTap: () {
          // Turn off all themes first
          settings.dayTheme.value = false;
          settings.sepiaTheme.value = false;
          settings.nightTheme.value = false;

          // Activate the selected theme
          active.value = true;

          // Apply the colors
          settings.backgroundColor.value = bg;
          settings.textColor.value = fg;
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? bg : bg.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? fg : fg.withOpacity(0.3)),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isActive ? fg : fg.withOpacity(0.6),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    });
  }

  Widget _fontChip(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.blue : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _actionTile({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        onTap: onTap,
      ),
    );
  }
}
