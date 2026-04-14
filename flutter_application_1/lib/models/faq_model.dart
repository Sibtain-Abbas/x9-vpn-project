class FAQModel {
  late final int id;
  late final String title;
  late final String description;
  late final int status;
  late final String created_at;
  late final String updated_at;

  FAQModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.created_at,
    required this.updated_at,
  });

  FAQModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    title = json['title'] ?? '';
    description = json['description'] ?? '';
    status = json['status'] ?? 1;
    created_at = json['created_at'] ?? '';
    updated_at = json['updated_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['created_at'] = created_at;
    data['updated_at'] = updated_at;
    return data;
  }
}