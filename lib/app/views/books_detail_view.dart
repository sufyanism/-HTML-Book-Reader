import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/html_controller.dart';

class BookDetailView extends StatelessWidget {
  const BookDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HtmlController>();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: const BackButton(),
        centerTitle: true,
        title: Obx(() => Text(
          cleanBookName(controller.selectedBook.value?.name),
          overflow: TextOverflow.ellipsis,
        )),
        actions: [
          Obx(() {
            final book = controller.selectedBook.value;
            if (book == null) return const SizedBox();

            return IconButton(
              icon: Icon(
                book.isFavorite.value
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              onPressed: () {
                controller.toggleFavorite(book);
              },
            );
          }),
        ],
      ),
      body: Obx(() {
        final book = controller.selectedBook.value;
        if (book == null) return const SizedBox();

        final coverKey = controller.normalizeName(book.name);
        final cover = controller.covers[coverKey];
        final current = controller.selectedBook.value;

        final recommendations = controller.items
            .where((b) => b.url != current?.url)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= MAIN BOOK INFO =================
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(0),
                    child: SizedBox(
                      height: 240,
                      width: 160,
                      child: cover != null
                          ? CachedNetworkImage(
                        imageUrl: cover,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Icon(
                              Icons.menu_book,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          'Lauren Roberts',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Number of pages: 528',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Interest age: From 14 years',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Language: English',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: 180,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: controller.readSelectedBook,
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: const Color(0xFFE0E0E0),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Read',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ================= RECOMMENDATIONS =================
              const Text(
                'You may also like:',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recommendations.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.55,
                ),
                itemBuilder: (context, i) {
                  final b = recommendations[i];
                  final img = controller.covers[controller.normalizeName(b.name)];

                  return GestureDetector(
                    onTap: () {
                      controller.selectedBook.value = null;
                      controller.openBookDetails(b);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 165,
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.zero,
                            child: img != null
                                ? CachedNetworkImage(
                              imageUrl: img,
                              fit: BoxFit.cover,
                            )
                                : Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.menu_book),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cleanBookName(b.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }),
    );
  }
}

// Helper to remove .html
String cleanBookName(String? name) {
  if (name == null) return '';
  return name.replaceAll(RegExp(r'\.html$', caseSensitive: false), '');
}
