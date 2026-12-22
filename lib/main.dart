import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ===================================================================
// MODEL DỮ LIỆU
// ===================================================================
class CongViec {
  final String tieuDe;
  final bool xong;
  final int taoLuc;
  final DateTime? hanChot;

  CongViec({required this.tieuDe, this.xong = false, int? taoLuc, this.hanChot})
    : taoLuc = taoLuc ?? DateTime.now().microsecondsSinceEpoch;

  CongViec copyWith({
    String? tieuDe,
    bool? xong,
    int? taoLuc,
    DateTime? hanChot,
    bool xoaHanChot = false,
  }) {
    return CongViec(
      tieuDe: tieuDe ?? this.tieuDe,
      xong: xong ?? this.xong,
      taoLuc: taoLuc ?? this.taoLuc,
      hanChot: xoaHanChot ? null : (hanChot ?? this.hanChot),
    );
  }
}

// ===================================================================
// BIẾN QUẢN LÝ THEME TOÀN CỤC (DARK MODE / LIGHT MODE)
// ===================================================================
final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.light,
);

// ===================================================================
// APP ROOT
// ===================================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, currentThemeMode, _) {
        return MaterialApp(
          title: 'F6_221A010953',
          debugShowCheckedModeBanner: false,
          themeMode: currentThemeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0468D7),
              brightness: Brightness.light,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0468D7),
              brightness: Brightness.dark,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          home: const QuanLyCongViecPage(),
        );
      },
    );
  }
}

// ===================================================================
// MÀN HÌNH CHÍNH
// ===================================================================
class QuanLyCongViecPage extends StatefulWidget {
  const QuanLyCongViecPage({super.key});

  @override
  State<QuanLyCongViecPage> createState() => _QuanLyCongViecPageState();
}

class _QuanLyCongViecPageState extends State<QuanLyCongViecPage> {
  // Biến trạng thái duy nhất quản lý tab đang được chọn
  int _tab = 0;

  // Tùy chọn ẩn / hiện việc đã hoàn thành
  bool _anViecDaXong = false;

  // Danh sách công việc mẫu
  final List<CongViec> _danhSach = List.generate(
    25,
    (i) => CongViec(
      tieuDe: 'Công việc ${i + 1}: Chuẩn bị báo cáo tiến độ tuần ${i + 1}',
      xong: i % 3 == 0,
      taoLuc: DateTime.now().microsecondsSinceEpoch + i,
      hanChot: i % 2 == 0 ? DateTime.now().add(Duration(days: i + 1)) : null,
    ),
  );

  /// Định dạng ngày thành chuỗi dd/MM/yyyy
  String _dinhDangNgay(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String get _tieuDeAppBar {
    switch (_tab) {
      case 0:
        return 'Danh sách công việc';
      case 1:
        return 'Thống kê tiến độ';
      case 2:
        return 'Cài đặt';
      default:
        return 'Quản lý công việc';
    }
  }

  // -----------------------------------------------------------------
  // CÁC HÀM XỬ LÝ LOGIC & DIALOG
  // -----------------------------------------------------------------

  /// Hộp thoại xác nhận xóa
  Future<bool> _hienDialogXacNhan(String tieuDe) async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "$tieuDe"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    return dongY ?? false;
  }

  /// Xóa công việc có hoàn tác (SnackBar)
  void _xoa(CongViec cv) {
    final viTri = _danhSach.indexOf(cv);
    if (viTri == -1) return;

    setState(() {
      _danhSach.removeAt(viTri);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${cv.tieuDe}"'),
        action: SnackBarAction(
          label: 'HOÀN TÁC',
          onPressed: () {
            if (!mounted || _danhSach.contains(cv)) return;
            setState(() {
              _danhSach.insert(viTri.clamp(0, _danhSach.length), cv);
            });
          },
        ),
      ),
    );
  }

  /// Hộp thoại xác nhận xóa (dùng cho onLongPress hoặc BottomSheet)
  Future<void> _xacNhanXoa(int viTri) async {
    final cv = _danhSach[viTri];
    final dongY = await _hienDialogXacNhan(cv.tieuDe);
    if (dongY && mounted) {
      _xoa(cv);
    }
  }

  /// Hộp thoại thêm công việc mới
  Future<void> _themCongViec() async {
    final formKey = GlobalKey<FormState>();
    var tieuDeMoi = '';

    final ketQua = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thêm công việc'),
        content: Form(
          key: formKey,
          child: TextFormField(
            onChanged: (value) => tieuDeMoi = value,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Tiêu đề công việc',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Không được để trống';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, tieuDeMoi.trim());
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );

    if (ketQua != null && ketQua.isNotEmpty && mounted) {
      // Mở tiếp showDatePicker để chọn hạn chót (firstDate là hôm nay)
      final now = DateTime.now();
      final homNay = DateTime(now.year, now.month, now.day);
      final ngayChon = await showDatePicker(
        context: context,
        initialDate: homNay,
        firstDate: homNay,
        lastDate: DateTime(now.year + 10),
      );

      if (!mounted) return;

      // Xử lý người dùng chọn ngày hoặc bấm Cancel (ngayChon là null)
      setState(() {
        _danhSach.add(CongViec(tieuDe: ketQua, hanChot: ngayChon));
      });
    }
  }

  /// Bảng trượt BottomSheet cho từng công việc
  void _hienBottomSheet(int viTri) {
    final cv = _danhSach[viTri];
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(cv.xong ? Icons.undo : Icons.check_circle_outline),
              title: Text(cv.xong ? 'Đánh dấu chưa xong' : 'Đánh dấu đã xong'),
              onTap: () {
                Navigator.pop(sheetContext);
                setState(() {
                  _danhSach[viTri] = cv.copyWith(xong: !cv.xong);
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'Xóa công việc',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _xacNhanXoa(viTri);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Xóa toàn bộ công việc
  Future<void> _xacNhanXoaToanBo() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa tất cả'),
        content: const Text(
          'Bạn có chắc chắn muốn xóa toàn bộ danh sách công việc không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa hết'),
          ),
        ],
      ),
    );

    if ((dongY ?? false) && mounted) {
      final cu = List<CongViec>.from(_danhSach);
      setState(() {
        _danhSach.clear();
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Đã xóa toàn bộ công việc'),
          action: SnackBarAction(
            label: 'HOÀN TÁC',
            onPressed: () {
              if (!mounted) return;
              setState(() {
                for (var i = 0; i < cu.length; i++) {
                  if (!_danhSach.contains(cu[i])) {
                    _danhSach.insert(i.clamp(0, _danhSach.length), cu[i]);
                  }
                }
              });
            },
          ),
        ),
      );
    }
  }

  /// Xóa các việc đã hoàn thành
  void _xoaViecDaXong() {
    final daXong = _danhSach.where((cv) => cv.xong).toList();
    if (daXong.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có công việc nào đã xong để xóa')),
      );
      return;
    }
    final cu = List<CongViec>.from(_danhSach);
    setState(() {
      _danhSach.removeWhere((cv) => cv.xong);
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa ${daXong.length} việc đã xong'),
        action: SnackBarAction(
          label: 'HOÀN TÁC',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              for (final cv in daXong) {
                if (!_danhSach.contains(cv)) {
                  _danhSach.insert(
                    cu.indexOf(cv).clamp(0, _danhSach.length),
                    cv,
                  );
                }
              }
            });
          },
        ),
      ),
    );
  }

  // -----------------------------------------------------------------
  // 3 HÀM TẠO WIDGET CHO 3 TAB
  // -----------------------------------------------------------------

  /// Tab 0: Danh sách công việc
  Widget _tabCongViec() {
    final danhSachHienThi = _anViecDaXong
        ? _danhSach.where((cv) => !cv.xong).toList()
        : _danhSach;

    if (danhSachHienThi.isEmpty) {
      return const Center(child: Text('Không có công việc nào'));
    }

    return ListView.builder(
      // PageStorageKey giúp lưu trữ và phục hồi trạng thái cuộn chính xác
      key: const PageStorageKey<String>('tab_cong_viec_list'),
      itemCount: danhSachHienThi.length,
      itemBuilder: (context, index) {
        final cv = danhSachHienThi[index];
        final viTriGoc = _danhSach.indexOf(cv);
        return Dismissible(
          key: Key('${cv.tieuDe}_${cv.taoLuc}'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            _xoa(cv);
          },
          child: ListTile(
            leading: Checkbox(
              value: cv.xong,
              onChanged: (val) {
                setState(() {
                  _danhSach[viTriGoc] = cv.copyWith(xong: val ?? false);
                });
              },
            ),
            title: Text(
              cv.tieuDe,
              style: TextStyle(
                decoration: cv.xong ? TextDecoration.lineThrough : null,
                color: cv.xong ? Colors.grey : null,
              ),
            ),
            subtitle: cv.hanChot != null
                ? Text(
                    _dinhDangNgay(cv.hanChot!),
                    style: TextStyle(
                      decoration: cv.xong ? TextDecoration.lineThrough : null,
                      color: cv.xong ? Colors.grey : null,
                    ),
                  )
                : null,
            onTap: () => _hienBottomSheet(viTriGoc),
            onLongPress: () => _xacNhanXoa(viTriGoc),
          ),
        );
      },
    );
  }

  /// Tab 1: Thống kê
  Widget _tabThongKe() {
    final tongSo = _danhSach.length;
    final soXong = _danhSach.where((cv) => cv.xong).length;
    final tyLe = tongSo == 0 ? 0.0 : soXong / tongSo;

    return SingleChildScrollView(
      key: const PageStorageKey<String>('tab_thong_ke_scroll'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 32),
          Text(
            '$soXong / $tongSo việc đã xong',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          LinearProgressIndicator(
            value: tyLe,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 12),
          Text(
            '${(tyLe * 100).toStringAsFixed(1)}% hoàn thành',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  /// Tab 2: Cài đặt
  Widget _tabCaiDat() {
    return ListView(
      key: const PageStorageKey<String>('tab_cai_dat_list'),
      children: [
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeModeNotifier,
          builder: (context, currentMode, _) {
            final isDark = currentMode == ThemeMode.dark;
            return SwitchListTile(
              secondary: Icon(
                isDark ? Icons.dark_mode : Icons.dark_mode_outlined,
              ),
              title: const Text('Chế độ tối'),
              subtitle: Text(isDark ? 'Đang bật nền tối' : 'Đang bật nền sáng'),
              value: isDark,
              onChanged: (val) {
                themeModeNotifier.value = val
                    ? ThemeMode.dark
                    : ThemeMode.light;
              },
            );
          },
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Ẩn việc đã xong'),
          subtitle: const Text('Chỉ hiển thị các công việc đang thực hiện'),
          value: _anViecDaXong,
          onChanged: (val) {
            setState(() {
              _anViecDaXong = val;
            });
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.delete_sweep, color: Colors.red),
          title: const Text(
            'Xóa toàn bộ công việc',
            style: TextStyle(color: Colors.red),
          ),
          onTap: _xacNhanXoaToanBo,
        ),
        const Divider(),
        const AboutListTile(
          icon: Icon(Icons.info_outline),
          applicationName: 'Quản lý công việc',
          applicationVersion: '1.0.0',
          applicationLegalese: 'Lab F6 - 221A010953',
        ),
      ],
    );
  }

  // -----------------------------------------------------------------
  // BUILD METHOD
  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tieuDeAppBar),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'loc') {
                setState(() => _anViecDaXong = !_anViecDaXong);
              } else if (value == 'xoa_xong') {
                _xoaViecDaXong();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'loc',
                child: Text(
                  _anViecDaXong ? 'Hiện việc đã xong' : 'Ẩn việc đã xong',
                ),
              ),
              const PopupMenuItem(
                value: 'xoa_xong',
                child: Text('Xóa việc đã xong'),
              ),
            ],
          ),
        ],
      ),

      // Sử dụng IndexedStack để giữ nguyên trạng thái UI & vị trí cuộn khi đổi tab
      body: IndexedStack(
        index: _tab,
        children: [_tabCongViec(), _tabThongKe(), _tabCaiDat()],
      ),

      drawer: NavigationDrawer(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          setState(() => _tab = index);
          Navigator.pop(context); // Đóng ngăn kéo
        },
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(28, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 28, child: Icon(Icons.person, size: 32)),
                SizedBox(height: 12),
                Text(
                  'Trịnh Thanh Toàn',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '221A010953@vhu.edu.vn',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Divider(),
          NavigationDrawerDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box),
            label: Text('Công việc'),
          ),
          NavigationDrawerDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: Text('Thống kê'),
          ),
          NavigationDrawerDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: Text('Cài đặt'),
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          setState(() => _tab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box),
            label: 'Công việc',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),

      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              onPressed: _themCongViec,
              tooltip: 'Thêm công việc',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
