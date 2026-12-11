class Note {
  final String text;
  final String auditorId;

  Note({required this.text, required this.auditorId});

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(text: json['text'], auditorId: json['audit_by']);
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'audit_by': auditorId};
  }
}
