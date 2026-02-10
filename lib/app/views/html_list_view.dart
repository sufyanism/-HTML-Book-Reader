import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/html_controller.dart';
import '../models/html_file_model.dart';

class HomeBooksView extends StatelessWidget {
  HomeBooksView({super.key});

  final HtmlController controller = Get.find<HtmlController>();

  String cleanName(String name) =>
      name.contains('.') ? name.split('.').first : name;

  String? cover(String name) {
    final key = _normalizeName(name);
    return controller.covers[key];
  }

  String _normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'\.html?$'), '')
        .split('-')
        .first
        .trim()
        .replaceAll(RegExp(r'[\s_]+'), '_');
  }

  // ================= FILTER =================

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Obx(() {
          final active = controller.activeFilter.value;

          Widget tile(String title, BookFilter f) => ListTile(
            title: Text(title),
            trailing:
            active == f ? const Icon(Icons.check, color: Colors.blue) : null,
            onTap: () {
              controller.applyFilter(f);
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

  // ================= MAIN =================

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;

            return Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: 16,
                ),
                children: [
                  _topSearchBar(context),
                  const SizedBox(height: 20),

                  _section(context, "New Books", controller.filteredItems, w, theme),
                  _section(context, "For You", controller.filteredItems, w, theme),
                  _section(context, "Popular Books", controller.filteredItems, w, theme),
                ],
              );
            });
          },
        ),
      ),
    );
  }

  // ================= SEARCH BAR =================

  Widget _topSearchBar(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final textScale = MediaQuery.of(context).textScaleFactor;
    final isDark = Theme.of(context).brightness == Brightness.dark;


    return Row(
      children: [
        SizedBox(
          height: h * 0.06,
          width: w * 0.12,
          child: Image.asset(
            'assets/images/zeba_logo.jpg',
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(width: w * 0.02),
        Expanded(
          child: Container(
            height: h * 0.06,
            padding: EdgeInsets.symmetric(horizontal: w * 0.03),
            decoration: BoxDecoration(
              color: isDark
                  ? Theme.of(context).colorScheme.surfaceVariant
                  : const Color.fromRGBO(217, 217, 217, 0.83),
              borderRadius: BorderRadius.circular(w * 0.025),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  size: w * 0.05,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
                SizedBox(width: w * 0.02),
                Expanded(
                  child: TextField(
                    onChanged: controller.search,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14 * textScale,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search",
                      border: InputBorder.none,
                      isDense: true,
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14 * textScale,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: w * 0.025),
        GestureDetector(
          onTap: () => _showFilterSheet(context),
          child: Icon(Icons.filter_alt, size: w * 0.06),
        ),
      ],
    );
  }

  Widget _section(
      BuildContext context,
      String title,
      RxList<HtmlFile> books,
      double width,
      ThemeData theme,
      ){
    int itemsPerRow = 3;
    if (width >= 1200) itemsPerRow = 6;
    else if (width >= 900) itemsPerRow = 5;
    else if (width >= 700) itemsPerRow = 4;

    final spacing = width * 0.02;
    final totalSpacing = spacing * (itemsPerRow - 1);
    final cardWidth = (width - totalSpacing - width * 0.08) / itemsPerRow;
    final cardHeight = cardWidth * 1.55;
    final textScale = MediaQuery.of(Get.context!).textScaleFactor;
    final isDark = Theme.of(context).brightness == Brightness.dark;


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18 * textScale,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "See all",
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(50, 134, 204, 1),
                fontSize: 14 * textScale,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing),
        SizedBox(
          height: cardHeight + 46,
          child: Obx(() {
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: books.length,
              separatorBuilder: (_, __) => SizedBox(width: spacing),
              itemBuilder: (_, i) {
                final book = books[i];
                final img = cover(book.name);

                return GestureDetector(
                  onTap: () => controller.openBookDetails(book),
                  child: SizedBox(
                    width: cardWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 2 / 3,
                          child: Container(
                            color: isDark
                                ? theme.colorScheme.surfaceVariant
                                : const Color.fromRGBO(217, 217, 217, 0.83),
                            child: img != null
                                ? CachedNetworkImage(
                              imageUrl: img,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2)),
                              errorWidget: (_, __, ___) =>
                                  Icon(Icons.menu_book, size: width * 0.05),
                            )
                                : Icon(Icons.menu_book, size: width * 0.05),
                          ),
                        ),                        SizedBox(height: spacing * 0.5),
                        Text(
                          cleanName(book.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12 * textScale,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
        SizedBox(height: spacing * 2),
      ],
    );
  }


}
