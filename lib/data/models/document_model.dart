class DocumentModel {
  final int id;
  final String title;
  final String slug;
  final String docType;
  final String content;

  DocumentModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.docType,
    required this.content,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      docType: json['doc_type'] ?? '',
      content: json['content'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'doc_type': docType,
      'content': content,
    };
  }
}