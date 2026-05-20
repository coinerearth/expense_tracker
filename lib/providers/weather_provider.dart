import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  // 状态
  Weather? _weather;
  bool _isLoading = false;
  String? _error;
  String _currentCity = '北京';

  // 获取状态
  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentCity => _currentCity;

  // 加载天气数据
  Future<void> loadWeather() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await _weatherService.getWeatherByCity(_currentCity);
    } catch (e) {
      _error = e is WeatherError ? e.message : '获取天气失败';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 切换城市
  Future<void> changeCity(String city) async {
    _currentCity = city;
    await loadWeather();
  }

  // 刷新天气
  Future<void> refreshWeather() async {
    await loadWeather();
  }

  // 通过经纬度获取天气
  Future<void> loadWeatherByCoordinates(double lat, double lon) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await _weatherService.getWeatherByCoordinates(lat, lon);
    } catch (e) {
      _error = e is WeatherError ? e.message : '获取天气失败';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
