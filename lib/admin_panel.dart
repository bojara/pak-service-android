import 'package:flutter/material.dart';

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
                title: Text('پنل مدیریت پاک سرویس'),
                subtitle: Text('مدیریت بخش‌های مختلف برنامه'),
              ),
            ),
            const SizedBox(height: 16),

            _item(
              context,
              'مدیریت مدل‌ها و تصاویر',
              Icons.devices,
              () => _open(context, 'مدیریت محتوا'),
            ),
            _item(
              context,
              'مدیریت برندها',
              Icons.category,
              () => _message(context, 'بخش مدیریت برندها در حال آماده‌سازی است.'),
            ),
            _item(
              context,
              'دفترچه‌های راهنما',
              Icons.picture_as_pdf,
              () => _message(context, 'بخش مدیریت دفترچه‌ها در حال آماده‌سازی است.'),
            ),
            _item(
              context,
              'کدهای خطا',
              Icons.error_outline,
              () => _message(context, 'بخش مدیریت کدهای خطا در حال آماده‌سازی است.'),
            ),
            _item(
              context,
              'مدیریت آموزش‌ها',
              Icons.school,
              () => _open(context, 'مدیریت محتوا'),
            ),
            _item(
              context,
              'مدیریت مدیران و دسترسی‌ها',
              Icons.people,
              () => _message(context, 'مدیریت چندکاربره در مرحله بعد اضافه می‌شود.'),
            ),
            _item(
              context,
              'پشتیبان‌گیری',
              Icons.backup,
              () => _message(context, 'بخش پشتیبان‌گیری در حال آماده‌سازی است.'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback action,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(title),
        trailing: const Icon(Icons.arrow_back_ios, size: 16),
        onTap: action,
      ),
    );
  }

  void _open(BuildContext context, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminContentPage(),
      ),
    );
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
