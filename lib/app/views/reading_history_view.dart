import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/html_controller.dart';
import '../controllers/theme_controller.dart';

class ReadingHistoryView extends StatelessWidget {
  const ReadingHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final HtmlController controller = Get.find();
    final ThemeController themeController = Get.find();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final textScale = MediaQuery.of(context).textScaleFactor;

    return Obx(() {
      final bool isDark = themeController.isDarkMode.value;
      final Color bgColor = isDark ? Colors.black : Colors.white;
      final Color appBarColor = bgColor;
      final Color fgColor = isDark ? Colors.white : Colors.black;
      final Color iconBg = isDark ? Colors.grey[800]! : Colors.grey[200]!;
      final Color borderColor = isDark ? Colors.white12 : Colors.black12;
      final Color secondaryText = isDark ? Colors.white54 : Colors.black54;
      final Color iconColor = isDark ? Colors.white70 : Colors.black45;

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: appBarColor,
          foregroundColor: fgColor,
          centerTitle: true,
          title: Text(
            "Reading History",
            style: GoogleFonts.inter(
              fontSize: 22 * textScale,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ),
        body: Obx(() {
          final history = controller.readingHistory;

          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history,
                    size: 48 * (screenWidth / 375),
                    color: secondaryText,
                  ),
                  SizedBox(height: 12 * (screenHeight / 812)),
                  Text(
                    "No history yet",
                    style: GoogleFonts.inter(
                      fontSize: 16 * textScale,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.04,
              screenHeight * 0.02,
              screenWidth * 0.04,
              screenHeight * 0.03,
            ),
            itemCount: history.length,
            separatorBuilder: (_, __) => SizedBox(height: 12 * (screenHeight / 812)),
            itemBuilder: (_, i) {
              final entry = history[i];
              final title = _cleanName(entry['name']);
              final date = DateTime.parse(entry['timestamp']);

              return InkWell(
                borderRadius: BorderRadius.circular(12 * (screenWidth / 375)),
                onTap: () {
                  final book = controller.items.firstWhereOrNull(
                        (b) => b.url == entry['url'],
                  );
                  if (book != null) {
                    controller.openHtml(book);
                  } else {
                    Get.snackbar(
                      "Book not found",
                      "This book is no longer available",
                    );
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(14 * (screenWidth / 375)),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(12 * (screenWidth / 375)),
                  ),
                  child: Row(
                    children: [
                      // Book icon
                      Container(
                        height: 52 * (screenHeight / 812),
                        width: 40 * (screenWidth / 375),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(6 * (screenWidth / 375)),
                        ),
                        child: Icon(
                          Icons.menu_book,
                          size: 22 * (screenWidth / 375),
                          color: secondaryText,
                        ),
                      ),

                      SizedBox(width: 14 * (screenWidth / 375)),

                      // Title + date
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 15 * textScale,
                                fontWeight: FontWeight.w500,
                                color: fgColor,
                              ),
                            ),
                            SizedBox(height: 4 * (screenHeight / 812)),
                            Text(
                              '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
                              style: GoogleFonts.inter(
                                fontSize: 12 * textScale,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 8 * (screenWidth / 375)),

                      Icon(
                        Icons.chevron_right,
                        size: 22 * (screenWidth / 375),
                        color: iconColor,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      );
    });
  }

  String _cleanName(String name) {
    return name.replaceAll(
      RegExp(r'\.html$', caseSensitive: false),
      '',
    );
  }
}
