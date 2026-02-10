import 'package:get/get.dart';

class HtmlFile {
  final String name;
  final String url;
  bool isFolder;
  RxBool isFavorite;
  DateTime? lastOpened;
  final String? category;  // ✅ add this

  HtmlFile({
    required this.name,
    required this.url,
    required this.isFolder,
    bool? isFavorite,
    this.lastOpened,
    this.category,          // ✅ add to constructor
  }) : isFavorite = (isFavorite ?? false).obs;

  bool get favorite => isFavorite.value;
  set favorite(bool val) => isFavorite.value = val;

  factory HtmlFile.fromJson(Map<String, dynamic> json) {
    return HtmlFile(
      name: json['name'],
      url: json['type'] == 'file'
          ? json['download_url'] ?? json['url']
          : json['url'],
      isFolder: json['type'] == 'dir',
      isFavorite: json['isFavorite'] ?? false,
      lastOpened: json['lastOpened'] != null
          ? DateTime.tryParse(json['lastOpened'])
          : null,
      category: json['category'],  // ✅ map JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
      'isFolder': isFolder,
      'isFavorite': isFavorite.value,
      'lastOpened': lastOpened?.toIso8601String(),
      'category': category,      // ✅ save category
    };
  }
}
