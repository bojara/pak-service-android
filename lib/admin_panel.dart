

import 'package:flutter/material.dart';

enum AdminRole {
  owner,
  contentManager,
  technicalManager,
  viewer,
}

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  static const Color primaryColor = Color(0xFF087F8C);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت پاک سرویس'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(Icons.admin_panel_settings),
                ),
                title: Text('پنل مدیریت'),
                subtitle: Text('مدیریت کامل محتوای پاک سرویس'),
              ),
            ),
            const SizedBox(height: 16),
            _section('مدیریت دستگاه‌ها', Icons.devices),
            _section('مدیریت برندها', Icons.category),
            _section('مدیریت مدل‌ها', Icons.inventory_2),
            _section('دفترچه‌های راهنما', Icons.picture_as_pdf),
            _section('کدهای خطا', Icons.error_outline),
            _section('آموزش‌ها', Icons.school),
            _section('تصاویر و فایل‌ها', Icons.perm_media),
            _section('مدیریت مدیران و دسترسی‌ها', Icons.people),
            _section('تنظیمات برنامه', Icons.settings),
            _section('پشتیبان‌گیری', Icons.backup),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(title),
        trailing: const Icon(Icons.arrow_back_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}
