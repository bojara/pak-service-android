
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:url_launcher/url_launcher.dart';

import 'admin_panel.dart';

const Color navy = Color(0xFF12304A);
const Color blue = Color(0xFF087F8C);
const Color background = Color(0xFFF3F6F9);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PakServiceApp());
}

class PakServiceApp extends StatelessWidget {
  const PakServiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'پاک سرویس',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class Appliance {
  final String title;
  final IconData icon;

  const Appliance(this.title, this.icon);
}

const appliances = [
  Appliance('ماشین لباسشویی', Icons.local_laundry_service),
  Appliance('ماشین ظرفشویی', Icons.kitchen),
  Appliance('یخچال و فریزر', Icons.kitchen_outlined),
  Appliance('کولر گازی', Icons.ac_unit),
  Appliance('جاروبرقی', Icons.cleaning_services),
  Appliance('مایکروویو', Icons.microwave),
];

const brands = [
  'ال‌جی',
  'سامسونگ',
  'بوش',
  'اسنوا',
  'پاکشوما',
  'دوو',
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  Widget _home() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'پاک سرویس',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'مرجع راهنما و پشتیبانی لوازم خانگی',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'دسته‌بندی دستگاه‌ها',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...appliances.map(
          (item) => Card(
            child: ListTile(
              leading: Icon(item.icon, color: blue, size: 30),
              title: Text(item.title),
              trailing: const Icon(Icons.arrow_back_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BrandPage(device: item.title),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      const ErrorSearchPage(),
      const GuidePage(),
      const AboutPage(),
      const ManualsPage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'پاک سرویس',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'جست‌وجو',
              onPressed: () => setState(() => tab = 1),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              tooltip: 'پنل مدیریت',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminGatePage(),
                  ),
                );
              },
              icon: const Icon(Icons.admin_panel_settings),
            ),
          ],
        ),
        body: pages[tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home),
              label: 'خانه',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: 'کد خطا',
            ),
            NavigationDestination(
              icon: Icon(Icons.school),
              label: 'آموزش',
            ),
            NavigationDestination(
              icon: Icon(Icons.info_outline),
              label: 'درباره ما',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book),
              label: 'دفترچه‌ها',
            ),
          ],
        ),
      ),
    );
  }
}

class BrandPage extends StatelessWidget {
  final String device;

  const BrandPage({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(device)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'برند دستگاه را انتخاب کنید',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...brands.map(
              (brand) => Card(
                child: ListTile(
                  title: Text(brand),
                  trailing: const Icon(Icons.arrow_back_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BrandDetailPage(
                          brand: brand,
                          device: device,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: blue),
                title: const Text('دفترچه‌های راهنما'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManualsLibraryPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BrandDetailPage extends StatelessWidget {
  final String brand;
  final String device;

  const BrandDetailPage({
    super.key,
    required this.brand,
    required this.device,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(brand)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '$brand - $device',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.menu_book, color: blue),
              title: const Text('راهنمای استفاده'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GuidePage(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: blue),
              title: const Text('دفترچه‌های راهنما'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManualsLibraryPage(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.error_outline, color: blue),
              title: const Text('کدهای خطا'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ErrorSearchPage(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminGatePage extends StatefulWidget {
  const AdminGatePage({super.key});

  @override
  State<AdminGatePage> createState() => _AdminGatePageState();
}

class _AdminGatePageState extends State<AdminGatePage> {
  final password = TextEditingController();
  final confirm = TextEditingController();

  bool loading = true;
  bool configured = false;
  bool obscure = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      configured = p.containsKey('admin_password_hash');
      loading = false;
    });
  }

  String _hashPassword(String value) {
    return sha256
        .convert(utf8.encode('pak-service-local:$value'))
        .toString();
  }

  Future<void> _submit() async {
    final value = password.text;

    if (value.trim().length < 8) {
      setState(() => error = 'رمز باید حداقل ۸ کاراکتر باشد.');
      return;
    }

    final p = await SharedPreferences.getInstance();

    if (!configured) {
      if (value != confirm.text) {
        setState(() => error = 'تکرار رمز با رمز اصلی یکسان نیست.');
        return;
      }

      await p.setString('admin_password_hash', _hashPassword(value));
    } else {
      if (p.getString('admin_password_hash') != _hashPassword(value)) {
        setState(() => error = 'رمز عبور اشتباه است.');
        return;
      }
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AdminPanel()),
    );
  }

  @override
  void dispose() {
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('ورود مدیریت')),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    size: 70,
                    color: blue,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    configured ? 'ورود به مدیریت' : 'ساخت رمز مدیریت',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: password,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  if (!configured)
                    TextField(
                      controller: confirm,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'تکرار رمز عبور',
                      ),
                    ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _submit,
                    child: Text(configured ? 'ورود' : 'ثبت رمز'),
                  ),
                ],
              ),
      ),
    );
  }
}

class AdminContentPage extends StatefulWidget {
  const AdminContentPage({super.key});

  @override
  State<AdminContentPage> createState() => _AdminContentPageState();
}

class _AdminContentPageState extends State<AdminContentPage>
    with SingleTickerProviderStateMixin {
  late TabController tabs;

  List<Map<String, String>> products = [];
  List<Map<String, String>> guides = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    tabs = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();

    final rawProducts = p.getString('pak_products') ?? '[]';
    final rawGuides = p.getString('pak_guides') ?? '[]';

    if (!mounted) return;

    setState(() {
      products = (jsonDecode(rawProducts) as List)
          .map((e) => Map<String, String>.from(e))
          .toList();

      guides = (jsonDecode(rawGuides) as List)
          .map((e) => Map<String, String>.from(e))
          .toList();

      loading = false;
    });
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('pak_products', jsonEncode(products));
    await p.setString('pak_guides', jsonEncode(guides));
  }

  Future<void> _product([Map<String, String>? old, int? index]) async {
    final brand = TextEditingController(text: old?['brand'] ?? '');
    final device = TextEditingController(text: old?['device'] ?? '');
    final model = TextEditingController(text: old?['model'] ?? '');
    final desc = TextEditingController(text: old?['description'] ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(old == null ? 'افزودن مدل' : 'ویرایش مدل'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: brand,
                  decoration: const InputDecoration(labelText: 'برند'),
                ),
                TextField(
                  controller: device,
                  decoration: const InputDecoration(labelText: 'نوع دستگاه'),
                ),
                TextField(
                  controller: model,
                  decoration: const InputDecoration(labelText: 'شماره مدل'),
                ),
                TextField(
                  controller: desc,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'توضیحات'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && model.text.trim().isNotEmpty) {
      final item = {
        'brand': brand.text.trim(),
        'device': device.text.trim(),
        'model': model.text.trim(),
        'description': desc.text.trim(),
        'imagePath': '',
      };

      setState(() {
        if (index == null) {
          products.add(item);
        } else {
          products[index] = item;
        }
      });

      await _persist();
    }
  }

  Future<void> _guide([Map<String, String>? old, int? index]) async {
    final title = TextEditingController(text: old?['title'] ?? '');
    final body = TextEditingController(text: old?['body'] ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(old == null ? 'افزودن آموزش' : 'ویرایش آموزش'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'عنوان'),
                ),
                TextField(
                  controller: body,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'متن آموزش'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );

    if (ok == true &&
        title.text.trim().isNotEmpty &&
        body.text.trim().isNotEmpty) {
      final item = {
        'title': title.text.trim(),
        'body': body.text.trim(),
        'brand': 'همه برندها',
        'device': 'همه دستگاه‌ها',
      };

      setState(() {
        if (index == null) {
          guides.add(item);
        } else {
          guides[index] = item;
        }
      });

      await _persist();
    }
  }

  Future<void> _remove(bool product, int index) async {
    setState(() {
      if (product) {
        products.removeAt(index);
      } else {
        guides.removeAt(index);
      }
    });

    await _persist();
  }

  Widget _menu(bool product, int index) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        final item = product ? products[index] : guides[index];

        if (value == 'edit') {
          product ? _product(item, index) : _guide(item, index);
        } else {
          _remove(product, index);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('ویرایش')),
        PopupMenuItem(value: 'delete', child: Text('حذف')),
      ],
    );
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت محتوا'),
          bottom: TabBar(
            controller: tabs,
            tabs: const [
              Tab(text: 'مدل‌ها'),
              Tab(text: 'آموزش‌ها'),
            ],
          ),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: tabs,
                children: [
                  ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ...products.asMap().entries.map(
                        (x) => Card(
                          child: ListTile(
                            title: Text(x.value['model'] ?? ''),
                            subtitle: Text(
                              '${x.value['brand']} • ${x.value['device']}',
                            ),
                            trailing: _menu(true, x.key),
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _product(),
                        icon: const Icon(Icons.add),
                        label: const Text('افزودن مدل'),
                      ),
                    ],
                  ),
                  ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ...guides.asMap().entries.map(
                        (x) => Card(
                          child: ListTile(
                            title: Text(x.value['title'] ?? ''),
                            subtitle: Text(x.value['body'] ?? ''),
                            trailing: _menu(false, x.key),
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _guide(),
                        icon: const Icon(Icons.add),
                        label: const Text('افزودن آموزش'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class ErrorSearchPage extends StatefulWidget {
  const ErrorSearchPage({super.key});

  @override
  State<ErrorSearchPage> createState() => _ErrorSearchPageState();
}

class _ErrorSearchPageState extends State<ErrorSearchPage> {
  final search = TextEditingController();

  final errors = [
    {'code': 'OE', 'device': 'ماشین لباسشویی', 'meaning': 'مشکل تخلیه آب'},
    {'code': 'IE', 'device': 'ماشین لباسشویی', 'meaning': 'مشکل ورود آب'},
    {'code': 'UE', 'device': 'ماشین لباسشویی', 'meaning': 'عدم تعادل لباس‌ها'},
    {'code': 'E1', 'device': 'ماشین ظرفشویی', 'meaning': 'خطای ورود آب'},
    {'code': 'E2', 'device': 'ماشین ظرفشویی', 'meaning': 'مشکل تخلیه آب'},
  ];

  @override
  Widget build(BuildContext context) {
    final result = errors.where((e) {
      final q = search.text.toLowerCase();
      return e.values.any((v) => v.toLowerCase().contains(q));
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'جست‌وجوی کد خطا',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'کد خطا یا نام دستگاه',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 15),
          ...result.map(
            (e) => Card(
              child: ListTile(
                title: Text('${e['code']} - ${e['device']}'),
                subtitle: Text(e['meaning']!),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  List<Map<String, String>> guides = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('pak_guides') ?? '[]';

    if (!mounted) return;

    setState(() {
      guides = (jsonDecode(raw) as List)
          .map((e) => Map<String, String>.from(e))
          .toList();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'آموزش‌های پاک سرویس',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (guides.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('هنوز آموزشی ثبت نشده است.'),
                  ),
                ...guides.map(
                  (g) => Card(
                    child: ExpansionTile(
                      title: Text(g['title'] ?? ''),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(g['body'] ?? ''),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.home_repair_service, size: 70, color: blue),
              SizedBox(height: 16),
              Text(
                'پاک سرویس',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'مرجع راهنما، آموزش و پشتیبانی لوازم خانگی',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ManualsPage extends StatelessWidget {
  const ManualsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ManualsLibraryPage();
  }
}

class ManualsLibraryPage extends StatefulWidget {
  const ManualsLibraryPage({super.key});

  @override
  State<ManualsLibraryPage> createState() => _ManualsLibraryPageState();
}

class _ManualsLibraryPageState extends State<ManualsLibraryPage> {
  List<dynamic> brands = [];
  List<dynamic> examples = [];
  List<dynamic> dishwasherManuals = [];
  List<dynamic> dishwasherModels = [];

  final model = TextEditingController();
  String? loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _normalise(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[\s\-_/]+'), '')
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک');
  }

  List<dynamic> get _filteredDishwasherModels {
    final query = _normalise(model.text.trim());

    if (query.isEmpty) return dishwasherModels;

    return dishwasherModels.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);

      final searchable = [
        item['brand'],
        item['model'],
        item['capacity'],
        item['color'],
        item['entry_kind'],
      ].whereType<Object>().join(' ');

      return _normalise(searchable).contains(query);
    }).toList();
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/manual_sources.json',
      );

      final data = jsonDecode(raw) as Map<String, dynamic>;

      if (!mounted) return;

      setState(() {
        brands = (data['brands'] ?? []) as List<dynamic>;
        examples = (data['model_examples'] ?? []) as List<dynamic>;
        dishwasherManuals =
            (data['dishwasher_manuals'] ?? []) as List<dynamic>;
        dishwasherModels =
            (data['dishwasher_models'] ?? []) as List<dynamic>;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          loadError = 'بارگذاری فهرست دفترچه‌ها ناموفق بود.';
        });
      }
    }
  }

  Future<void> _open(String value) async {
    final uri = Uri.tryParse(value);

    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('باز کردن پیوند ممکن نشد.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('کتابخانه دفترچه‌ها')),
        body: loadError != null
            ? Center(child: Text(loadError!))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'برای پیدا کردن دفترچه درست، شماره مدل کامل دستگاه را وارد کنید.',
                    style: TextStyle(height: 1.8),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'جست‌وجوی برند یا شماره مدل',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => model.clear()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'درگاه‌های راهنمای برندها',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...brands.map((raw) {
                    final b = Map<String, dynamic>.from(raw as Map);

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf, color: blue),
                        title: Text(b['name'] ?? ''),
                        subtitle: Text(b['notes'] ?? ''),
                        onTap: () =>
                            _open((b['search_url'] ?? b['url']).toString()),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  const Text(
                    'آرشیو تخصصی ماشین ظرفشویی',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...dishwasherManuals.map((raw) {
                    final e = Map<String, dynamic>.from(raw as Map);

                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.picture_as_pdf,
                          color: blue,
                        ),
                        title: Text('${e['brand']} · ${e['model']}'),
                        subtitle: Text(
                          '${e['language']} · ${e['type']}\n${e['notes']}',
                        ),
                        onTap: () => _open(e['url'].toString()),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Text(
                    'فهرست مدل‌ها: ${_filteredDishwasherModels.length} نتیجه',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ..._filteredDishwasherModels.map((raw) {
                    final e = Map<String, dynamic>.from(raw as Map);

                    return Card(
                      child: ListTile(
                        title: Text('${e['brand']} · ${e['model']}'),
                        subtitle: Text(
                          '${e['capacity']} · ${e['color']}\n${e['manual_status']}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.menu_book),
                          onPressed: () =>
                              _open(e['manual_url'].toString()),
                        ),
                        onTap: () => _open(e['model_url'].toString()),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  const Text(
                    'صفحه‌های دفترچه مدل‌محور بررسی‌شده',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...examples.map((raw) {
                    final e = Map<String, dynamic>.from(raw as Map);

                    return Card(
                      child: ListTile(
                        title: Text('${e['brand']} · ${e['model']}'),
                        subtitle: Text('${e['device']} · ${e['language']}'),
                        onTap: () => _open(e['url'].toString()),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
