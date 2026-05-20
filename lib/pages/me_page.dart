import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/auth_provider.dart';
import 'login_page.dart';

class MePage extends StatefulWidget {
  const MePage({super.key});

  @override
  State<MePage> createState() => _MePageState();
}

class _MePageState extends State<MePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _logout() {
    context.read<AuthProvider>().logout();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const LoginPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16.w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final username = context.watch<AuthProvider>().username ?? '用户';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(username),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  _buildAccountSection(),
                  SizedBox(height: 16.h),
                  _buildSettingsSection(),
                  SizedBox(height: 16.h),
                  _buildAboutSection(),
                  SizedBox(height: 24.h),
                  _buildLogoutButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String username) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(51),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withAlpha(102),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 40.w,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  username,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '记账小能手',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.white.withAlpha(204),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return _buildSection(
      title: '账户管理',
      children: [
        _buildMenuItem(
          icon: Icons.account_circle_outlined,
          title: '个人信息',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.lock_outline,
          title: '修改密码',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.notifications_outlined,
          title: '消息通知',
          onTap: () => _showSnackBar('功能开发中...'),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return _buildSection(
      title: '应用设置',
      children: [
        _buildMenuItem(
          icon: Icons.palette_outlined,
          title: '主题外观',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.currency_yen,
          title: '货币单位',
          subtitle: '人民币 (CNY)',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.backup_outlined,
          title: '数据备份',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.cleaning_services_outlined,
          title: '清理缓存',
          onTap: () => _showSnackBar('功能开发中...'),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSection(
      title: '关于',
      children: [
        _buildMenuItem(
          icon: Icons.help_outline,
          title: '帮助中心',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.feedback_outlined,
          title: '意见反馈',
          onTap: () => _showSnackBar('功能开发中...'),
        ),
        _buildMenuItem(
          icon: Icons.info_outline,
          title: '关于我们',
          subtitle: '版本 1.0.0',
          onTap: () => _showSnackBar('功能开发中...'),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 8.w),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primary,
                    size: 20.w,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                  size: 20.w,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.only(left: 64.w, right: 16.w),
            child: Divider(height: 1, color: AppColors.divider),
          ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout_rounded),
        label: const Text('退出登录'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.expense.withAlpha(20),
          foregroundColor: AppColors.expense,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }
}
