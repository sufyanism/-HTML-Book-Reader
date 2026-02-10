import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:html_viewer/app/views/login_screen.dart';
import '../controllers/theme_controller.dart';
import 'favourite_view.dart';
import 'reading_history_view.dart';

class ProfileView extends StatelessWidget {
  ProfileView({super.key});

  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    // Scale factors
    double avatarSize = size.width * 0.18; // Responsive avatar
    double spacingSmall = size.height * 0.015;
    double spacingMedium = size.height * 0.03;
    double spacingLarge = size.height * 0.05;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(size.height * 0.08),
        child: SafeArea(
          bottom: false,
          child: Container(
            height: size.height * 0.08,
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
            child: Stack(
              alignment: Alignment.center,
              children: [_buildTopBar(context, size)],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: spacingLarge),

            // Avatar + info
            Row(
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.dividerColor, width: 2),
                  ),
                  child: Icon(Icons.person, size: avatarSize * 0.55, color: theme.iconTheme.color),
                ),
                SizedBox(width: size.width * 0.04),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Name Surname",
                        style: GoogleFonts.inter(
                          fontSize: size.width * 0.045,
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      SizedBox(height: spacingSmall),
                      Text(
                        "namesurname@gmail.com",
                        style: GoogleFonts.inter(
                          fontSize: size.width * 0.035,
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: spacingMedium),

            _item(
              context,
              icon: Icons.favorite_border,
              title: "Favourites",
              onTap: () => Get.to(() => const FavouriteBooksView()),
            ),
            _item(
              context,
              icon: Icons.history,
              title: "Reading History",
              onTap: () => Get.to(() => const ReadingHistoryView()),
            ),
            Obx(() => _item(
              context,
              icon: Icons.dark_mode_outlined,
              title: "Dark mode",
              trailing: Switch(
                value: themeController.isDarkMode.value,
                onChanged: themeController.toggleTheme,
              ),
            )),
            _item(
              context,
              icon: Icons.contact_mail,
              title: "Contact",
              onTap: () => _showContactSheet(context, size),
            ),
            _item(
              context,
              icon: Icons.info_outline,
              title: "About App",
              onTap: () => _showAboutSheet(context, size),
            ),
            SizedBox(height: spacingMedium),

            // Logout button
            Container(
              width: double.infinity,
              height: size.height * 0.065,
              margin: EdgeInsets.only(bottom: spacingLarge),
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextButton.icon(
                onPressed: () {
                  Get.off(() => LoginScreen());
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: Text(
                  "Log Out",
                  style: TextStyle(color: Colors.white, fontSize: size.width * 0.04),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, Size size) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          height: size.height * 0.06,
          width: size.width * 0.12,
          child: Image.asset('assets/images/zeba_logo.jpg', fit: BoxFit.contain),
        ),
        const Spacer(),
        Text(
          "My Profile",
          style: GoogleFonts.inter(
            fontSize: size.width * 0.06,
            fontWeight: FontWeight.w600,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _item(BuildContext context,
      {required IconData icon, required String title, Widget? trailing, VoidCallback? onTap}) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: width * 0.14,
        margin: EdgeInsets.only(bottom: width * 0.03),
        padding: EdgeInsets.symmetric(horizontal: width * 0.035),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor, width: 1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, size: width * 0.06, color: theme.iconTheme.color),
            SizedBox(width: width * 0.03),
            Expanded(
              child: Text(title,
                  style: TextStyle(fontSize: width * 0.04, color: theme.textTheme.bodyLarge?.color)),
            ),
            trailing ?? Icon(Icons.arrow_forward_ios, size: width * 0.035, color: theme.iconTheme.color),
          ],
        ),
      ),
    );
  }

  void _showContactSheet(BuildContext context, Size size) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.25,
          minChildSize: 0.15,
          maxChildSize: 0.4,
          builder: (_, controllerScroll) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: size.height * 0.02),
              child: ListView(
                controller: controllerScroll,
                children: [
                  Center(
                    child: Container(
                      width: size.width * 0.12,
                      height: size.height * 0.005,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  Center(
                    child: Text(
                      "Contact Us",
                      style: GoogleFonts.inter(
                        fontSize: size.width * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Center(
                    child: Text(
                      "Email: support@zebabooks.com\nPhone: +91 1234567890",
                      style: GoogleFonts.inter(
                        fontSize: size.width * 0.038,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: size.height * 0.025),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.06, vertical: size.height * 0.015),
                      ),
                      child: Text(
                        "Close",
                        style: TextStyle(fontSize: size.width * 0.04),
                      ),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAboutSheet(BuildContext context, Size size) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.2,
          maxChildSize: 0.7,
          builder: (_, controllerScroll) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: size.height * 0.02),
              child: ListView(
                controller: controllerScroll,
                children: [
                  Center(
                    child: Container(
                      width: size.width * 0.12,
                      height: size.height * 0.005,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  Center(
                    child: Image.asset(
                      'assets/images/zeba_logo.jpg',
                      width: size.width * 0.15,
                      height: size.width * 0.15,
                    ),
                  ),
                  SizedBox(height: size.height * 0.015),
                  Center(
                    child: Text(
                      "Zeba Books",
                      style: GoogleFonts.inter(
                        fontSize: size.width * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.005),
                  Center(
                    child: Text(
                      "v1.0.0",
                      style: GoogleFonts.inter(
                        fontSize: size.width * 0.035,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.025),
                  Text(
                    "Welcome to Zeba Books! This is a modern book reader app where you can explore, read, and manage your favorite books. Enjoy a seamless reading experience with dark mode, favorites, and history tracking features.",
                    style: GoogleFonts.inter(
                      fontSize: size.width * 0.038,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  SizedBox(height: size.height * 0.025),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.06, vertical: size.height * 0.015),
                      ),
                      child: Text(
                        "Close",
                        style: TextStyle(fontSize: size.width * 0.04),
                      ),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
