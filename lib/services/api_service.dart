import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../models/expense.dart';
import '../models/statistics.dart';
import '../models/transaction.dart';
import '../pages/login_page.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String baseUrl = 'http://8.136.225.248/api';

  late Dio _dio;
  String? _token;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        print('=== Request ===');
        print('URL: ${options.uri}');
        print('Headers: ${options.headers}');
        print('Authorization: ${options.headers['Authorization']}');
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        // 处理 token 失效（401）
        if (error.response?.statusCode == 401) {
          print('=== Token 失效，需要重新登录 ===');

          // 清除本地 token
          await clearToken();

          // 使用全局 navigator key 跳转到登录页面
          final context = navigatorKey.currentContext;
          if (context != null && context.mounted) {
            // 显示提示
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('登录已过期，请重新登录'),
                behavior: SnackBarBehavior.floating,
              ),
            );

            // 清除路由栈并跳转到登录页
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
  }

  bool get isAuthenticated => _token != null;

  // ========== 认证相关 ==========

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data?['message'] ?? '登录失败'};
    }
  }

  Future<Map<String, dynamic>> register(String username, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'username': username,
        'password': password,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data?['message'] ?? '注册失败'};
    }
  }

  // ========== 交易记录相关（兼容旧版）==========

  /// 获取支出记录 - 使用旧版 /expenses 接口
  Future<List<Transaction>> getExpensesAsTransactions({
    String? period,
    String? category,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (period != null) queryParams['period'] = period;
      if (category != null) queryParams['category'] = category;

      final response = await _dio.get(
        '/expenses',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final data = response.data as List;
      return data.map((e) {
        // 将旧版 expense 数据转换为 Transaction，添加 type 字段
        final json = Map<String, dynamic>.from(e);
        json['type'] = 'expense';
        return Transaction.fromJson(json);
      }).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) {
        print('Error fetching expenses: ${e.message}');
      }
      return [];
    }
  }

  /// 获取收入记录 - 尝试调用 /incomes 接口，失败返回空列表
  Future<List<Transaction>> getIncomesAsTransactions({
    String? period,
    String? category,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (period != null) queryParams['period'] = period;
      if (category != null) queryParams['category'] = category;

      final response = await _dio.get(
        '/incomes',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final data = response.data as List;
      return data.map((e) {
        final json = Map<String, dynamic>.from(e);
        json['type'] = 'income';
        return Transaction.fromJson(json);
      }).toList();
    } on DioException catch (e) {
      // 404 表示后端尚未支持收入接口，静默处理；其他错误打印日志
      if (e.response?.statusCode != 404) {
        print('Error fetching incomes: ${e.message}');
      }
      return [];
    }
  }

  /// 创建支出记录 - 使用旧版接口
  Future<Transaction> createExpenseTransaction({
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    final response = await _dio.post('/expenses', data: {
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    });
    final json = Map<String, dynamic>.from(response.data);
    json['type'] = 'expense';
    return Transaction.fromJson(json);
  }

  /// 创建收入记录
  Future<Transaction> createIncomeTransaction({
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    try {
      final response = await _dio.post('/incomes', data: {
        'amount': amount,
        'category': category,
        'date': date,
        'note': note,
      });
      final json = Map<String, dynamic>.from(response.data);
      json['type'] = 'income';
      return Transaction.fromJson(json);
    } on DioException catch (e) {
      throw Exception('收入功能需要后端支持: ${e.message}');
    }
  }

  /// 更新支出记录 - 使用旧版接口
  Future<Transaction> updateExpenseTransaction({
    required String id,
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    final response = await _dio.put('/expenses/$id', data: {
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    });
    final json = Map<String, dynamic>.from(response.data);
    json['type'] = 'expense';
    return Transaction.fromJson(json);
  }

  /// 更新收入记录
  Future<Transaction> updateIncomeTransaction({
    required String id,
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    final response = await _dio.put('/incomes/$id', data: {
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    });
    final json = Map<String, dynamic>.from(response.data);
    json['type'] = 'income';
    return Transaction.fromJson(json);
  }

  /// 删除交易记录 - 根据类型选择接口
  Future<void> deleteTransaction(String id, TransactionType type) async {
    if (type == TransactionType.expense) {
      await _dio.delete('/expenses/$id');
    } else {
      await _dio.delete('/incomes/$id');
    }
  }

  // ========== 兼容旧版接口（保留）==========

  Future<List<Expense>> getExpenses({String? category}) async {
    final response = await _dio.get(
      '/expenses',
      queryParameters: category != null ? {'category': category} : null,
    );
    return (response.data as List).map((e) => Expense.fromJson(e)).toList();
  }

  Future<Expense> createExpense({
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    final response = await _dio.post('/expenses', data: {
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    });
    return Expense.fromJson(response.data);
  }

  Future<Expense> updateExpense({
    required String id,
    required double amount,
    required String category,
    required String date,
    String note = '',
  }) async {
    final response = await _dio.put('/expenses/$id', data: {
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
    });
    return Expense.fromJson(response.data);
  }

  Future<void> deleteExpense(String id) async {
    await _dio.delete('/expenses/$id');
  }

  // ========== 统计相关 ==========

  Future<Statistics> getStatistics(String period) async {
    final response = await _dio.get('/statistics', queryParameters: {'period': period});
    return Statistics.fromJson(response.data);
  }

  /// 获取收支对比统计
  Future<Map<String, dynamic>> getComparisonStatistics(String period) async {
    final response = await _dio.get(
      '/statistics/comparison',
      queryParameters: {'period': period},
    );
    return response.data;
  }
}

final apiService = ApiService();
