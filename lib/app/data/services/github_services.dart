import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:yaml/yaml.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;

import '../../core/utils/http_helper.dart';
import '../../models/html_file_model.dart';

class GitHubService {
  final box = GetStorage();

  // 🔹 REPO DETAILS
  final String repoOwner;
  final String repoName;
  final String basePath;
  final String branch;

  GitHubService({
    this.repoOwner = "Zeba-Academy",
    this.repoName = "Zeba-Books-Classics",
    this.basePath = "Books Content", // correct base path
    this.branch = "main",
  });

  // ===============================
  // FETCH DIRECTORY RECURSIVELY
  // ===============================
  Future<List<HtmlFile>> fetchItems({String path = "", int retries = 3}) async {
    final apiPath = [
      if (basePath.isNotEmpty) basePath,
      if (path.isNotEmpty) path,
    ].join('/');

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response = await HttpHelper.get(
          Uri.parse(
              "https://api.github.com/repos/$repoOwner/$repoName/contents/${apiPath.isEmpty ? '' : apiPath}?ref=$branch"),
          headers: {
            'User-Agent': 'Flutter-App',
            'Accept': 'application/vnd.github+json',
          },
        ).timeout(const Duration(seconds: 10));

        if (response.statusCode != 200) {
          throw Exception("GitHub API error: ${response.statusCode}");
        }

        final decoded = json.decode(response.body);
        final List<dynamic> data = decoded is List ? decoded : [];

        List<HtmlFile> results = [];

        for (final item in data) {
          final type = item['type'];
          final name = item['name'] as String;

          if (type == 'dir') {
            results.addAll(await fetchItems(
                path: path.isEmpty ? name : "$path/$name"));
          } else if (type == 'file' &&
              (name.toLowerCase().endsWith('.html') ||
                  name.toLowerCase().endsWith('.htm'))) {
            results.add(HtmlFile(
              name: name,
              isFolder: false,
              url: _rawFileUrl(item['path']),
            ));
          }
        }

        return await _applyIndexSorting(path, results);
      } catch (e) {
        if (attempt == retries - 1) rethrow;
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }

    return [];
  }

  // ===============================
  // RAW FILE URL
  // ===============================
  String _rawFileUrl(String filePath) {
    return "https://raw.githubusercontent.com/$repoOwner/$repoName/$branch/$filePath";
  }

  // ===============================
  // INDEX SORTING (JSON + YAML)
  // ===============================
  Future<List<HtmlFile>> _applyIndexSorting(
      String path, List<HtmlFile> files) async {
    if (basePath.isEmpty && path.isEmpty) return files;

    final indexBase = [
      if (basePath.isNotEmpty) basePath,
      if (path.isNotEmpty) path,
      'index',
    ].join('/');

    try {
      // JSON INDEX
      final jsonResp = await http.get(Uri.parse(
          "https://raw.githubusercontent.com/$repoOwner/$repoName/$branch/$indexBase.json"));

      if (jsonResp.statusCode == 200) {
        final List<dynamic> orderData = json.decode(jsonResp.body);
        final orderMap = <String, int>{};
        for (int i = 0; i < orderData.length; i++) {
          final name = orderData[i]['name'];
          if (name != null) orderMap[name] = i;
        }
        files.sort(
                (a, b) => (orderMap[a.name] ?? 9999).compareTo(orderMap[b.name] ?? 9999));
        return files;
      }

      // YAML INDEX
      final yamlResp = await http.get(Uri.parse(
          "https://raw.githubusercontent.com/$repoOwner/$repoName/$branch/$indexBase.yaml"));

      if (yamlResp.statusCode == 200) {
        final yamlData = loadYaml(yamlResp.body) as YamlList;
        final orderMap = <String, int>{};
        for (int i = 0; i < yamlData.length; i++) {
          final name = yamlData[i]['name'];
          if (name != null) orderMap[name] = i;
        }
        files.sort(
                (a, b) => (orderMap[a.name] ?? 9999).compareTo(orderMap[b.name] ?? 9999));
      }
    } catch (_) {}
    return files;
  }

  // ===============================
  // FETCH HTML WITH CACHE + OFFLINE
  // ===============================
  Future<String> fetchHtmlContent(String url, {int retries = 3}) async {
    final cached = box.read<String>(url);
    if (cached != null) return cached;

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response =
        await HttpHelper.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) throw Exception("HTML load failed");

        String content = utf8.decode(response.bodyBytes);
        // 🔹 Fix relative images inside HTML
        content = _fixImagePaths(content, url);

        box.write(url, content);
        return content;
      } catch (e) {
        if (attempt == retries - 1) rethrow;
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }

    throw Exception("Unable to load HTML");
  }

  // ===============================
  // FIX RELATIVE IMAGE PATHS
  // ===============================
  String _fixImagePaths(String htmlContent, String htmlUrl) {
    final document = html_parser.parse(htmlContent);
    final imgs = document.getElementsByTagName('img');

    for (var img in imgs) {
      final src = img.attributes['src'];
      if (src != null && !src.startsWith('http')) {
        final resolved = Uri.parse(htmlUrl).resolve(src).toString();
        img.attributes['src'] = resolved;
      }
    }

    return document.outerHtml;
  }

  // ===============================
  // BOOK COVERS
  // ===============================
  Future<Map<String, String>> fetchBookCovers() async {
    final folderName = Uri.encodeComponent('Books Cover'); // correct folder

    final response = await http.get(
      Uri.parse(
          "https://api.github.com/repos/$repoOwner/$repoName/contents/$folderName?ref=$branch"),
      headers: {
        'User-Agent': 'Flutter-App',
        'Accept': 'application/vnd.github.v3+json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load covers");
    }

    final List data = json.decode(response.body);

    return {
      for (var e in data) e['name'].toString().split('.').first: _rawFileUrl(e['path']),
    };
  }
}
