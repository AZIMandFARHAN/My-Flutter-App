import 'dart:convert';
import 'package:http/http.dart' as http;

class YouTubeService {
  final String apiKey = 'AIzaSyDcJF_lSHZeXp-Dn5UbAi5eJsVSF-8e4wA';
  final String playlistId = 'PLjVLYmrlmjGfGLShoW0vVX_tcyT8u1Y3E'; // ✅ Correct format


  Future<List<Map<String, String>>> fetchPlaylistVideos() async {
    final url =
        'https://www.googleapis.com/youtube/v3/playlistItems?part=snippet&playlistId=$playlistId&maxResults=50&key=$apiKey';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List<Map<String, String>> videos = [];

      for (var item in data['items']) {
        final snippet = item['snippet'];
        final videoId = snippet['resourceId']['videoId'];
        if (videoId != null && snippet['thumbnails']?['medium']?['url'] != null) {
          videos.add({
            'title': snippet['title'],
            'thumbnail': snippet['thumbnails']['medium']['url'],
            'videoId': videoId,
          });
        }
      }
      return videos;
    } else {
      throw Exception('Failed to load playlist');
    }
  }
}