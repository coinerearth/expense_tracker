import 'package:dio/dio.dart';
import '../models/weather.dart';

class WeatherService {
  final Dio _dio = Dio();
  final String _apiKey = 'YOUR_OPENWEATHER_API_KEY'; // 替换为真实的API密钥
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getWeatherByCity(String city) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/weather',
        queryParameters: {
          'q': city,
          'appid': _apiKey,
          'units': 'metric', // 使用摄氏度
          'lang': 'zh_cn', // 使用中文
        },
      );

      if (response.statusCode == 200) {
        return Weather.fromJson(response.data);
      } else {
        throw WeatherError(
          '获取天气失败: ${response.statusMessage}',
          response.statusCode ?? 500,
        );
      }
    } catch (e) {
      throw WeatherError(
        e is DioException ? e.message ?? '网络错误' : '获取天气失败',
        500,
      );
    }
  }

  Future<Weather> getWeatherByCoordinates(double lat, double lon) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
          'lang': 'zh_cn',
        },
      );

      if (response.statusCode == 200) {
        return Weather.fromJson(response.data);
      } else {
        throw WeatherError(
          '获取天气失败: ${response.statusMessage}',
          response.statusCode ?? 500,
        );
      }
    } catch (e) {
      throw WeatherError(
        e is DioException ? e.message ?? '网络错误' : '获取天气失败',
        500,
      );
    }
  }
}
