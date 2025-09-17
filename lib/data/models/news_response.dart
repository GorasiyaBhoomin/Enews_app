import 'package:flutter/foundation.dart';
class NewsResponse {
  final String status;
  final List<NewsItem> news;

  NewsResponse({required this.status, required this.news});

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      // Comment out noisy logs in release/profile builds
      // ignore: avoid_print
      print('🔍 Full API Response received');
    }
    
    // CurrentsAPI returns 'news' array, but check for alternatives including RSS 'items'
    final dynamic newsRaw = json['news'] ?? json['articles'] ?? json['data'] ?? json['items'];
    final List<dynamic> newsList = newsRaw is List ? newsRaw : [];
    
    if (kDebugMode) {
      // ignore: avoid_print
      print('🔍 Found ${newsList.length} news items');
    }

    return NewsResponse(
      status: (json['status'] ?? 'ok').toString(),
      news: newsList
          .map<NewsItem>((item) => NewsItem.fromJson(
                item is Map<String, dynamic> ? item : <String, dynamic>{},
              ))
          .toList(),
    );
  }
}

String? _extractFirstImageFromHtml(String? html) {
  if (html == null || html.isEmpty) return null;
  try {
    final RegExp imgTag = RegExp("<img[^>]+src=['\"]([^'\"]+)['\"]", caseSensitive: false);
    final match = imgTag.firstMatch(html);
    if (match != null && match.groupCount >= 1) {
      final candidate = match.group(1);
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
    // Some feeds use data-src
    final RegExp dataSrc = RegExp("data-src=['\"]([^'\"]+)['\"]", caseSensitive: false);
    final match2 = dataSrc.firstMatch(html);
    if (match2 != null && match2.groupCount >= 1) {
      final candidate = match2.group(1);
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
  } catch (_) {}
  return null;
}

class NewsItem {
  final String id;
  final String title;
  final String description;
  final String url;
  final String author;
  final String? image;
  final String language;
  final List<String> category;
  final String published;

  NewsItem({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.author,
    this.image,
    required this.language,
    required this.category,
    required this.published,
  });

  String get formattedDate {
    try {
      final date = DateTime.parse(published).toLocal();
      final String Function(int) twoDigits = (int n) => n.toString().padLeft(2, '0');
      final day = twoDigits(date.day);
      final month = twoDigits(date.month);
      final year = date.year.toString();
      final hour = twoDigits(date.hour);
      final minute = twoDigits(date.minute);
      return '$day/$month/$year $hour:$minute';
    } catch (_) {
      return published.toString();
    }
  }

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final dynamic categoryRaw = json['category'];
    List<String> categoryList;
    if (categoryRaw is List) {
      categoryList = categoryRaw.map((e) => e.toString()).toList();
    } else if (categoryRaw != null) {
      categoryList = [categoryRaw.toString()];
    } else {
      categoryList = const [];
    }

    // Try multiple possible image fields commonly found across APIs and RSS
    String? imageValue;
    final dynamic imageRaw = json['image'] ?? json['urlToImage'] ?? json['thumbnail'];
    if (imageRaw != null && imageRaw.toString().isNotEmpty && imageRaw.toString() != 'None') {
      imageValue = imageRaw.toString();
    }
    // Check RSS enclosure
    if (imageValue == null && json['enclosure'] is Map) {
      final Map enclosure = json['enclosure'] as Map;
      final dynamic link = enclosure['link'] ?? enclosure['url'];
      if (link != null && link.toString().isNotEmpty) {
        imageValue = link.toString();
      }
    }
    // Extract from HTML description if still missing
    if (imageValue == null) {
      imageValue = _extractFirstImageFromHtml(json['description']?.toString());
    }

    return NewsItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      description: (json['description'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      author: (json['author'] ?? 'Unknown').toString(),
      image: imageValue,
      language: (json['language'] ?? '').toString(),
      category: categoryList,
      published: (json['published'] ?? '').toString(),
    );
  }
}
