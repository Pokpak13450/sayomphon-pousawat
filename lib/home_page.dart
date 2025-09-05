import 'package:flutter/material.dart';
import 'activity_model.dart';
import 'add_activity_page.dart';
import 'activity_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin<HomePage> {
  final tabs = const [
    ('ทั้งหมด', Icons.dashboard),
    ('วิชาการ', Icons.school),
    ('กีฬา', Icons.sports_soccer),
    ('จิตอาสา', Icons.favorite),
    ('สังคม', Icons.people),
  ];

  final List<Activity> _items = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    // ข้อมูลตัวอย่าง + วัวลานเพชรบุรี + แข่งชักว่าว (จิตอาสา/กีฬา)
    _items.addAll([
      Activity(
        id: 'demo1',
        name: 'ปาร์ตี้ต้อนรับน้องใหม่',
        description: 'กิจกรรมต้อนรับนักศึกษาใหม่สู่ RMUTR',
        location: 'โรงอาหารกลาง',
        category: 'สังคม',
        dateTime: DateTime(2024, 8, 10, 18, 0),
        imageUrl:
            'https://images.unsplash.com/photo-1519677100203-a0e668c92439?q=80&w=1200&auto=format&fit=crop',
      ),
      Activity(
        id: 'demo2',
        name: 'งานประกวดดนตรี',
        description: 'แสดงความสามารถทางดนตรี ชิงทุนการศึกษา',
        location: 'หอประชุมใหญ่',
        category: 'วิชาการ',
        dateTime: DateTime(2024, 8, 15, 17, 0),
        imageUrl:
            'https://www.thaifranchisecenter.com/contest/picture/contest_2618_p1_20170711.jpg',
      ),
      Activity(
        id: 'demo3',
        name: 'วัวลานเพชรบุรี',
        description: 'หากะเทยขอบลาน',
        location: 'สนามวัวลาน เพชรบุรี',
        category: 'สังคม',
        // 5/9/2568 -> ค.ศ. 2025-09-05
        dateTime: DateTime(2025, 9, 5, 20, 30),
        imageUrl:
            'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop',
      ),
      // ✅ เพิ่มใหม่ตามที่ขอ: แข่งชักว่าว (จิตอาสา)
      Activity(
        id: 'kite1',
        name: 'บริจาคโลหิต',
        description: 'ได้ชั่วโมงกิจกรรม 3 ชั่วโมง',
        location: 'หอประชุมปกเกล้า',
        category: 'จิตอาสา',
        // 20/9/2568 -> 2025-09-20 08:30
        dateTime: DateTime(2025, 9, 20, 8, 30),
        imageUrl:
            'https://nnt-storage-thainews.prd.go.th/media-news/raw/2025/06/09/a8e51cc1d1a11a042fd369abd6df995d.png',
      ),
      // ✅ เพิ่มใหม่ตามที่ขอ: แข่งชักว่าว (กีฬา)
      Activity(
        id: 'kite2',
        name: 'แข่งชักว่าว',
        description: 'ใครชักได้นานสุดชนะ',
        location: 'สนามกีฬาเพชรบุรี',
        category: 'กีฬา',
        // 30/9/2568 -> 2025-09-30 10:30
        dateTime: DateTime(2025, 9, 30, 10, 30),
        imageUrl:
            'https://patchrapornn.wordpress.com/wp-content/uploads/2014/01/e0b8a7e0b988e0b8b2e0b8a7.jpg',
      ),
    ]);
  }

  String _thaiDateTime(DateTime dt) {
    const months = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'
    ];
    final buddhistYear = dt.year + 543;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} $buddhistYear, $hh:$mm น.';
  }

  List<Activity> _filtered(String tabLabel) {
    final q = _query.trim().toLowerCase();
    Iterable<Activity> data = _items;
    if (tabLabel != 'ทั้งหมด') {
      data = data.where((a) => a.category == tabLabel);
    }
    if (q.isNotEmpty) {
      data = data.where((a) =>
          a.name.toLowerCase().contains(q) ||
          a.location.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q));
    }
    return data.toList();
  }

  Future<void> _openAdd([Activity? edit]) async {
    final result = await Navigator.push<Activity>(
      context,
      MaterialPageRoute(builder: (_) => AddActivityPage(existing: edit)),
    );
    if (result == null) return;
    setState(() {
      if (edit == null) {
        _items.add(result);
      } else {
        edit
          ..name = result.name
          ..description = result.description
          ..location = result.location
          ..category = result.category
          ..dateTime = result.dateTime
          ..imageUrl = result.imageUrl;
      }
    });
  }

  Future<void> _openDetail(Activity a) async {
    final res = await Navigator.push<DetailResult>(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityDetailPage(activity: a, formatThai: _thaiDateTime),
      ),
    );
    if (res == null) return;

    if (res.deleted) {
      _delete(a);
    } else if (res.updated != null) {
      final u = res.updated!;
      setState(() {
        a
          ..name = u.name
          ..description = u.description
          ..location = u.location
          ..category = u.category
          ..dateTime = u.dateTime
          ..imageUrl = u.imageUrl;
      });
    }
  }

  void _delete(Activity a) {
    setState(() => _items.removeWhere((x) => x.id == a.id));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('ลบ "${a.name}" แล้ว')));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('RMUTR Activities'),
          backgroundColor: const Color(0xFF9C27B0),
          centerTitle: true,
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [for (final t in tabs) Tab(icon: Icon(t.$2), text: t.$1)],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'ค้นหาชื่อ/สถานที่/รายละเอียด',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: TabBarView(
                children: [
                  for (final t in tabs)
                    _ActivityList(
                      items: _filtered(t.$1),
                      emptyText: 'ยังไม่มีข้อมูลในหมวด "${t.$1}"',
                      formatThai: _thaiDateTime,
                      onTapOpenDetail: _openDetail,
                      onDelete: _delete,
                    ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF9C27B0),
          onPressed: () => _openAdd(),
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มกิจกรรม'),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _ActivityList extends StatelessWidget {
  final List<Activity> items;
  final String emptyText;
  final String Function(DateTime) formatThai;
  final Future<void> Function(Activity) onTapOpenDetail;
  final void Function(Activity) onDelete;

  const _ActivityList({
    required this.items,
    required this.emptyText,
    required this.formatThai,
    required this.onTapOpenDetail,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Center(child: Text(emptyText));

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final a = items[i];
        return Dismissible(
          key: ValueKey(a.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('ยืนยันการลบ'),
                    content: Text('ต้องการลบ "${a.name}" หรือไม่?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ยกเลิก')),
                      ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('ลบ')),
                    ],
                  ),
                ) ??
                false;
          },
          onDismissed: (_) => onDelete(a),
          child: Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onTapOpenDetail(a),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      a.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade300,
                        child: const Center(child: Icon(Icons.image_not_supported)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                          a.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.event, size: 18, color: Colors.black54),
                            const SizedBox(width: 8),
                            Text(formatThai(a.dateTime)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 18, color: Colors.black54),
                            const SizedBox(width: 8),
                            Expanded(child: Text(a.location)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
