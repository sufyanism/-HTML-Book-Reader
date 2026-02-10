import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/chapter_model.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class ReaderSettingsController extends GetxController {
  final box = GetStorage();

  // ================= FONT =================
  var fontSize = 18.0.obs;
  var fontFamily = 'serif'.obs;
  var pagedMode = false.obs;
  var brightness = 1.0.obs;
  var customFontCss = ''.obs;

  // ================= READING PROGRESS =================
  var progress = 0.0.obs;

  // ================= CHAPTERS =================
  var chapters = <Chapter>[].obs;
  var currentChapterIndex = 0.obs;

  int get currentChapter => currentChapterIndex.value;

  // ================= READER THEME COLORS =================
  var backgroundColor = Colors.white.obs;
  var textColor = Colors.black.obs;

  // Theme states
  var dayTheme = true.obs;
  var nightTheme = false.obs;
  var sepiaTheme = false.obs;
  var oledTheme = false.obs;
  var oceanTheme = false.obs;
  var darkGreenTheme = false.obs;

  /// auto | day | night | sepia | oled | ocean | darkGreen
  var readerTheme = 'auto'.obs;

  // ================= UI =================
  var showTools = false.obs;

  // ================= BOOKMARKS (per file) =================
  var bookmarks = <String, double?>{}.obs;
  final RxDouble bookmarkProgress = (-1.0).obs;

  // ================= CURRENT FILE =================
  RxString currentFile = ''.obs;

  // ================= LAYOUT =================
  var lineHeight = 1.7.obs;
  var margin = 16.0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  // ================= LOAD =================
  void _loadSettings() {
    fontSize.value = box.read('fontSize') ?? 18.0;
    fontFamily.value = box.read('fontFamily') ?? 'serif';
    readerTheme.value = box.read('readerTheme') ?? 'auto';
    brightness.value = box.read('brightness') ?? 1.0;

    int? bg = box.read('backgroundColor');
    int? txt = box.read('textColor');

    if (bg != null) backgroundColor.value = Color(bg);
    if (txt != null) textColor.value = Color(txt);

    lineHeight.value = box.read('lineHeight') ?? 1.7;
    margin.value = box.read('margin') ?? 16.0;

    if (currentFile.value.isNotEmpty) {
      progress.value = box.read('${currentFile.value}_progress') ?? 0.0;
      bookmarks[currentFile.value] =
          box.read('${currentFile.value}_bookmark');
    }
  }

  // ================= SAVE =================
  void saveSettings() {
    box.write('fontSize', fontSize.value);
    box.write('fontFamily', fontFamily.value);
    box.write('backgroundColor', backgroundColor.value.value);
    box.write('textColor', textColor.value.value);
    box.write('lineHeight', lineHeight.value);
    box.write('margin', margin.value);
    box.write('readerTheme', readerTheme.value);
    box.write('brightness', brightness.value);

    if (currentFile.value.isNotEmpty) {
      box.write('${currentFile.value}_progress', progress.value);
      if (bookmarks[currentFile.value] != null) {
        box.write(
            '${currentFile.value}_bookmark', bookmarks[currentFile.value]);
      } else {
        box.remove('${currentFile.value}_bookmark');
      }
    }
  }

  // ================= FONT =================
  void increaseFont() {
    if (fontSize.value < 32) {
      fontSize.value += 2;
      saveSettings();
    }
  }

  void decreaseFont() {
    if (fontSize.value > 12) {
      fontSize.value -= 2;
      saveSettings();
    }
  }

  void setFont(String font) {
    fontFamily.value = font;
    saveSettings();
  }

  // ================= LINE HEIGHT =================
  void increaseLineHeight() {
    if (lineHeight.value < 3.0) {
      lineHeight.value += 0.1;
      saveSettings();
    }
  }

  void decreaseLineHeight() {
    if (lineHeight.value > 1.0) {
      lineHeight.value -= 0.1;
      saveSettings();
    }
  }

  // ================= MARGIN =================
  void increaseMargin() {
    if (margin.value < 64) {
      margin.value += 2;
      saveSettings();
    }
  }

  void decreaseMargin() {
    if (margin.value > 8) {
      margin.value -= 2;
      saveSettings();
    }
  }

  // ================= READER THEMES =================
  void setTheme(Color bg, Color text) {
    backgroundColor.value = bg;
    textColor.value = text;
    saveSettings();
  }

  void setDayTheme() {
    dayTheme.value = true;
    nightTheme.value = false;
    sepiaTheme.value = false;
    oledTheme.value = false;
    oceanTheme.value = false;
    darkGreenTheme.value = false;
    readerTheme.value = 'day';
    setTheme(Colors.white, Colors.black);
  }

  void setNightTheme() {
    dayTheme.value = false;
    nightTheme.value = true;
    sepiaTheme.value = false;
    oledTheme.value = false;
    oceanTheme.value = false;
    darkGreenTheme.value = false;
    readerTheme.value = 'night';
    setTheme(const Color(0xFF121212), Colors.white);
  }

  void setSepiaTheme() {
    dayTheme.value = false;
    nightTheme.value = false;
    sepiaTheme.value = true;
    oledTheme.value = false;
    oceanTheme.value = false;
    darkGreenTheme.value = false;
    readerTheme.value = 'sepia';
    setTheme(const Color(0xFFF5E9D3), const Color(0xFF5B4636));
  }

  void setOledTheme() {
    dayTheme.value = false;
    nightTheme.value = false;
    sepiaTheme.value = false;
    oledTheme.value = true;
    oceanTheme.value = false;
    darkGreenTheme.value = false;
    readerTheme.value = 'oled';
    setTheme(Colors.black, Colors.white);
  }

  void setOceanTheme() {
    dayTheme.value = false;
    nightTheme.value = false;
    sepiaTheme.value = false;
    oledTheme.value = false;
    oceanTheme.value = true;
    darkGreenTheme.value = false;
    readerTheme.value = 'ocean';
    setTheme(const Color(0xFFCCE5FF), const Color(0xFF003366));
  }

  void setDarkGreenTheme() {
    dayTheme.value = false;
    nightTheme.value = false;
    sepiaTheme.value = false;
    oledTheme.value = false;
    oceanTheme.value = false;
    darkGreenTheme.value = true;
    readerTheme.value = 'darkGreen';
    setTheme(const Color(0xFF1B2B1B), const Color(0xFFB7E4C7));
  }

  void applyAutoTheme(bool isDark, bool isOledMode) {
    if (readerTheme.value != 'auto') return;

    if (isOledMode) {
      setOledTheme();
    } else if (isDark) {
      setNightTheme();
    } else {
      setDayTheme();
    }
  }

  // ================= UI =================
  void toggleTools() => showTools.value = !showTools.value;

  // ================= BOOKMARK =================
  void toggleBookmark() {
    if (currentFile.value.isEmpty) return;
    isBookmarked() ? removeBookmark() : addBookmark();
  }

  void addBookmark() {
    if (currentFile.value.isEmpty) return;

    // default: use current scroll progress
    addBookmarkValue(progress.value);
  }

  void addBookmarkValue(double value) {
    if (currentFile.value.isEmpty) return;

    bookmarks[currentFile.value] = value;
    bookmarkProgress.value = value;

    saveSettings();
  }

  void removeBookmark() {
    if (currentFile.value.isEmpty) return;

    bookmarks[currentFile.value] = null;
    bookmarkProgress.value = -1.0;

    saveSettings();
  }

  bool isBookmarked() {
    return bookmarks[currentFile.value] != null;
  }

  double? getBookmarkProgressSafe() {
    final v = bookmarks[currentFile.value];
    if (v == null) return null;
    return v.clamp(0.0, 1.0);
  }

  // ================= FILE =================
  void setCurrentFile(String fileName) {
    currentFile.value = fileName;

    progress.value = box.read('${fileName}_progress') ?? 0.0;

    final savedBookmark = box.read('${fileName}_bookmark');
    bookmarks[fileName] = savedBookmark;
    bookmarkProgress.value = savedBookmark ?? -1.0;
  }

  void updateProgress(double offset, double maxScroll) {
    if (maxScroll <= 0 || currentFile.value.isEmpty) return;
    progress.value = (offset / maxScroll).clamp(0.0, 1.0);
    box.write('${currentFile.value}_progress', progress.value);
  }

  void togglePagedMode() {
    pagedMode.value = !pagedMode.value;
  }

  // ================= CHAPTER NAVIGATION =================
  void previousChapter(InAppWebViewController? controller) {
    if (currentChapterIndex.value > 0) {
      currentChapterIndex.value--;
      scrollToChapter(currentChapterIndex.value, controller);
    }
  }

  void nextChapter(InAppWebViewController? controller) {
    if (currentChapterIndex.value < chapters.length - 1) {
      currentChapterIndex.value++;
      scrollToChapter(currentChapterIndex.value, controller);
    }
  }

  void scrollToChapter(int index, InAppWebViewController? controller) async {
    if (controller == null || chapters.isEmpty) return;

    final chapter = chapters[index];

    if (pagedMode.value) {
      await controller.evaluateJavascript(source: """
      const page = Math.floor(${chapter.offset} / window.innerWidth);
      window.scrollTo(page * window.innerWidth, 0);
    """);
    } else {
      await controller.evaluateJavascript(source: """
      window.scrollTo({
        top: ${chapter.offset},
        behavior: 'smooth'
      });
    """);
    }
  }

}
