import 'package:flutter/material.dart';

/// 支出二级分类模型
class ExpenseCategory {
  final String name;
  final IconData icon;
  final List<String> subCategories;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.subCategories,
  });
}

/// 支出分类数据（二级类目）
final List<ExpenseCategory> expenseCategories = [
  ExpenseCategory(
    name: '固定支出',
    icon: Icons.account_balance,
    subCategories: ['房贷', '物业费', '车位费', '车险费', '商业保险', '其他'],
  ),
  ExpenseCategory(
    name: '生活缴费',
    icon: Icons.electrical_services,
    subCategories: ['水费', '电费', '燃气费', '话费'],
  ),
  ExpenseCategory(
    name: '餐饮开销',
    icon: Icons.restaurant,
    subCategories: ['三餐吃喝', '买菜', '水果零食', '外卖', '外出吃饭', '其他'],
  ),
  ExpenseCategory(
    name: '交通',
    icon: Icons.directions_car,
    subCategories: ['保养维修', '加油', '其他'],
  ),
  ExpenseCategory(
    name: '家居用品',
    icon: Icons.home,
    subCategories: ['纸品类', '洗护类', '护肤类', '清洁类', '易耗品', '药品类', '其他'],
  ),
  ExpenseCategory(
    name: '大件用品',
    icon: Icons.weekend,
    subCategories: ['家具', '家电'],
  ),
  ExpenseCategory(
    name: '子女教育',
    icon: Icons.child_care,
    subCategories: ['奶粉辅食', '尿不湿', '玩具', '服装鞋袜', '学费', '兴趣班', '其他'],
  ),
  ExpenseCategory(
    name: '人情往来',
    icon: Icons.people,
    subCategories: ['婚丧嫁娶', '礼尚往来', '其他'],
  ),
  ExpenseCategory(
    name: '旅游娱乐',
    icon: Icons.flight,
    subCategories: ['旅游', '娱乐', '其他'],
  ),
  ExpenseCategory(
    name: '其他',
    icon: Icons.more_horiz,
    subCategories: ['其他'],
  ),
];

/// 获取分类图标
IconData getCategoryIcon(String categoryName) {
  final category = expenseCategories.firstWhere(
    (c) => c.name == categoryName,
    orElse: () => expenseCategories.last,
  );
  return category.icon;
}

/// 获取分类颜色
Color getCategoryColor(String categoryName) {
  final colors = [
    const Color(0xFFEF4444), // 红色
    const Color(0xFF3B82F6), // 蓝色
    const Color(0xFFF59E0B), // 橙色
    const Color(0xFF10B981), // 绿色
    const Color(0xFF8B5CF6), // 紫色
    const Color(0xFFEC4899), // 粉色
    const Color(0xFF06B6D4), // 青色
    const Color(0xFF84CC16), // 黄绿
    const Color(0xFFF97316), // 橙红
    const Color(0xFF6B7280), // 灰色
  ];

  final index = expenseCategories.indexWhere((c) => c.name == categoryName);
  return colors[index != -1 ? index : colors.length - 1];
}
