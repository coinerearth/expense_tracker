import 'package:flutter/material.dart';

/// 类目 ID 定义（前端使用 ID，与后端解耦）
/// 格式: "一级分类-二级分类"
class CategoryIds {
  // 固定支出
  static const String housingLoan = 'fixed-housing-loan';
  static const String propertyFee = 'fixed-property-fee';
  static const String parkingFee = 'fixed-parking-fee';
  static const String carInsurance = 'fixed-car-insurance';
  static const String commercialInsurance = 'fixed-commercial-insurance';
  static const String fixedOther = 'fixed-other';

  // 生活缴费
  static const String waterBill = 'utilities-water';
  static const String electricityBill = 'utilities-electricity';
  static const String gasBill = 'utilities-gas';
  static const String phoneBill = 'utilities-phone';

  // 餐饮开销
  static const String dailyMeals = 'food-daily-meals';
  static const String groceries = 'food-groceries';
  static const String snacks = 'food-snacks';
  static const String takeout = 'food-takeout';
  static const String diningOut = 'food-dining-out';
  static const String foodOther = 'food-other';

  // 交通
  static const String carMaintenance = 'transport-maintenance';
  static const String fuel = 'transport-fuel';
  static const String transportOther = 'transport-other';

  // 家居用品
  static const String paperProducts = 'home-paper';
  static const String personalCare = 'home-personal-care';
  static const String skincare = 'home-skincare';
  static const String cleaning = 'home-cleaning';
  static const String consumables = 'home-consumables';
  static const String medicine = 'home-medicine';
  static const String homeOther = 'home-other';

  // 大件用品
  static const String furniture = 'big-furniture';
  static const String appliance = 'big-appliance';

  // 子女教育
  static const String babyFood = 'child-food';
  static const String diapers = 'child-diapers';
  static const String toys = 'child-toys';
  static const String childClothes = 'child-clothes';
  static const String tuition = 'child-tuition';
  static const String interestClass = 'child-interest-class';
  static const String childOther = 'child-other';

  // 人情往来
  static const String weddings = 'social-weddings';
  static const String gifts = 'social-gifts';
  static const String socialOther = 'social-other';

  // 旅游娱乐
  static const String travel = 'entertainment-travel';
  static const String entertainment = 'entertainment-entertainment';
  static const String entertainmentOther = 'entertainment-other';

  // 其他
  static const String other = 'other-other';
}

/// 类目映射数据（ID -> 显示名称）
final Map<String, CategoryMapping> categoryMappings = {
  // 固定支出
  CategoryIds.housingLoan: const CategoryMapping(
    id: CategoryIds.housingLoan,
    primaryName: '固定支出',
    subName: '房贷',
    icon: Icons.account_balance,
  ),
  CategoryIds.propertyFee: const CategoryMapping(
    id: CategoryIds.propertyFee,
    primaryName: '固定支出',
    subName: '物业费',
    icon: Icons.account_balance,
  ),
  CategoryIds.parkingFee: const CategoryMapping(
    id: CategoryIds.parkingFee,
    primaryName: '固定支出',
    subName: '车位费',
    icon: Icons.account_balance,
  ),
  CategoryIds.carInsurance: const CategoryMapping(
    id: CategoryIds.carInsurance,
    primaryName: '固定支出',
    subName: '车险费',
    icon: Icons.account_balance,
  ),
  CategoryIds.commercialInsurance: const CategoryMapping(
    id: CategoryIds.commercialInsurance,
    primaryName: '固定支出',
    subName: '商业保险',
    icon: Icons.account_balance,
  ),
  CategoryIds.fixedOther: const CategoryMapping(
    id: CategoryIds.fixedOther,
    primaryName: '固定支出',
    subName: '其他',
    icon: Icons.account_balance,
  ),

  // 生活缴费
  CategoryIds.waterBill: const CategoryMapping(
    id: CategoryIds.waterBill,
    primaryName: '生活缴费',
    subName: '水费',
    icon: Icons.electrical_services,
  ),
  CategoryIds.electricityBill: const CategoryMapping(
    id: CategoryIds.electricityBill,
    primaryName: '生活缴费',
    subName: '电费',
    icon: Icons.electrical_services,
  ),
  CategoryIds.gasBill: const CategoryMapping(
    id: CategoryIds.gasBill,
    primaryName: '生活缴费',
    subName: '燃气费',
    icon: Icons.electrical_services,
  ),
  CategoryIds.phoneBill: const CategoryMapping(
    id: CategoryIds.phoneBill,
    primaryName: '生活缴费',
    subName: '话费',
    icon: Icons.electrical_services,
  ),

  // 餐饮开销
  CategoryIds.dailyMeals: const CategoryMapping(
    id: CategoryIds.dailyMeals,
    primaryName: '餐饮开销',
    subName: '三餐吃喝',
    icon: Icons.restaurant,
  ),
  CategoryIds.groceries: const CategoryMapping(
    id: CategoryIds.groceries,
    primaryName: '餐饮开销',
    subName: '买菜',
    icon: Icons.restaurant,
  ),
  CategoryIds.snacks: const CategoryMapping(
    id: CategoryIds.snacks,
    primaryName: '餐饮开销',
    subName: '水果零食',
    icon: Icons.restaurant,
  ),
  CategoryIds.takeout: const CategoryMapping(
    id: CategoryIds.takeout,
    primaryName: '餐饮开销',
    subName: '外卖',
    icon: Icons.restaurant,
  ),
  CategoryIds.diningOut: const CategoryMapping(
    id: CategoryIds.diningOut,
    primaryName: '餐饮开销',
    subName: '外出吃饭',
    icon: Icons.restaurant,
  ),
  CategoryIds.foodOther: const CategoryMapping(
    id: CategoryIds.foodOther,
    primaryName: '餐饮开销',
    subName: '其他',
    icon: Icons.restaurant,
  ),

  // 交通
  CategoryIds.carMaintenance: const CategoryMapping(
    id: CategoryIds.carMaintenance,
    primaryName: '交通',
    subName: '保养维修',
    icon: Icons.directions_car,
  ),
  CategoryIds.fuel: const CategoryMapping(
    id: CategoryIds.fuel,
    primaryName: '交通',
    subName: '加油',
    icon: Icons.directions_car,
  ),
  CategoryIds.transportOther: const CategoryMapping(
    id: CategoryIds.transportOther,
    primaryName: '交通',
    subName: '其他',
    icon: Icons.directions_car,
  ),

  // 家居用品
  CategoryIds.paperProducts: const CategoryMapping(
    id: CategoryIds.paperProducts,
    primaryName: '家居用品',
    subName: '纸品类',
    icon: Icons.home,
  ),
  CategoryIds.personalCare: const CategoryMapping(
    id: CategoryIds.personalCare,
    primaryName: '家居用品',
    subName: '洗护类',
    icon: Icons.home,
  ),
  CategoryIds.skincare: const CategoryMapping(
    id: CategoryIds.skincare,
    primaryName: '家居用品',
    subName: '护肤类',
    icon: Icons.home,
  ),
  CategoryIds.cleaning: const CategoryMapping(
    id: CategoryIds.cleaning,
    primaryName: '家居用品',
    subName: '清洁类',
    icon: Icons.home,
  ),
  CategoryIds.consumables: const CategoryMapping(
    id: CategoryIds.consumables,
    primaryName: '家居用品',
    subName: '易耗品',
    icon: Icons.home,
  ),
  CategoryIds.medicine: const CategoryMapping(
    id: CategoryIds.medicine,
    primaryName: '家居用品',
    subName: '药品类',
    icon: Icons.home,
  ),
  CategoryIds.homeOther: const CategoryMapping(
    id: CategoryIds.homeOther,
    primaryName: '家居用品',
    subName: '其他',
    icon: Icons.home,
  ),

  // 大件用品
  CategoryIds.furniture: const CategoryMapping(
    id: CategoryIds.furniture,
    primaryName: '大件用品',
    subName: '家具',
    icon: Icons.weekend,
  ),
  CategoryIds.appliance: const CategoryMapping(
    id: CategoryIds.appliance,
    primaryName: '大件用品',
    subName: '家电',
    icon: Icons.weekend,
  ),

  // 子女教育
  CategoryIds.babyFood: const CategoryMapping(
    id: CategoryIds.babyFood,
    primaryName: '子女教育',
    subName: '奶粉辅食',
    icon: Icons.child_care,
  ),
  CategoryIds.diapers: const CategoryMapping(
    id: CategoryIds.diapers,
    primaryName: '子女教育',
    subName: '尿不湿',
    icon: Icons.child_care,
  ),
  CategoryIds.toys: const CategoryMapping(
    id: CategoryIds.toys,
    primaryName: '子女教育',
    subName: '玩具',
    icon: Icons.child_care,
  ),
  CategoryIds.childClothes: const CategoryMapping(
    id: CategoryIds.childClothes,
    primaryName: '子女教育',
    subName: '服装鞋袜',
    icon: Icons.child_care,
  ),
  CategoryIds.tuition: const CategoryMapping(
    id: CategoryIds.tuition,
    primaryName: '子女教育',
    subName: '学费',
    icon: Icons.child_care,
  ),
  CategoryIds.interestClass: const CategoryMapping(
    id: CategoryIds.interestClass,
    primaryName: '子女教育',
    subName: '兴趣班',
    icon: Icons.child_care,
  ),
  CategoryIds.childOther: const CategoryMapping(
    id: CategoryIds.childOther,
    primaryName: '子女教育',
    subName: '其他',
    icon: Icons.child_care,
  ),

  // 人情往来
  CategoryIds.weddings: const CategoryMapping(
    id: CategoryIds.weddings,
    primaryName: '人情往来',
    subName: '婚丧嫁娶',
    icon: Icons.people,
  ),
  CategoryIds.gifts: const CategoryMapping(
    id: CategoryIds.gifts,
    primaryName: '人情往来',
    subName: '礼尚往来',
    icon: Icons.people,
  ),
  CategoryIds.socialOther: const CategoryMapping(
    id: CategoryIds.socialOther,
    primaryName: '人情往来',
    subName: '其他',
    icon: Icons.people,
  ),

  // 旅游娱乐
  CategoryIds.travel: const CategoryMapping(
    id: CategoryIds.travel,
    primaryName: '旅游娱乐',
    subName: '旅游',
    icon: Icons.flight,
  ),
  CategoryIds.entertainment: const CategoryMapping(
    id: CategoryIds.entertainment,
    primaryName: '旅游娱乐',
    subName: '娱乐',
    icon: Icons.flight,
  ),
  CategoryIds.entertainmentOther: const CategoryMapping(
    id: CategoryIds.entertainmentOther,
    primaryName: '旅游娱乐',
    subName: '其他',
    icon: Icons.flight,
  ),

  // 其他
  CategoryIds.other: const CategoryMapping(
    id: CategoryIds.other,
    primaryName: '其他',
    subName: '其他',
    icon: Icons.more_horiz,
  ),
};

/// 向后兼容的旧名称映射（用于读取旧数据）
/// 键: 旧格式 "一级-二级" 或 "二级"
/// 值: 新的 category ID
final Map<String, String> legacyCategoryMapping = {
  // 固定支出
  '固定支出-房贷': CategoryIds.housingLoan,
  '固定支出-物业费': CategoryIds.propertyFee,
  '固定支出-车位费': CategoryIds.parkingFee,
  '固定支出-车险费': CategoryIds.carInsurance,
  '固定支出-商业保险': CategoryIds.commercialInsurance,
  '固定支出-其他': CategoryIds.fixedOther,
  '房贷': CategoryIds.housingLoan,
  '物业费': CategoryIds.propertyFee,
  '车位费': CategoryIds.parkingFee,
  '车险费': CategoryIds.carInsurance,
  '商业保险': CategoryIds.commercialInsurance,

  // 生活缴费
  '生活缴费-水费': CategoryIds.waterBill,
  '生活缴费-电费': CategoryIds.electricityBill,
  '生活缴费-燃气费': CategoryIds.gasBill,
  '生活缴费-话费': CategoryIds.phoneBill,
  '水费': CategoryIds.waterBill,
  '电费': CategoryIds.electricityBill,
  '燃气费': CategoryIds.gasBill,
  '话费': CategoryIds.phoneBill,

  // 餐饮开销
  '餐饮开销-三餐吃喝': CategoryIds.dailyMeals,
  '餐饮开销-买菜': CategoryIds.groceries,
  '餐饮开销-水果零食': CategoryIds.snacks,
  '餐饮开销-外卖': CategoryIds.takeout,
  '餐饮开销-外出吃饭': CategoryIds.diningOut,
  '餐饮开销-其他': CategoryIds.foodOther,
  '三餐吃喝': CategoryIds.dailyMeals,
  '买菜': CategoryIds.groceries,
  '水果零食': CategoryIds.snacks,
  '外卖': CategoryIds.takeout,
  '外出吃饭': CategoryIds.diningOut,

  // 交通
  '交通-保养维修': CategoryIds.carMaintenance,
  '交通-加油': CategoryIds.fuel,
  '交通-其他': CategoryIds.transportOther,
  '保养维修': CategoryIds.carMaintenance,
  '加油': CategoryIds.fuel,

  // 家居用品
  '家居用品-纸品类': CategoryIds.paperProducts,
  '家居用品-洗护类': CategoryIds.personalCare,
  '家居用品-护肤类': CategoryIds.skincare,
  '家居用品-清洁类': CategoryIds.cleaning,
  '家居用品-易耗品': CategoryIds.consumables,
  '家居用品-药品类': CategoryIds.medicine,
  '家居用品-其他': CategoryIds.homeOther,
  '纸品类': CategoryIds.paperProducts,
  '洗护类': CategoryIds.personalCare,
  '护肤类': CategoryIds.skincare,
  '清洁类': CategoryIds.cleaning,
  '易耗品': CategoryIds.consumables,
  '药品类': CategoryIds.medicine,

  // 大件用品
  '大件用品-家具': CategoryIds.furniture,
  '大件用品-家电': CategoryIds.appliance,
  '家具': CategoryIds.furniture,
  '家电': CategoryIds.appliance,

  // 子女教育
  '子女教育-奶粉辅食': CategoryIds.babyFood,
  '子女教育-尿不湿': CategoryIds.diapers,
  '子女教育-玩具': CategoryIds.toys,
  '子女教育-服装鞋袜': CategoryIds.childClothes,
  '子女教育-学费': CategoryIds.tuition,
  '子女教育-兴趣班': CategoryIds.interestClass,
  '子女教育-其他': CategoryIds.childOther,
  '奶粉辅食': CategoryIds.babyFood,
  '尿不湿': CategoryIds.diapers,
  '玩具': CategoryIds.toys,
  '服装鞋袜': CategoryIds.childClothes,
  '学费': CategoryIds.tuition,
  '兴趣班': CategoryIds.interestClass,

  // 人情往来
  '人情往来-婚丧嫁娶': CategoryIds.weddings,
  '人情往来-礼尚往来': CategoryIds.gifts,
  '人情往来-其他': CategoryIds.socialOther,
  '婚丧嫁娶': CategoryIds.weddings,
  '礼尚往来': CategoryIds.gifts,

  // 旅游娱乐
  '旅游娱乐-旅游': CategoryIds.travel,
  '旅游娱乐-娱乐': CategoryIds.entertainment,
  '旅游娱乐-其他': CategoryIds.entertainmentOther,
  '旅游': CategoryIds.travel,
  '娱乐': CategoryIds.entertainment,

  // 其他
  '其他-其他': CategoryIds.other,
  '其他': CategoryIds.other,
};

/// 类目映射数据类
class CategoryMapping {
  final String id;
  final String primaryName;
  final String subName;
  final IconData icon;

  const CategoryMapping({
    required this.id,
    required this.primaryName,
    required this.subName,
    required this.icon,
  });

  /// 获取完整分类名称（用于后端存储）
  String get storageName => '$primaryName-$subName';

  /// 获取显示名称
  String get displayName => subName;
}

/// 获取类目映射（通过 ID）
CategoryMapping? getCategoryMappingById(String id) {
  return categoryMappings[id];
}

/// 获取类目映射（通过旧名称，向后兼容）
CategoryMapping? getCategoryMappingByName(String name) {
  // 1. 先尝试直接匹配 ID
  if (categoryMappings.containsKey(name)) {
    return categoryMappings[name];
  }

  // 2. 尝试旧名称映射
  final id = legacyCategoryMapping[name];
  if (id != null) {
    return categoryMappings[id];
  }

  // 3. 尝试匹配二级分类名称
  for (final mapping in categoryMappings.values) {
    if (mapping.subName == name || mapping.storageName == name) {
      return mapping;
    }
  }

  return null;
}

/// 获取类目图标（通过 ID）
IconData getCategoryIconById(String categoryId) {
  final mapping = getCategoryMappingById(categoryId);
  return mapping?.icon ?? Icons.more_horiz;
}

/// 获取类目图标（向后兼容，通过名称）
IconData getCategoryIconCompat(String category) {
  final mapping = getCategoryMappingByName(category);
  return mapping?.icon ?? Icons.more_horiz;
}

/// 获取显示名称（通过 ID）
String getCategoryDisplayName(String categoryId) {
  final mapping = getCategoryMappingById(categoryId);
  return mapping?.displayName ?? categoryId;
}

/// 获取存储名称（用于发送给后端）
String getCategoryStorageName(String categoryId) {
  final mapping = getCategoryMappingById(categoryId);
  return mapping?.storageName ?? categoryId;
}

/// 将所有类目按一级分类分组
Map<String, List<CategoryMapping>> getGroupedCategories() {
  final groups = <String, List<CategoryMapping>>{};
  for (final mapping in categoryMappings.values) {
    groups.putIfAbsent(mapping.primaryName, () => []).add(mapping);
  }
  return groups;
}
