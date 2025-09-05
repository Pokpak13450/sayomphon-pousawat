import 'package:flutter/material.dart';
import 'activity_model.dart';
import 'add_activity_page.dart';

class DetailResult {
  final bool deleted;
  final Activity? updated;
  const DetailResult._(this.deleted, this.updated);
  const DetailResult.deleted() : this._(true, null);
  const DetailResult.updated(Activity a) : this._(false, a);
}

class ActivityDetailPage extends StatelessWidget {
  final Activity activity;
  final String Function(DateTime) formatThai;
  const ActivityDetailPage({
    super.key,
    required this.activity,
    required this.formatThai,
  });

  Future<void> _edit(BuildContext context) async {
    final edited = await Navigator.push<Activity>(
      context,
      MaterialPageRoute(builder: (_) => AddActivityPage(existing: activity)),
    );
    if (edited != null) {
      Navigator.pop(context, DetailResult.updated(edited));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('ยืนยันการลบ'),
            content: Text('ต้องการลบ "${activity.name}" หรือไม่?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ยกเลิก')),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('ลบ')),
            ],
          ),
        ) ??
        false;
    if (ok) Navigator.pop(context, const DetailResult.deleted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดกิจกรรม'),
        backgroundColor: const Color(0xFF9C27B0),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'edit',
            backgroundColor: const Color(0xFF776BAF),
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit),
            label: const Text('แก้ไข'),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'delete',
            backgroundColor: Colors.red,
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete),
            label: const Text('ลบ'),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              activity.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey.shade300,
                child: const Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.category, size: 18),
                    const SizedBox(width: 6),
                    Text(activity.category),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.event, size: 20, color: Colors.black54),
                    const SizedBox(width: 8),
                    Text(formatThai(activity.dateTime)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, size: 20, color: Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(child: Text(activity.location)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('รายละเอียด', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(activity.description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
