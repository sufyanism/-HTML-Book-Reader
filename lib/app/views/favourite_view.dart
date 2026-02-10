import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/html_controller.dart';
import '../controllers/theme_controller.dart';
import 'books_detail_view.dart';

class FavouriteBooksView extends StatelessWidget {
  const FavouriteBooksView({super.key});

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

      final favs = controller.library.where((b) => b.isFavorite.value).toList();

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: appBarColor,
          foregroundColor: fgColor,
          centerTitle: true,
          title: Text(
            "Favourites",
            style: GoogleFonts.inter(
              fontSize: 22 * textScale,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ),
        body: favs.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border,
                size: 48 * (screenWidth / 375),
                color: secondaryText,
              ),
              SizedBox(height: 12 * (screenHeight / 812)),
              Text(
                "No favourite books yet",
                style: GoogleFonts.inter(
                  fontSize: 16 * textScale,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        )
            : ListView.separated(
          padding: EdgeInsets.fromLTRB(
              screenWidth * 0.04, screenHeight * 0.02, screenWidth * 0.04, screenHeight * 0.03),
          itemCount: favs.length,
          separatorBuilder: (_, __) => SizedBox(height: 12 * (screenHeight / 812)),
          itemBuilder: (_, i) {
            final book = favs[i];
            final title = _cleanName(book.name);

            return InkWell(
              borderRadius: BorderRadius.circular(12 * (screenWidth / 375)),
              onTap: () => controller.openBookDetails(book),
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

                    // Title
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 15 * textScale,
                          fontWeight: FontWeight.w500,
                          color: fgColor,
                        ),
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
        ),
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
