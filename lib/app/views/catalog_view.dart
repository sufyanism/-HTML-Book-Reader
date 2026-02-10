import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/html_controller.dart';
import '../controllers/theme_controller.dart';

class CatalogView extends StatefulWidget {
  const CatalogView({super.key});

  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  final HtmlController controller = Get.find();
  final ThemeController themeController = Get.find();
  final RxString activeGenre = "All".obs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;
    final scale = MediaQuery.of(context).textScaleFactor.clamp(1.0, 1.15);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: SizedBox.expand(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _topBar(theme, w, scale),

            Padding(
              padding: EdgeInsets.fromLTRB(w * .04, 14, w * .035, 14),
              child: Text(
                "Genres",
                style: GoogleFonts.inter(
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ),

            Obx(() => SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: w * .035),
                children: [
                  _chip("All", theme),
                  _chip("Adventure", theme),
                  _chip("Art", theme),
                  _chip("Biography", theme),
                  _chip("Drama", theme),
                  _chip("Fantasy", theme),
                  _chip("Health", theme),
                ],
              ),
            )),

            SizedBox(height: h * 0.01),

            _bookGrid(theme, w, h, scale),
          ],
        ),
      ),)
    );
  }

  // ================= TOP BAR =================

  Widget _topBar(ThemeData theme, double w, double scale) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: w * .035, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            height: 40,
            width: 48,
            child: Image.asset(
              'assets/images/zeba_logo.jpg',
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: w * .02),

          Expanded(
            child: Center(
              child: Text(
                "Catalog",
                style: GoogleFonts.inter(
                  fontSize: 24 * scale,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ),
          ),

          SizedBox(width: w * .02),

          IconButton(
            onPressed: () => controller.showSearchDialog(context),
            icon: Icon(Icons.search, size: 24),
          ),

          SizedBox(width: w * .015),

          IconButton(
            onPressed: () => controller.showFilterSheet(context),
            icon: Icon(Icons.filter_alt, size: 24),
          ),
        ],
      ),
    );
  }

  // ================= BOOK GRID =================

  Widget _bookGrid(ThemeData theme, double w, double h, double scale) {
    return Expanded(
      child: Obx(() {
        final books = activeGenre.value == "All"
            ? controller.items
            : controller.items
            .where((b) => b.name
            .toLowerCase()
            .contains(activeGenre.value.toLowerCase()))
            .toList();

        if (books.isEmpty) {
          return Center(
            child: Text(
              "No books found",
              style: GoogleFonts.inter(
                fontSize: 14 * scale,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        // Adaptive card width (keeps same visual density)
        final itemWidth = w < 400 ? 140 : w < 700 ? 160 : 190;

        return GridView.builder(
          padding: EdgeInsets.fromLTRB(w * .035, 6, w * .035, 14),
          itemCount: books.length,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: itemWidth.toDouble(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 16,
            childAspectRatio: 0.55,
          ),
          itemBuilder: (_, i) {
            final book = books[i];
            final img =
            controller.covers[controller.normalizeName(book.name)];

            return GestureDetector(
              onTap: () => controller.openBookDetails(book),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0),
                          child: AspectRatio(
                            aspectRatio: 2 / 3,
                            child: img != null
                                ? Image.network(img, fit: BoxFit.cover)
                                : Container(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? theme.colorScheme.surfaceVariant
                                  : const Color.fromRGBO(217, 217, 217, 0.83),
                              child: const Icon(Icons.menu_book),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        book.name.split('.').first,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.8 * scale,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      }),
    );
  }

  // ================= GENRE CHIP =================

  Widget _chip(String text, ThemeData theme) {
    final active = activeGenre.value == text;

    return GestureDetector(
      onTap: () => activeGenre.value = text,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? theme.primaryColor
                : Theme.of(context).brightness == Brightness.dark
                ? theme.colorScheme.surfaceVariant
                : const Color.fromRGBO(217, 217, 217, 0.83),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: active
                  ? theme.colorScheme.onPrimary
                  : theme.textTheme.bodyMedium?.color,
            ),
          ),
        ),
      ),
    );
  }
}
