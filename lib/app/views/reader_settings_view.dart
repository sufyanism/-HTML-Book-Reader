import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reader_settings_controller.dart';

class ReaderSettingsView extends StatelessWidget {
  const ReaderSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReaderSettingsController>();
    final theme = Theme.of(context);

    final fonts = ['serif', 'sans-serif', 'monospace', 'Roboto', 'OpenSans'];

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        elevation: 0,
        title: Text(
          'Reader Settings',
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Font Size ----------
          const Text('Font Size', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Obx(() => Row(
            children: [
              IconButton(
                onPressed: controller.decreaseFont,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Slider(
                  min: 12,
                  max: 32,
                  divisions: 10,
                  value: controller.fontSize.value,
                  label: '${controller.fontSize.value.toInt()}',
                  onChanged: (v) => controller.fontSize.value = v,
                  onChangeEnd: (_) => controller.saveSettings(),
                ),
              ),
              IconButton(
                onPressed: controller.increaseFont,
                icon: const Icon(Icons.add),
              ),
            ],
          )),
          const SizedBox(height: 16),

          // ---------- Font Family ----------
          const Text('Font Family', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Obx(() => DropdownButton<String>(
            value: controller.fontFamily.value,
            isExpanded: true,
            items: fonts
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (v) {
              if (v != null) controller.setFont(v);
            },
          )),
          const SizedBox(height: 16),

          // ---------- Theme ----------
          const Text('Theme', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _themeButton(controller, 'Day', Colors.white, Colors.black),
              _themeButton(controller, 'Night', Colors.black, Colors.white),
              _themeButton(controller, 'Sepia', const Color(0xFFF5E9D3),
                  const Color(0xFF5B4636)),
              _themeButton(controller, 'Ocean', const Color(0xFFCCE5FF),
                  const Color(0xFF003366)),
              _themeButton(controller, 'Dark Green', const Color(0xFF1B2B1B),
                  const Color(0xFFB7E4C7)),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Toggle Tools ----------
          Obx(() => SwitchListTile(
            title: const Text('Show Reading Tools'),
            value: controller.showTools.value,
            onChanged: (_) => controller.toggleTools(),
          )),
          const SizedBox(height: 24),

          // ---------- Bookmark ----------
          Obx(() => ElevatedButton.icon(
            onPressed: controller.toggleBookmark,
            icon: Icon(controller.isBookmarked()
                ? Icons.bookmark
                : Icons.bookmark_outline),
            label: Text(controller.isBookmarked()
                ? 'Remove Bookmark'
                : 'Add Bookmark'),
          )),

          const SizedBox(height: 24),

          // ---------- Live Preview ----------
          const Text('Preview', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Obx(() => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: controller.backgroundColor.value,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              'The quick brown fox jumps over the lazy dog.\n1234567890',
              style: TextStyle(
                fontSize: controller.fontSize.value,
                fontFamily: controller.fontFamily.value,
                color: controller.textColor.value,
              ),
            ),
          )),
        ],
      ),
    );
  }

  // ---------- Theme Button ----------
  Widget _themeButton(
      ReaderSettingsController controller, String name, Color bg, Color text) {
    return GestureDetector(
      onTap: () => controller.setTheme(bg, text),
      child: Obx(() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(
              color: controller.backgroundColor.value == bg
                  ? Colors.blue
                  : Colors.transparent,
              width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          name,
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
        ),
      )),
    );
  }
}
