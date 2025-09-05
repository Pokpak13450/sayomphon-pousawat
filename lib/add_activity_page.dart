import 'package:flutter/material.dart';
import 'activity_model.dart';

class AddActivityPage extends StatefulWidget {
  final Activity? existing;
  const AddActivityPage({super.key, this.existing});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _formKey = GlobalKey<FormState>();

  late String _name;
  late String _desc;
  late String _loc;
  late DateTime _dt;
  String _cat = 'วิชาการ';
  String _img = '';

  final List<String> _cats = const ['วิชาการ', 'กีฬา', 'จิตอาสา', 'สังคม'];

  @override
  void initState() {
    super.initState();
    _name = widget.existing?.name ?? '';
    _desc = widget.existing?.description ?? '';
    _loc  = widget.existing?.location ?? '';
    _dt   = widget.existing?.dateTime ?? DateTime.now().add(const Duration(days: 3, hours: 1));
    _cat  = widget.existing?.category ?? 'วิชาการ';
    _img  = widget.existing?.imageUrl ?? _defaultImageFor(_cat);
  }

  String _defaultImageFor(String category) {
    switch (category) {
      case 'กีฬา':
        return 'https://images.unsplash.com/photo-1483721310020-03333e577078?q=80&w=1200&auto=format&fit=crop';
      case 'จิตอาสา':
        return 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=1200&auto=format&fit=crop';
      case 'สังคม':
        return 'https://images.unsplash.com/photo-1519677100203-a0e668c92439?q=80&w=1200&auto=format&fit=crop';
      default: // วิชาการ
        return 'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?q=80&w=1200&auto=format&fit=crop';
    }
  }

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dt,
      firstDate: DateTime(2023),
      lastDate: DateTime(2032),
    );
    if (d == null) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dt));
    if (t == null) return;
    setState(() => _dt = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final out = Activity(
      id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name,
      description: _desc,
      location: _loc,
      category: _cat,
      dateTime: _dt,
      imageUrl: _img.isEmpty ? _defaultImageFor(_cat) : _img,
    );
    Navigator.pop(context, out);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'แก้ไขกิจกรรม' : 'เพิ่มกิจกรรม'),
        backgroundColor: const Color(0xFF9C27B0),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ชื่อกิจกรรม'),
                TextFormField(
                  initialValue: _name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'กรอกชื่อกิจกรรม',
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'กรุณากรอกชื่อกิจกรรม' : null,
                  onSaved: (v) => _name = v ?? '',
                ),
                const SizedBox(height: 16),

                const Text('รายละเอียด'),
                TextFormField(
                  initialValue: _desc,
                  maxLines: 3,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'กรอกรายละเอียดกิจกรรม',
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'กรุณากรอกรายละเอียด' : null,
                  onSaved: (v) => _desc = v ?? '',
                ),
                const SizedBox(height: 16),

                const Text('สถานที่'),
                TextFormField(
                  initialValue: _loc,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'กรอกสถานที่จัดกิจกรรม',
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'กรุณากรอกสถานที่' : null,
                  onSaved: (v) => _loc = v ?? '',
                ),
                const SizedBox(height: 16),

                const Text('ประเภทกิจกรรม'),
                DropdownButtonFormField<String>(
                  value: _cat,
                  items: _cats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  onChanged: (v) => setState(() {
                    _cat = v ?? _cats.first;
                    if (_img.isEmpty || _img == _defaultImageFor(widget.existing?.category ?? '')) {
                      _img = _defaultImageFor(_cat);
                    }
                  }),
                  validator: (v) => (v == null || v.isEmpty) ? 'กรุณาเลือกประเภท' : null,
                ),
                const SizedBox(height: 16),

                const Text('วันและเวลา'),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_dt.day}/${_dt.month}/${_dt.year + 543}  ${_dt.hour.toString().padLeft(2, '0')}:${_dt.minute.toString().padLeft(2, '0')} น.',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _pickDateTime,
                      icon: const Icon(Icons.event),
                      label: const Text('เลือก'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text('ลิงก์รูปภาพ (เว้นว่างได้)'),
                TextFormField(
                  initialValue: _img,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'https://... (ไม่ใส่ก็ใช้รูปเริ่มต้นตามหมวด)',
                  ),
                  onSaved: (v) => _img = (v ?? '').trim(),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF776BAF),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _submit,
                  child: Text(
                    isEdit ? 'บันทึกการแก้ไข' : 'บันทึกกิจกรรม',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
