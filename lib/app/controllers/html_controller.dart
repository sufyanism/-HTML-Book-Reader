import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/services/github_services.dart';
import '../models/html_file_model.dart';
import '../views/books_detail_view.dart';
import '../views/html_reader_view.dart';

enum BookFilter {
  all,
  favorites,
  unread,
  inProgress,
  completed,
  az,
  za,
}


class HtmlController extends GetxController {
  final GitHubService _service = GitHubService();
  final GetStorage box = GetStorage();

  // ================= UI STATE =================
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final Rx<BookFilter> activeFilter = BookFilter.all.obs;

  bool _booksLoaded = false;
  // ================= BOOK DETAILS =================
  final Rxn<HtmlFile> selectedBook = Rxn<HtmlFile>();


  // ================= BOOKS =================
  final RxList<HtmlFile> items = <HtmlFile>[].obs;
  final RxList<HtmlFile> filteredItems = <HtmlFile>[].obs;
  final RxString searchQuery = ''.obs;

  // ================= READER =================
  final RxString htmlContent = ''.obs;
  final RxMap<String, String> covers = <String, String>{}.obs;

  // ================= TOC =================
  final RxList<Map<String, dynamic>> toc = <Map<String, dynamic>>[].obs;

  // ================= LIBRARY & PROGRESS =================
  final RxList<HtmlFile> library = <HtmlFile>[].obs;
  final RxMap<String, double> progressMap = <String, double>{}.obs;
  final RxList<HtmlFile> filteredLibrary = <HtmlFile>[].obs;

  // ================= READING HISTORY =================
  final RxList<Map<String, dynamic>> readingHistory = <Map<String, dynamic>>[].obs;
  static const String _historyKey = 'reading_history';


  static const String _libraryKey = 'library';
  static const String _progressKey = 'progress';

  @override
  void onInit() {
    super.onInit();
    _restoreLibrary();
    _restoreHistory();
    loadBooks();
  }

  // =====================================================
  // LOAD BOOK LIST
  // =====================================================
  Future<void> loadBooks() async {
    if (_booksLoaded) return;

    try {
      isLoading.value = true;
      error.value = '';

      final result = await _service.fetchItems();
      items.assignAll(result);
      filteredItems.assignAll(result);

      _syncLibraryState();

      _booksLoaded = true;
      isLoading.value = false; // ⬅️ stop loader EARLY

      // ⬇️ fetch covers AFTER UI is ready
      unawaited(_loadCovers());
    } catch (e) {
      if (items.isEmpty) error.value = 'Failed to fetch book list';
      isLoading.value = false;
    }
  }


  void applyFilter(BookFilter filter) {
    activeFilter.value = filter;

    List<HtmlFile> list = List.from(items);

    switch (filter) {
      case BookFilter.favorites:
        list = list.where((b) => b.isFavorite.value).toList();
        break;

      case BookFilter.unread:
        list = list.where((b) => getProgress(b) == 0).toList();
        break;

      case BookFilter.inProgress:
        list = list.where((b) {
          final p = getProgress(b);
          return p > 0 && p < 1;
        }).toList();
        break;

      case BookFilter.completed:
        list = list.where((b) => getProgress(b) == 1).toList();
        break;

      case BookFilter.az:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;

      case BookFilter.za:
        list.sort((a, b) => b.name.compareTo(a.name));
        break;

      case BookFilter.all:
      default:
        break;
    }

    filteredItems.assignAll(list);
  }


  Future<void> _loadCovers() async {
    try {
      final coverMap = await _service.fetchBookCovers();

      // Normalize keys consistently
      final normalizedMap = <String, String>{};
      for (var entry in coverMap.entries) {
        final key = normalizeName(entry.key);
        normalizedMap[key] = entry.value;
      }

      covers.assignAll(normalizedMap);
      debugPrint("✅ Covers loaded: ${covers.keys.toList()}");
    } catch (e) {
      debugPrint("⚠️ Failed to load covers: $e");
    }
  }

  // =====================================================
  // OPEN HTML (SAFE + CACHED + OFFLINE + TOC)
  // =====================================================
  Future<void> openHtml(HtmlFile file) async {
    isLoading.value = true;
    error.value = '';
    toc.clear();

    String finalHtml = '';

    // ✅ Try cache first
    final cachedHtml = box.read<String>(_htmlCacheKey(file.url));
    if (cachedHtml != null && cachedHtml.isNotEmpty) {
      finalHtml = cachedHtml;
    }

    try {
      final rawHtml = await _service.fetchHtmlContent(file.url);

      final fixedHtml = rawHtml.replaceAllMapped(
        RegExp(r'src="([^"]+)"'),
            (m) {
          final src = m.group(1);
          if (src == null || src.startsWith('http')) return m.group(0)!;
          return 'src="${Uri.parse(file.url).resolve(src)}"';
        },
      );

      final safeHtml = _sanitizeHtml(fixedHtml);
      final wrappedHtml = _wrapHtml(safeHtml);

      box.write(_htmlCacheKey(file.url), wrappedHtml);
      finalHtml = wrappedHtml;

    } catch (_) {
      if (finalHtml.isEmpty) {
        error.value = "Failed to load book";
        isLoading.value = false;
        return;
      }
    }

    isLoading.value = false;

    // ✅ NOW open reader with real content
    Get.to(() => HtmlReaderWebView(
      title: file.name,
      htmlContent: finalHtml,
      fileName: file.url,
    ));
  }

  // =====================================================
// NAVIGATION
// =====================================================

  void openBookDetails(HtmlFile file) {
    selectedBook.value = file;
    Get.to(() => const BookDetailView());
  }

  void readSelectedBook() {
    final book = selectedBook.value;
    if (book == null) return;

    // 🔥 CLEAR OLD BOOK STATE FIRST
    htmlContent.value = '';
    toc.clear();

    openHtml(book);
  }



  void _addToHistory(HtmlFile file) {
    final now = DateTime.now();

    // Remove old entry if already exists
    readingHistory.removeWhere((e) => e['url'] == file.url);

    // Add new entry at the top
    readingHistory.insert(0, {
      'url': file.url,
      'name': file.name,
      'timestamp': now.toIso8601String(),
    });

    // Keep only last 50 entries
    if (readingHistory.length > 50) readingHistory.removeLast();

    // Persist
    box.write(_historyKey, readingHistory);
  }

  void _restoreHistory() {
    final savedHistory = box.read<List>(_historyKey);
    if (savedHistory != null) {
      readingHistory.assignAll(savedHistory.map((e) => Map<String, dynamic>.from(e)));
    }
  }

  // =====================================================
  // TOC GENERATION
  // =====================================================
  void _generateToc(String html) {
    toc.clear();
    try {
      final document = html_parser.parse(html);
      final headers = document.querySelectorAll('h1, h2, h3');
      for (final h in headers) {
        toc.add({
          'level': int.parse(h.localName!.substring(1)),
          'text': h.text.trim(),
          'id': h.attributes['id'] ?? h.text.trim().replaceAll(' ', '_'),
        });
      }
    } catch (e) {
      debugPrint('⚠️ TOC generation failed: $e');
    }
  }

  // =====================================================
  // HTML HELPERS
  // =====================================================
  String _wrapHtml(String body) => '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
body { padding: 14px; font-family: serif; line-height: 1.7; }
h1,h2,h3,h4,h5,h6 { font-weight: bold; margin: 16px 0 8px; }
p { margin-bottom: 12px; }
img { max-width: 100%; height: auto; margin: 10px 0; }
a { color: #1565c0; text-decoration: underline; }
</style>
</head>
<body>
$body
</body>
</html>
''';

  String _sanitizeHtml(String html) {
    html = html
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), '')
        .replaceAll(RegExp(r'<(iframe|object|embed)[^>]*>.*?</\1>', dotAll: true), '')
        .replaceAll(RegExp(r'javascript:', caseSensitive: false), '')
        .replaceAll(RegExp(r'on\w+="[^"]*"'), '')
        .replaceAll(RegExp(r"on\w+='[^']*'"), '');
    return html;
  }

  String _htmlCacheKey(String url) => 'html_cache_$url';

  // =====================================================
  // LIBRARY & PROGRESS
  // =====================================================
  void toggleFavorite(HtmlFile file) {
    final index = library.indexWhere((e) => e.url == file.url);

    if (index == -1) {
      // 🔥 ADD SAME INSTANCE TO LIBRARY
      file.isFavorite.value = true;
      library.add(file);
    } else {
      // 🔥 TOGGLE BOTH SIDES
      final libBook = library[index];
      final newValue = !libBook.isFavorite.value;

      libBook.isFavorite.value = newValue;
      file.isFavorite.value = newValue;

      // optional: remove if unfavorited
      if (!newValue) {
        library.removeAt(index);
      }
    }

    _persist();
  }

  void removeFromLibrary(HtmlFile file) {
    library.removeWhere((e) => e.url == file.url);
    progressMap.remove(file.url);
    box.remove(_htmlCacheKey(file.url));
    _persist();
  }

  void updateProgress(HtmlFile file, double value) {
    progressMap[file.url] = value.clamp(0.0, 1.0);
    _persist();
  }

  double getProgress(HtmlFile file) => progressMap[file.url] ?? 0.0;

  void resetProgress(HtmlFile file) {
    progressMap[file.url] = 0.0;
    _persist();
  }

  void _persist() {
    box.write(_libraryKey, library.map((e) => e.toJson()).toList());
    box.write(_progressKey, progressMap);
  }

  void _restoreLibrary() {
    final savedLibrary = box.read<List>(_libraryKey);
    final savedProgress = box.read<Map>(_progressKey);

    if (savedLibrary != null) {
      library.assignAll(
        savedLibrary.map((e) => HtmlFile.fromJson(Map<String, dynamic>.from(e))),
      );
    }

    if (savedProgress != null) {
      progressMap.assignAll(
        savedProgress.map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
      );
    }
  }

  // =====================================================
  // SEARCH
  // =====================================================

  void search(String query) {
    final q = query.toLowerCase().trim();
    searchQuery.value = q;

    List<HtmlFile> baseList =
    activeFilter.value == BookFilter.all ? items : filteredItems;

    if (q.isEmpty) {
      filteredItems.assignAll(baseList);
      return;
    }

    filteredItems.assignAll(
      baseList.where((book) {
        final raw = book.name.toLowerCase();

        // split "title - author"
        final parts = raw.split('-');

        final title = parts.first.trim();
        final author = parts.length > 1 ? parts.sublist(1).join('-').trim() : '';

        return raw.contains(q) ||
            title.contains(q) ||
            author.contains(q);
      }).toList(),
    );
  }

  void updateLibraryFilter(String query) {
    filteredLibrary.assignAll(
      query.isEmpty
          ? library
          : library.where((b) => b.name.toLowerCase().contains(query.toLowerCase())),
    );
  }


  // ================= SEARCH DIALOG =================
  void showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        String query = '';
        return AlertDialog(
          title: const Text("Search Books"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: "Type book name"),
            onChanged: (value) => query = value,
          ),
          actions: [
            TextButton(
              onPressed: () {
                search(query); // calls the controller's search function
                Navigator.pop(context);
              },
              child: const Text("Search"),
            ),
          ],
        );
      },
    );
  }

  void _syncLibraryState() {
    for (final libBook in library) {
      final match = items.firstWhereOrNull(
            (b) => b.url == libBook.url,
      );

      if (match != null) {
        match.isFavorite.value = libBook.isFavorite.value;
      }
    }
  }


// ================= FILTER BOTTOM SHEET =================
  void showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Obx(() {
          final active = activeFilter.value;

          Widget tile(String title, BookFilter f) => ListTile(
            title: Text(title),
            trailing: active == f
                ? const Icon(Icons.check, color: Colors.blue)
                : null,
            onTap: () {
              applyFilter(f); // calls the controller's filter function
              Navigator.pop(context);
            },
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              tile("All Books", BookFilter.all),
              tile("Favorites", BookFilter.favorites),
              tile("Unread", BookFilter.unread),
              tile("In Progress", BookFilter.inProgress),
              tile("Completed", BookFilter.completed),
              const Divider(),
              tile("A → Z", BookFilter.az),
              tile("Z → A", BookFilter.za),
              const SizedBox(height: 12),
            ],
          );
        });
      },
    );
  }

  Future<void> loadLibrary() async {
    _restoreLibrary();
    filteredLibrary.assignAll(library);
  }

  String normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'\.html?$'), '')     // remove .html
        .split('-')                             // split title - author
        .first                                 // keep title only
        .trim()
        .replaceAll(RegExp(r'[\s_]+'), '_');    // spaces → _
  }

}
