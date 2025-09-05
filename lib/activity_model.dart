class Activity {
  final String id;
  String name;
  String description;
  String location;
  String category;   // 'วิชาการ' | 'กีฬา' | 'จิตอาสา' | 'สังคม'
  DateTime dateTime;
  String imageUrl;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.category,
    required this.dateTime,
    required this.imageUrl,
  });
}
