
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:url_launcher/url_launcher.dart';
import 'admin_panel.dart';

void main() => runApp(const PakServiceApp());

const navy = Color(0xFF12304A);
const blue = Color(0xFF1677C8);
const pale = Color(0xFFF3F7FB);

class PakServiceApp extends StatelessWidget {
  const PakServiceApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'پاک سرویس',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: pale,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(backgroundColor: pale, foregroundColor: navy, elevation: 0),
    ),
    home: const HomePage(),
  );
}

class Appliance {
  final String title, subtitle;
  final IconData icon;
  const Appliance(this.title, this.subtitle, this.icon);
}
const appliances = [
  Appliance('ماشین لباسشویی', 'راهنما و کدهای خطا', Icons.local_laundry_service_rounded),
  Appliance('ماشین ظرفشویی', 'راهنما و کدهای خطا', Icons.kitchen_rounded),
  Appliance('یخچال و فریزر', 'راهنما و کدهای خطا', Icons.ac_unit_rounded),
  Appliance('کولر گازی', 'راهنما و کدهای خطا', Icons.air_rounded),
  Appliance('جاروبرقی', 'راهنما و کدهای خطا', Icons.cleaning_services_rounded),
  Appliance('مایکروویو', 'راهنما و کدهای خطا', Icons.microwave_rounded),
];
const brands = ['ال‌جی', 'سامسونگ', 'بوش', 'اسنوا', 'پاکشوما', 'دوو'];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  final search = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      const ErrorSearchPage(),
      const GuidePage(),
      const AboutPage(),
      const ManualsPage(),
    ];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(
        title: Row(children: const [
          CircleAvatar(backgroundColor: navy, child: Icon(Icons.home_repair_service_rounded, color: Colors.white)),
          SizedBox(width: 10), Text('پاک سرویس', style: TextStyle(fontWeight: FontWeight.w900))
        ]),
        actions: [
          IconButton(onPressed: () => setState(() => tab = 1), icon: const Icon(Icons.search_rounded)),
          IconButton(tooltip: 'پنل مدیریت', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminGatePage())), icon: const Icon(Icons.admin_panel_settings_outlined)),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.error_outline), selectedIcon: Icon(Icons.error), label: 'کد خطا'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'آموزش'),
          NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info), label: 'درباره ما'),
        NavigationDestination(icon: Icon(Icons.menu_book), selectedIcon: Icon(Icons.menu_book_rounded), label: 'دفترچه‌ها'),
        ],
      ),
    ));
  }
  Widget _home() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, blue]), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('راهنمای هوشمند لوازم خانگی', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('آموزش استفاده، شناخت دستگاه و عیب‌یابی', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        TextField(
          onSubmitted: (_) => setState(() => tab = 1),
          decoration: InputDecoration(
            hintText: 'جست‌وجوی کد خطا یا دستگاه...',
            filled: true, fillColor: Colors.white,
            prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        )
      ]),
    ),
    const SizedBox(height: 22),
    Card(color: Colors.white, child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0xFFE5F2FC), child: Icon(Icons.menu_book_rounded, color: blue)),
      title: const Text('کتابخانه دفترچه‌های راهنما', style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('جست‌وجوی دفترچه بر اساس برند و شماره مدل'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManualsLibraryPage())),
    )),
    const SizedBox(height: 14),
    const SectionTitle('دسته‌بندی دستگاه‌ها', action: 'همه دستگاه‌ها'),
    const SizedBox(height: 12),
    GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      itemCount: appliances.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.45),
      itemBuilder: (_, i) => InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppliancePage(appliance: appliances[i]))),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5EDF4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(appliances[i].icon, color: blue, size: 30),
            Text(appliances[i].title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
            Text('مشاهده راهنما', style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade400)),
          ]),
        ),
      ),
    ),
    const SizedBox(height: 22),
    const SectionTitle('برندهای پشتیبانی‌شده'),
    const SizedBox(height: 12),
    Wrap(spacing: 8, runSpacing: 8, children: brands.map((b) => Chip(
      avatar: const Icon(Icons.verified_outlined, size: 16, color: blue),
      label: Text(b), backgroundColor: Colors.white, side: BorderSide(color: Colors.blueGrey.shade100),
    )).toList()),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFE5F2FC), borderRadius: BorderRadius.circular(18)),
      child: const Row(children: [
        Icon(Icons.lightbulb_outline, color: blue, size: 30), SizedBox(width: 12),
        Expanded(child: Text('برای پیدا کردن راهنمای دقیق، برند و مدل کامل دستگاه را بررسی کنید.', style: TextStyle(color: navy, height: 1.5))),
      ]),
    )
  ]);
}

class SectionTitle extends StatelessWidget {
  final String title; final String? action;
  const SectionTitle(this.title, {super.key, this.action});
  @override Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: navy))),
    if (action != null) Text(action!, style: const TextStyle(color: blue, fontSize: 12))
  ]);
}

class AppliancePage extends StatelessWidget {
  final Appliance appliance;
  const AppliancePage({super.key, required this.appliance});
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: Text(appliance.title)),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(height: 150, decoration: BoxDecoration(color: const Color(0xFFDCECF8), borderRadius: BorderRadius.circular(20)), child: Icon(appliance.icon, size: 76, color: blue)),
      const SizedBox(height: 18),
      const SectionTitle('انتخاب برند'),
      const SizedBox(height: 10),
      ...brands.map((b) => Card(color: Colors.white, child: ListTile(
        leading: const CircleAvatar(backgroundColor: pale, child: Icon(Icons.business, color: blue)),
        title: Text(b, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('مشاهده راهنما و مدل‌ها'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BrandPage(appliance: appliance, brand: b))),
      )))
    ]),
  ));
}

class BrandPage extends StatefulWidget {
  final Appliance appliance; final String brand;
  const BrandPage({super.key, required this.appliance, required this.brand});
  @override State<BrandPage> createState() => _BrandPageState();
}
class _BrandPageState extends State<BrandPage> {
  List<Map<String,String>> products = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList('admin_products') ?? [];
    final items = <Map<String,String>>[];
    for (final x in raw) { try { items.add(Map<String,String>.from(jsonDecode(x))); } catch (_) {} }
    if (mounted) setState(() => products = items.where((e) => e['brand'] == widget.brand && e['device'] == widget.appliance.title).toList());
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: Text('${widget.brand} | ${widget.appliance.title}')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('مدل‌های ثبت‌شده و راهنماهای مرتبط را مشاهده کنید.', style: TextStyle(color: navy, fontSize: 15)),
      const SizedBox(height: 16),
      if (products.isEmpty) const Card(color: Colors.white, child: Padding(padding: EdgeInsets.all(16), child: Text('هنوز مدلی برای این برند و دستگاه ثبت نشده است.'))),
      ...products.map((e) => Card(color: Colors.white, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if ((e['imagePath'] ?? '').isNotEmpty && File(e['imagePath']!).existsSync()) ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: Image.file(File(e['imagePath']!), width: double.infinity, height: 170, fit: BoxFit.cover)),
        ListTile(title: Text(e['model'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(e['description'] ?? '')),
      ]))),
      _ActionTile(
  icon: Icons.picture_as_pdf_outlined,
  title: 'دفترچه‌های راهنما',
  subtitle: 'جست‌وجو و مشاهده دفترچه‌های مرتبط با مدل',
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ManualsLibraryPage(),
    ),
  ),
),
      const SizedBox(height: 10),
      _ActionTile(icon: Icons.menu_book_outlined, title: 'راهنمای استفاده', subtitle: 'آموزش نصب، استفاده و نگهداری', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidePage()))),
      _ActionTile(icon: Icons.error_outline, title: 'کدهای خطا', subtitle: 'جست‌وجوی خطاهای مرتبط با برند و دستگاه', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ErrorSearchPage()))),
    ]),
  ));
}

void _message(BuildContext context, String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

class _ActionTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override Widget build(BuildContext context) => Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 12), child: ListTile(
    contentPadding: const EdgeInsets.all(14), leading: CircleAvatar(backgroundColor: const Color(0xFFE5F2FC), child: Icon(icon, color: blue)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_left), onTap: onTap,
  ));
}

class ErrorSearchPage extends StatefulWidget {
  const ErrorSearchPage({super.key});
  @override State<ErrorSearchPage> createState() => _ErrorSearchPageState();
}
class _ErrorSearchPageState extends State<ErrorSearchPage> {
  final code = TextEditingController(); String brand = brands.first; String category = appliances.first.title;
  List<Map<String, String>> adminEntries = [];
  @override void initState() { super.initState(); _loadAdminEntries(); }
  Future<void> _loadAdminEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('admin_error_entries') ?? [];
    final loaded = <Map<String, String>>[];
    for (final item in raw) { try { loaded.add(Map<String, String>.from(jsonDecode(item))); } catch (_) {} }
    if (mounted) setState(() => adminEntries = loaded);
  }
  final samples = const [
    ('5E', 'سامسونگ', 'ماشین لباسشویی', 'در برخی مدل‌ها به مشکل تخلیه آب مربوط است.', 'فیلتر و مسیر تخلیه را طبق دفترچه همان مدل بررسی کنید.'),
    ('OE', 'ال‌جی', 'ماشین لباسشویی', 'در برخی مدل‌ها نشان‌دهنده اختلال تخلیه آب است.', 'شلنگ تخلیه و فیلتر را بررسی کنید؛ در صورت تداوم، از تعمیرکار کمک بگیرید.'),
    ('E:15', 'بوش', 'ماشین ظرفشویی', 'در برخی مدل‌ها با فعال شدن سامانه محافظت در برابر نشتی مرتبط است.', 'دستگاه را خاموش کنید و در صورت مشاهده آب یا نشتی، شیر آب را ببندید و با تعمیرکار تماس بگیرید.'),
  ];
  @override Widget build(BuildContext context) {
    final q = code.text.trim().toUpperCase();
    final all = [
      ...samples,
      ...adminEntries.map((e) => (e['code'] ?? '', e['brand'] ?? '', e['device'] ?? '', e['meaning'] ?? '', e['action'] ?? '')),
    ];
    final found = all.where((e) => e.$1.toUpperCase() == q && (brand == e.$2 || brand == 'همه برندها') && (category == e.$3 || category == 'همه دستگاه‌ها')).toList();
    return Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('جست‌وجوی کد خطا', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 8),
      const Text('کد نمایش‌داده‌شده روی صفحه دستگاه را وارد کنید.', style: TextStyle(color: Colors.blueGrey)),
      const SizedBox(height: 18),
      TextField(controller: code, textCapitalization: TextCapitalization.characters, onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: 'مثلاً OE یا 5E', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: brand, decoration: const InputDecoration(labelText: 'برند', filled: true, fillColor: Colors.white), items: ['همه برندها', ...brands].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => brand = v!)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'نوع دستگاه', filled: true, fillColor: Colors.white), items: ['همه دستگاه‌ها', ...appliances.map((e) => e.title)].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => category = v!)),
      const SizedBox(height: 18),
      if (q.isNotEmpty && found.isNotEmpty) ...found.map((e) => Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('کد ${e.$1} — ${e.$2}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8), const Text('معنی احتمالی خطا', style: TextStyle(fontWeight: FontWeight.bold)), Text(e.$4),
        const SizedBox(height: 8), const Text('اقدام پیشنهادی', style: TextStyle(fontWeight: FontWeight.bold)), Text(e.$5),
        const SizedBox(height: 8), const Text('توجه: معنی کدها ممکن است با مدل و سال ساخت متفاوت باشد. پیش از اقدام، دفترچه همان مدل را بررسی کنید.', style: TextStyle(color: Colors.deepOrange, fontSize: 12)),
      ])))),
      if (q.isNotEmpty && found.isEmpty) const Card(color: Colors.white, child: Padding(padding: EdgeInsets.all(16), child: Text('برای این کد در اطلاعات نمونه نتیجه‌ای پیدا نشد. برند، مدل و کد را دوباره بررسی کنید.'))),
      if (q.isEmpty) const Card(color: Colors.white, child: Padding(padding: EdgeInsets.all(16), child: Text('برای شروع، کد خطا را وارد کنید. اطلاعات فعلی نمونه اولیه است و باید با داده‌های مستند هر مدل تکمیل شود.'))),
    ]));
  }
}

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});
  @override State<GuidePage> createState() => _GuidePageState();
}
class _GuidePageState extends State<GuidePage> {
  List<Map<String,String>> guides = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList('admin_guides') ?? [];
    final items = <Map<String,String>>[];
    for (final x in raw) { try { items.add(Map<String,String>.from(jsonDecode(x))); } catch (_) {} }
    if (mounted) setState(() => guides = items);
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('آموزش و راهنمای استفاده', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 12),
    if (guides.isEmpty) const Card(color: Colors.white, child: Padding(padding: EdgeInsets.all(16), child: Text('هنوز آموزشی ثبت نشده است.'))),
    ...guides.map((g) => Card(color: Colors.white, child: ExpansionTile(title: Text(g['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${g['brand'] ?? 'همه برندها'} • ${g['device'] ?? 'همه دستگاه‌ها'}'), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Align(alignment: Alignment.centerRight, child: Text(g['body'] ?? '', style: const TextStyle(height: 1.8))))]))),
    const SizedBox(height: 12),
    const Text('نکته ایمنی: قبل از تمیزکاری یا بررسی دستگاه، آن را طبق دفترچه از برق جدا کنید. تعمیرات برقی، گاز و قطعات داخلی باید توسط تعمیرکار مجاز انجام شود.', style: TextStyle(color: Colors.deepOrange, height: 1.7)),
  ]));
}


class ManualsPage extends StatefulWidget {
  const ManualsPage({super.key});
  @override State<ManualsPage> createState() => _ManualsPageState();
}
class _ManualsPageState extends State<ManualsPage> {
  final model = TextEditingController();
  String brand = 'همه برندها';
  String category = 'همه دستگاه‌ها';
  final List<Map<String,String>> sources = const [
    {'brand':'ال‌جی','category':'همه دستگاه‌ها','title':'جست‌وجوی دفترچه در پشتیبانی رسمی ال‌جی ایران','url':'https://www.lg.com/ir/support/product/','source':'official','note':'با واردکردن شماره مدل، دفترچه و مدارک همان دستگاه را ببینید.'},
    {'brand':'ال‌جی','category':'همه دستگاه‌ها','title':'کتابخانه دفترچه‌های ال‌جی','url':'https://www.lg.com/us/support/manuals-documents','source':'official','note':'در صورت نبودن فایل در سایت ایران، منطقه و مدل را بررسی کنید.'},
    {'brand':'سامسونگ','category':'همه دستگاه‌ها','title':'راهنما و دانلود سامسونگ ایران','url':'https://www.samsung.com/iran/support/user-manuals-and-guide/','source':'official','note':'کد کامل مدل را وارد کنید؛ فایل‌های فارسی/انگلیسی در صورت موجودبودن نمایش داده می‌شوند.'},
    {'brand':'بوش','category':'همه دستگاه‌ها','title':'جست‌وجوی رسمی دفترچه بوش','url':'https://www.bosch-home.com/ww/en/find-manuals','source':'official','note':'برای دریافت سند دقیق، شماره مدل E‑Nr روی پلاک دستگاه لازم است.'},
    {'brand':'بوش','category':'همه دستگاه‌ها','title':'راهنما و پشتیبانی مالک بوش','url':'https://www.bosch-home.com/us/owner-support/owner-manuals','source':'official','note':'دفترچه، مشخصات و اسناد نصب را بر اساس E‑Nr جست‌وجو کنید.'},
    {'brand':'اسنوا','category':'همه دستگاه‌ها','title':'وب‌سایت رسمی اسنوا و خدمات','url':'https://snowa.ir/','source':'official','note':'درگاه خدمات و پرسش‌های متداول؛ دفترچه مستقیم برای همه مدل‌ها در این بررسی تأیید نشده است.'},
    {'brand':'پاکشوما','category':'ماشین لباسشویی','title':'مجموعه دفترچه‌های پاکشوما (منبع غیررسمی)','url':'https://kermantamir.ir/brands/pakshoma/','source':'third','note':'برخی سری‌ها و مدل‌های لباسشویی؛ قبل از استفاده، مدل و اصالت فایل را بررسی کنید.'},
    {'brand':'دوو','category':'همه دستگاه‌ها','title':'وب‌سایت رسمی دوو ایران','url':'https://daewoo.ir/','source':'official','note':'درگاه رسمی برند؛ برای دفترچه دقیق مدل از بخش خدمات استعلام بگیرید.'},
    {'brand':'دوو','category':'ماشین لباسشویی','title':'مجموعه دفترچه‌های دوو (منبع غیررسمی)','url':'https://kermantamir.ir/brands/daewoo/','source':'third','note':'برخی راهنماهای لباسشویی را فهرست کرده؛ فایل را با کد مدل تطبیق دهید.'},
  ];
  final categories = const ['همه دستگاه‌ها','ماشین لباسشویی','ماشین ظرفشویی','یخچال و فریزر','کولر گازی','جاروبرقی','مایکروویو'];
  Future<void> _open(String value) async {
    final uri = Uri.parse(value);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بازکردن پیوند ممکن نشد. اتصال اینترنت را بررسی کنید.')));
    }
  }
  @override Widget build(BuildContext context) {
    final q = model.text.trim().toLowerCase();
    final filtered = sources.where((s) =>
      (brand == 'همه برندها' || s['brand'] == brand) &&
      (category == 'همه دستگاه‌ها' || s['category'] == 'همه دستگاه‌ها' || s['category'] == category) &&
      (q.isEmpty || '${s['title']} ${s['note']} ${s['brand']}'.toLowerCase().contains(q))
    ).toList();
    return Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('کتابخانه دفترچه‌های راهنما', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 8),
      const Text('دفترچه‌ها به شماره مدل وابسته‌اند. مدل دقیق روی برچسب مشخصات دستگاه درج شده است.', style: TextStyle(height: 1.7)),
      const SizedBox(height: 12),
      TextField(controller: model, onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'جست‌وجوی برند یا عنوان راهنما', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: brand, decoration: const InputDecoration(labelText: 'برند', border: OutlineInputBorder()), items: ['همه برندها', ...brands].map((x) => DropdownMenuItem(value:x, child:Text(x))).toList(), onChanged:(v)=>setState(()=>brand=v ?? 'همه برندها')),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'نوع دستگاه', border: OutlineInputBorder()), items: categories.map((x) => DropdownMenuItem(value:x, child:Text(x))).toList(), onChanged:(v)=>setState(()=>category=v ?? 'همه دستگاه‌ها')),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE5F2FC), borderRadius: BorderRadius.circular(14)), child: const Text('راهنمای ایمن: فقط دفترچه‌ای را برای عیب‌یابی به‌کار ببرید که شماره مدل و منطقه عرضه آن با دستگاه شما مطابقت داشته باشد. فایل‌های سایت‌های دیگر با برچسب «غیررسمی» مشخص شده‌اند.', style: TextStyle(height:1.6, color:navy))),
      const SizedBox(height: 12),
      Text('${filtered.length} منبع راهنما', style: const TextStyle(fontWeight: FontWeight.bold)),
      ...filtered.map((s) => Card(color: Colors.white, child: ListTile(
        leading: Icon(s['source']=='official' ? Icons.verified_outlined : Icons.link, color:s['source']=='official' ? Colors.green : Colors.blueGrey),
        title: Text(s['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${s['brand']} • ${s['note']}', style: const TextStyle(height:1.5)),
        isThreeLine: true, trailing: const Icon(Icons.open_in_new), onTap: () => _open(s['url']!),
      ))),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('موردی پیدا نشد. فیلترها را تغییر دهید.')),
      const SizedBox(height: 24),
    ]));
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(20), children: const [
    Icon(Icons.home_repair_service_rounded, size: 72, color: blue),
    SizedBox(height: 16),
    Text('پاک سرویس', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: navy)),
    SizedBox(height: 10),
    Text('مرجع راهنمای استفاده و عیب‌یابی لوازم خانگی؛ شامل معرفی دستگاه‌ها، تصاویر محصولات، آموزش‌ها و کدهای خطا.', textAlign: TextAlign.center, style: TextStyle(height: 1.8)),
    SizedBox(height: 20),
    Text('این نسخه، نمونه اولیه رابط کاربری است. برای انتشار عمومی باید بانک اطلاعاتی معتبر، تصاویر مجاز، محتوای دقیق هر مدل و پنل مدیریت به آن متصل شود.', style: TextStyle(color: Colors.blueGrey, height: 1.7)),
  ]));
}


// پنل مدیریت محلی: رمز و محتوا فقط روی همین دستگاه ذخیره می‌شوند.
String _hashPassword(String value) => sha256.convert(utf8.encode('pak-service-local:$value')).toString();

class AdminGatePage extends StatefulWidget {
  const AdminGatePage({super.key});
  @override State<AdminGatePage> createState() => _AdminGatePageState();
}
class _AdminGatePageState extends State<AdminGatePage> {
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool loading = true, configured = false, obscure = true;
  String? error;
  @override void initState() { super.initState(); _check(); }
  Future<void> _check() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { configured = p.containsKey('admin_password_hash'); loading = false; });
  }
  Future<void> _submit() async {
    final value = password.text;
    if (value.trim().length < 8) { setState(() => error = 'رمز باید حداقل ۸ کاراکتر باشد.'); return; }
    final p = await SharedPreferences.getInstance();
    if (!configured) {
      if (value != confirm.text) { setState(() => error = 'تکرار رمز با رمز اصلی یکسان نیست.'); return; }
      await p.setString('admin_password_hash', _hashPassword(value));
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminPanelPage()));
    } else {
      if (p.getString('admin_password_hash') != _hashPassword(value)) { setState(() => error = 'رمز عبور اشتباه است.'); return; }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminPanelPage()));
    }
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('ورود مدیر')),
    body: loading ? const Center(child: CircularProgressIndicator()) : Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.lock_person_rounded, size: 58, color: blue),
      const SizedBox(height: 12),
      Text(configured ? 'ورود به پنل مدیریت' : 'ساخت رمز مدیر', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 8),
      Text(configured ? 'فقط با رمز مدیر می‌توانید وارد شوید.' : 'برای اولین ورود، یک رمز اختصاصی حداقل ۸ کاراکتری بسازید.', textAlign: TextAlign.center),
      const SizedBox(height: 18),
      TextField(controller: password, obscureText: obscure, decoration: InputDecoration(labelText: 'رمز عبور', suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => obscure = !obscure)))),
      if (!configured) TextField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: 'تکرار رمز عبور')),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 18),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: _submit, child: Text(configured ? 'ورود' : 'ثبت رمز و ورود'))),
      const SizedBox(height: 8),
      const Text('این قفل محلی است و برای همگام‌سازی یا امنیت سروری طراحی نشده.', style: TextStyle(fontSize: 11, color: Colors.blueGrey), textAlign: TextAlign.center),
    ]))))),
  )));
}

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});
  @override State<AdminPanelPage> createState() => _AdminPanelPageState();
}
class _AdminPanelPageState extends State<AdminPanelPage> {
  List<Map<String, String>> entries = [];
  bool loading = true;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList('admin_error_entries') ?? [];
    final decoded = <Map<String,String>>[];
    for (final item in raw) {
      try { decoded.add(Map<String,String>.from(jsonDecode(item))); } catch (_) {}
    }
    if (mounted) setState(() { entries = decoded; loading = false; });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('admin_error_entries', entries.map(jsonEncode).toList());
  }
  Future<void> _edit([Map<String,String>? old, int? index]) async {
    final code = TextEditingController(text: old?['code'] ?? '');
    final brand = TextEditingController(text: old?['brand'] ?? '');
    final device = TextEditingController(text: old?['device'] ?? '');
    final meaning = TextEditingController(text: old?['meaning'] ?? '');
    final action = TextEditingController(text: old?['action'] ?? '');
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
      title: Text(old == null ? 'افزودن کد خطا' : 'ویرایش کد خطا'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: code, decoration: const InputDecoration(labelText: 'کد خطا'), validator: (v) => v!.trim().isEmpty ? 'ضروری است' : null),
        TextFormField(controller: brand, decoration: const InputDecoration(labelText: 'برند'), validator: (v) => v!.trim().isEmpty ? 'ضروری است' : null),
        TextFormField(controller: device, decoration: const InputDecoration(labelText: 'نوع دستگاه'), validator: (v) => v!.trim().isEmpty ? 'ضروری است' : null),
        TextFormField(controller: meaning, decoration: const InputDecoration(labelText: 'معنی خطا'), maxLines: 2, validator: (v) => v!.trim().isEmpty ? 'ضروری است' : null),
        TextFormField(controller: action, decoration: const InputDecoration(labelText: 'اقدام پیشنهادی'), maxLines: 3, validator: (v) => v!.trim().isEmpty ? 'ضروری است' : null),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')), FilledButton(onPressed: () { if (key.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('ذخیره'))],
    )));
    if (ok == true) {
      final item = {'code':code.text.trim().toUpperCase(), 'brand':brand.text.trim(), 'device':device.text.trim(), 'meaning':meaning.text.trim(), 'action':action.text.trim()};
      setState(() { if (index == null) { entries.add(item); } else { entries[index] = item; } });
      await _save();
    }
  }
  Future<void> _delete(int i) async {
    setState(() => entries.removeAt(i)); await _save();
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('پنل مدیریت پاک سرویس'), actions: [IconButton(tooltip: 'مدیریت آموزش و مدل‌ها', icon: const Icon(Icons.library_add), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminContentPage()))), IconButton(tooltip: 'تغییر رمز مدیر', icon: const Icon(Icons.password), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangeAdminPasswordPage())))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('افزودن کد خطا')),
    body: loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE5F2FC), borderRadius: BorderRadius.circular(16)), child: const Text('مدیریت محتوای اختصاصی مدیر\nاطلاعاتی که اینجا ثبت می‌کنید روی همین دستگاه ذخیره می‌شود.', style: TextStyle(color: navy, height: 1.7))),
      const SizedBox(height: 16),
      const SectionTitle('کدهای خطای ثبت‌شده'),
      if (entries.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('هنوز کدی اضافه نکرده‌اید. برای شروع روی «افزودن کد خطا» بزنید.')),
      ...List.generate(entries.length, (i) {
        final e = entries[i];
        return Card(color: Colors.white, child: ListTile(
          title: Text('${e['code']} — ${e['brand']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${e['device']}\n${e['meaning']}', maxLines: 3, overflow: TextOverflow.ellipsis),
          isThreeLine: true,
          trailing: PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') _edit(e, i); if (v == 'delete') _delete(i); }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('ویرایش')), PopupMenuItem(value: 'delete', child: Text('حذف'))]),
        ));
      }),
      const SizedBox(height: 80),
    ]),
  ));
}


class ChangeAdminPasswordPage extends StatefulWidget {
  const ChangeAdminPasswordPage({super.key});
  @override State<ChangeAdminPasswordPage> createState() => _ChangeAdminPasswordPageState();
}
class _ChangeAdminPasswordPageState extends State<ChangeAdminPasswordPage> {
  final oldPass = TextEditingController(), newPass = TextEditingController(), repeat = TextEditingController();
  String? error;
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('admin_password_hash') != _hashPassword(oldPass.text)) { setState(() => error = 'رمز فعلی صحیح نیست.'); return; }
    if (newPass.text.trim().length < 8) { setState(() => error = 'رمز جدید باید حداقل ۸ کاراکتر باشد.'); return; }
    if (newPass.text != repeat.text) { setState(() => error = 'تکرار رمز جدید مطابقت ندارد.'); return; }
    await prefs.setString('admin_password_hash', _hashPassword(newPass.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رمز مدیر تغییر کرد.')));
    Navigator.pop(context);
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('تغییر رمز مدیر')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      TextField(controller: oldPass, obscureText: true, decoration: const InputDecoration(labelText: 'رمز فعلی')),
      TextField(controller: newPass, obscureText: true, decoration: const InputDecoration(labelText: 'رمز جدید (حداقل ۸ کاراکتر)')),
      TextField(controller: repeat, obscureText: true, decoration: const InputDecoration(labelText: 'تکرار رمز جدید')),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 18), FilledButton(onPressed: _save, child: const Text('ذخیره رمز جدید')),
    ]),
  ));
}


class AdminContentPage extends StatefulWidget {
  const AdminContentPage({super.key});
  @override State<AdminContentPage> createState() => _AdminContentPageState();
}
class _AdminContentPageState extends State<AdminContentPage> with SingleTickerProviderStateMixin {
  late TabController tabs;
  List<Map<String,String>> products = [], guides = [];
  bool loading = true;
  @override void initState() { super.initState(); tabs = TabController(length: 2, vsync: this); _load(); }
  @override void dispose() { tabs.dispose(); super.dispose(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    List<Map<String,String>> decode(String key) { final out=<Map<String,String>>[]; for(final x in p.getStringList(key) ?? <String>[]) { try { out.add(Map<String,String>.from(jsonDecode(x))); } catch (_) {} } return out; }
    if (mounted) setState(() { products=decode('admin_products'); guides=decode('admin_guides'); loading=false; });
  }
  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('admin_products', products.map(jsonEncode).toList());
    await p.setStringList('admin_guides', guides.map(jsonEncode).toList());
  }
  Future<void> _product([Map<String,String>? old, int? index]) async {
    final model=TextEditingController(text:old?['model']??''), desc=TextEditingController(text:old?['description']??'');
    String b=old?['brand']??brands.first, d=old?['device']??appliances.first.title, imagePath=old?['imagePath']??'';
    final picker=ImagePicker();
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>Directionality(textDirection:TextDirection.rtl,child:AlertDialog(
      title:Text(old==null?'افزودن مدل دستگاه':'ویرایش مدل دستگاه'),
      content:SizedBox(width:440,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:b,decoration:const InputDecoration(labelText:'برند'),items:brands.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setD(()=>b=v!)),
        DropdownButtonFormField<String>(value:d,decoration:const InputDecoration(labelText:'نوع دستگاه'),items:appliances.map((x)=>DropdownMenuItem(value:x.title,child:Text(x.title))).toList(),onChanged:(v)=>setD(()=>d=v!)),
        TextField(controller:model,decoration:const InputDecoration(labelText:'شماره/نام مدل')),
        TextField(controller:desc,maxLines:3,decoration:const InputDecoration(labelText:'معرفی و مشخصات کوتاه')),
        const SizedBox(height:10), OutlinedButton.icon(onPressed:() async { final x=await picker.pickImage(source:ImageSource.gallery,imageQuality:85,maxWidth:1600); if(x!=null) setD(()=>imagePath=x.path); },icon:const Icon(Icons.photo_library),label:Text(imagePath.isEmpty?'انتخاب تصویر از گالری':'تصویر انتخاب شده')),
        if(imagePath.isNotEmpty && File(imagePath).existsSync()) Padding(padding:const EdgeInsets.only(top:8),child:Image.file(File(imagePath),height:110,fit:BoxFit.cover)),
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))],
    ))));
    if(result==true && model.text.trim().isNotEmpty) {
      String savedPath=imagePath;
      if(imagePath.isNotEmpty && !imagePath.contains('/app_flutter/')) {
        try { final dir=await getApplicationDocumentsDirectory(); final ext=imagePath.contains('.')?imagePath.split('.').last:'jpg'; final file=await File(imagePath).copy('${dir.path}/pak_${DateTime.now().microsecondsSinceEpoch}.$ext'); savedPath=file.path; } catch (_) {}
      }
      final item={'brand':b,'device':d,'model':model.text.trim(),'description':desc.text.trim(),'imagePath':savedPath};
      setState(() { if (index == null) { products.add(item); } else { products[index] = item; } }); await _persist();
    }
  }
  Future<void> _guide([Map<String,String>? old,int? index]) async {
    final title=TextEditingController(text:old?['title']??''), body=TextEditingController(text:old?['body']??'');
    String b=old?['brand']??'همه برندها', d=old?['device']??'همه دستگاه‌ها';
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>Directionality(textDirection:TextDirection.rtl,child:AlertDialog(
      title:Text(old==null?'افزودن آموزش':'ویرایش آموزش'),content:SizedBox(width:440,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:b,decoration:const InputDecoration(labelText:'برند'),items:['همه برندها',...brands].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setD(()=>b=v!)),
        DropdownButtonFormField<String>(value:d,decoration:const InputDecoration(labelText:'نوع دستگاه'),items:['همه دستگاه‌ها',...appliances.map((x)=>x.title)].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setD(()=>d=v!)),
        TextField(controller:title,decoration:const InputDecoration(labelText:'عنوان آموزش')),
        TextField(controller:body,maxLines:8,decoration:const InputDecoration(labelText:'متن آموزش')),
      ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))],
    ))));
    if(ok==true && title.text.trim().isNotEmpty && body.text.trim().isNotEmpty) { final item={'title':title.text.trim(),'body':body.text.trim(),'brand':b,'device':d}; setState(() { if (index == null) { guides.add(item); } else { guides[index] = item; } }); await _persist(); }
  }
  Future<void> _remove(bool product,int i) async { setState(()=>product?products.removeAt(i):guides.removeAt(i)); await _persist(); }
  Widget _menu(bool product,int i,Map<String,String> item)=>PopupMenuButton<String>(onSelected:(v){if(v=='edit'){product?_product(item,i):_guide(item,i);}else if(v=='delete')_remove(product,i);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('ویرایش')),PopupMenuItem(value:'delete',child:Text('حذف'))]);
  @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(
    appBar:AppBar(title:const Text('مدیریت محتوا'),bottom:TabBar(controller:tabs,tabs:const [Tab(text:'مدل‌ها و تصاویر'),Tab(text:'آموزش‌ها') ])),
    body:loading?const Center(child:CircularProgressIndicator()):TabBarView(controller:tabs,children:[
      ListView(padding:const EdgeInsets.all(12),children:[if(products.isEmpty)const Padding(padding:EdgeInsets.all(18),child:Text('مدلی ثبت نشده است.')),...products.asMap().entries.map((x)=>Card(color:Colors.white,child:ListTile(leading:(x.value['imagePath']??'').isNotEmpty&&File(x.value['imagePath']!).existsSync()?Image.file(File(x.value['imagePath']!),width:54,height:54,fit:BoxFit.cover):const Icon(Icons.kitchen,color:blue),title:Text(x.value['model']??''),subtitle:Text('${x.value['brand']} • ${x.value['device']}'),trailing:_menu(true,x.key,x.value)))),Padding(padding:const EdgeInsets.all(12),child:FilledButton.icon(onPressed:()=>_product(),icon:const Icon(Icons.add),label:const Text('افزودن مدل و تصویر')))]),
      ListView(padding:const EdgeInsets.all(12),children:[if(guides.isEmpty)const Padding(padding:EdgeInsets.all(18),child:Text('آموزشی ثبت نشده است.')),...guides.asMap().entries.map((x)=>Card(color:Colors.white,child:ListTile(title:Text(x.value['title']??''),subtitle:Text('${x.value['brand']} • ${x.value['device']}'),trailing:_menu(false,x.key,x.value)))),Padding(padding:const EdgeInsets.all(12),child:FilledButton.icon(onPressed:()=>_guide(),icon:const Icon(Icons.add),label:const Text('افزودن آموزش')))]),
    ]),
  ));
}


class ManualsLibraryPage extends StatefulWidget {
  const ManualsLibraryPage({super.key});
  @override State<ManualsLibraryPage> createState() => _ManualsLibraryPageState();
}
class _ManualsLibraryPageState extends State<ManualsLibraryPage> {
  List<dynamic> brands = [];
  List<dynamic> examples = [];
  List<dynamic> dishwasherManuals = [];
  List<dynamic> dishwasherModels = [];
  final model = TextEditingController();
  String? loadError;
  @override void initState() { super.initState(); _load(); }
  String _normalise(String value) => value.toLowerCase().replaceAll(RegExp(r'[\s\-_/]+'), '').replaceAll('ي', 'ی').replaceAll('ك', 'ک');
  List<dynamic> get _filteredDishwasherModels {
    final query = _normalise(model.text.trim());
    if (query.isEmpty) return dishwasherModels;
    return dishwasherModels.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      final searchable = [item['brand'], item['model'], item['capacity'], item['color'], item['entry_kind']].whereType<Object>().join(' ');
      return _normalise(searchable).contains(query);
    }).toList();
  }
  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/manual_sources.json');
      final data = jsonDecode(raw) as Map<String,dynamic>;
      if (mounted) setState(() { brands = (data['brands'] ?? []) as List<dynamic>; examples = (data['model_examples'] ?? []) as List<dynamic>; dishwasherManuals = (data['dishwasher_manuals'] ?? []) as List<dynamic>; dishwasherModels = (data['dishwasher_models'] ?? []) as List<dynamic>; });
    } catch (e) { if (mounted) setState(() => loadError = 'بارگذاری فهرست دفترچه‌ها ناموفق بود.'); }
  }
  Future<void> _open(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('باز کردن پیوند ممکن نشد.')));
    }
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('کتابخانه دفترچه‌ها')),
    body: loadError != null ? Center(child: Text(loadError!)) : ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE5F2FC), borderRadius: BorderRadius.circular(16)), child: const Text('برای پیدا کردن دفترچه درست، شماره مدل کامل دستگاه را از برچسب مشخصات وارد کنید. دفترچه هر مدل ممکن است با مدل مشابه متفاوت باشد.', style: TextStyle(height: 1.8, color: navy))),
      const SizedBox(height: 14),
      TextField(controller: model, textCapitalization: TextCapitalization.characters, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: 'جست‌وجوی برند یا شماره مدل', hintText: 'مثلاً MDF-15302S یا SWD-226S', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(model.clear)))),
      const SizedBox(height: 18),
      const SectionTitle('درگاه‌های راهنمای برندها'),
      const SizedBox(height: 8),
      ...brands.map((raw) {
        final b = Map<String,dynamic>.from(raw as Map);
        return Card(color: Colors.white, child: ListTile(
          leading: const Icon(Icons.picture_as_pdf_outlined, color: blue),
          title: Text(b['name'] ?? ''),
          subtitle: Text(b['notes'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _open((b['search_url'] ?? b['url']).toString()),
        ));
      }),
      const SizedBox(height: 16),
      const SectionTitle('آرشیو تخصصی ماشین ظرفشویی'),
      const SizedBox(height: 8),
      ...dishwasherManuals.map((raw) {
        final e = Map<String,dynamic>.from(raw as Map);
        final source = (e['source'] ?? '').toString();
        final thirdParty = source.contains('third_party');
        final sourceLabel = thirdParty ? 'منبع غیررسمی/ثالث' : (source == 'official_manufacturer' || source == 'official_brand_site') ? 'منبع رسمی سازنده' : 'درگاه پشتیبانی منطقه‌ای';
        return Card(color: Colors.white, child: ListTile(
          leading: Icon(Icons.picture_as_pdf_outlined, color: thirdParty ? Colors.orange : blue),
          title: Text('${e['brand']} · ${e['model']}'),
          subtitle: Text('$sourceLabel · ${e['language']} · ${e['type']}\n${e['notes']}', maxLines: 4, overflow: TextOverflow.ellipsis),
          isThreeLine: true,
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _open(e['url'].toString()),
        ));
      }),
      const SizedBox(height: 16),
      const SectionTitle('فهرست مدل‌های شناسایی‌شده ظرفشویی'),
      const SizedBox(height: 6),
      const Text('روی هر مدل بزنید تا مشخصات/صفحه معرفی آن باز شود. آیکون دفترچه، درگاه پشتیبانی برند را باز می‌کند؛ این پیوند به معنی وجود PDF اختصاصی همان مدل نیست.', style: TextStyle(fontSize: 12, height: 1.7, color: Colors.blueGrey)),
      const SizedBox(height: 8),
      Text('${_filteredDishwasherModels.length} نتیجه از ${dishwasherModels.length} رکورد', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
      const SizedBox(height: 6),
      if (_filteredDishwasherModels.isEmpty) const Card(color: Colors.white, child: Padding(padding: EdgeInsets.all(16), child: Text('مدلی با این عبارت پیدا نشد. املای مدل یا نام برند را بررسی کنید.'))),
      ..._filteredDishwasherModels.map((raw) {
        final e = Map<String,dynamic>.from(raw as Map);
        final isSeries = e['entry_kind'] == 'series';
        final modelKind = isSeries ? 'سری محصول؛ شماره مدل دقیق نیست' : 'مدل/واریانت شناسایی‌شده';
        return Card(color: Colors.white, child: ListTile(
          leading: Icon(isSeries ? Icons.category_outlined : Icons.kitchen_outlined, color: blue),
          title: Text('${e['brand']} · ${e['model']}'),
          subtitle: Text('${e['capacity']} · ${e['color']}\n$modelKind\n${e['manual_status']}', maxLines: 5, overflow: TextOverflow.ellipsis),
          isThreeLine: true,
          trailing: IconButton(tooltip: 'درگاه دفترچه و پشتیبانی برند', icon: const Icon(Icons.menu_book_outlined), onPressed: () => _open(e['manual_url'].toString())),
          onTap: () => _open(e['model_url'].toString()),
        ));
      }),
      const SizedBox(height: 16),
      const SectionTitle('چند صفحه دفترچه مدل‌محور بررسی‌شده'),
      const SizedBox(height: 8),
      ...examples.map((raw) {
        final e = Map<String,dynamic>.from(raw as Map);
        return Card(color: Colors.white, child: ListTile(
          title: Text('${e['brand']} · ${e['model']}'),
          subtitle: Text('${e['device']} · ${e['language']}'),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _open(e['url'].toString()),
        ));
      }),
      const SizedBox(height: 12),
      const Text('توجه: این فهرست همه مدل‌های تولیدشده را پوشش نمی‌دهد. پیوندهای برندهای بین‌المللی ممکن است منطقه‌ای باشند. پیش از استفاده از دستورالعمل نصب، سرویس یا تعمیر، تطابق کامل شماره مدل و ولتاژ/استاندارد منطقه را بررسی کنید. برای تعمیرات برقی، گازی یا مدار سرمایش از تکنسین مجاز کمک بگیرید.', style: TextStyle(fontSize: 12, height: 1.8, color: Colors.blueGrey)),
    ]),
  ));
}
