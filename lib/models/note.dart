class Note {
  final int id;
  final String baslik;
  final String icerik;
  final DateTime tarih;

  Note({required this.id, required this.baslik, required this.icerik, required this.tarih});

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      baslik: json['baslik'],
      icerik: json['icerik'],
      tarih: DateTime.parse(json['tarih']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'baslik': baslik,
      'icerik': icerik,
      'tarih': tarih.toIso8601String(),
    };
  }
}
