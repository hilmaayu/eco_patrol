import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String? id;
  final String title;
  final String description;
  final String imageUrl; // foto dari pelapor
  final String? completionImageUrl; // foto hasil pengerjaan dari admin/petugas
  final double latitude;
  final double longitude;
  final String status;
  final DateTime createdAt; // waktu pelaporan
  final DateTime? handledAt; // waktu ditangani (opsional)
  final String? officerNote;
  final String? reporterUid; // Diisi Email pelapor (karena Auth Manual)

  ReportModel({
    this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.completionImageUrl,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdAt,
    this.handledAt,
    this.officerNote,
    this.reporterUid,
  });

  /// Factory untuk membuat ReportModel dari snapshot Firestore
  factory ReportModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();

    // Safety check: jika data null, return object dummy/error atau handle
    if (data == null) {
      throw Exception("Document ${snapshot.id} kosong");
    }

    final rawStatus = data['status'] ?? 'pending';

    return ReportModel(
      id: snapshot.id,
      title: data['title'] ?? 'Judul Tidak Ada',
      description: data['description'] ?? 'Deskripsi tidak tersedia.',
      imageUrl: data['imageUrl'] ?? '',
      completionImageUrl: data['completionImageUrl'],
      // Menggunakan num? agar aman jika Firestore menyimpan sebagai int atau double
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      status: rawStatus.toString().toLowerCase(),
      // Safety check untuk Timestamp agar tidak crash jika null
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      handledAt: (data['handledAt'] as Timestamp?)?.toDate(),
      officerNote: data['officerNote'],
      reporterUid: data['reporterUid'],
    );
  }

  /// Konversi ReportModel menjadi Map untuk disimpan ke Firestore.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'completionImageUrl': completionImageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'status': status.toLowerCase(),
      'createdAt': Timestamp.fromDate(createdAt),
      'officerNote': officerNote,
      'reporterUid': reporterUid,
    };

    // hanya simpan handledAt jika tidak null
    if (handledAt != null) {
      map['handledAt'] = Timestamp.fromDate(handledAt!);
    }

    return map;
  }
}
