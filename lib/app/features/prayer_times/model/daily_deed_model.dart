/// نموذج عنصر واحد من أعمال اليوم المستحبة (جاهز للربط مع الـ API مستقبلاً)
class DailyDeedItem {
  final String id;
  final String title;
  final String? description;
  final String? reference;
  final String? route;
  final int order;

  const DailyDeedItem({
    required this.id,
    required this.title,
    this.description,
    this.reference,
    this.route,
    this.order = 0,
  });

  factory DailyDeedItem.fromJson(Map<String, dynamic> json) {
    return DailyDeedItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description'] as String?,
      reference: json['reference'] as String?,
      route: json['route'] as String?,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      if (description != null) 'description': description,
      if (reference != null) 'reference': reference,
      if (route != null) 'route': route,
      'order': order,
    };
  }
}
