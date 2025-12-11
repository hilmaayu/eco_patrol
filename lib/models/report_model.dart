import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String? id;
  final String title;
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String status;
  final DateTime createdAt;
  final String? officerNote;
  final String? reporterUid;

  ReportModel({
    this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdAt,
    this.officerNote,
    this.reporterUid,
  });

  factory ReportModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    final rawStatus = data['status'] ?? 'pending';

    return ReportModel(
      id: snapshot.id,
      title: data['title'] ?? 'Judul Tidak Ada',
      description: data['description'] ?? 'Deskripsi tidak tersedia.',
      imageUrl: data['imageUrl'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      status: rawStatus.toString().toLowerCase(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      officerNote: data['officerNote'],
      reporterUid: data['reporterUid'],
    );
  }

  /// Konversi ReportModel menjadi Map untuk disimpan ke Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'status': status.toLowerCase(),
      'createdAt': Timestamp.fromDate(createdAt),
      'officerNote': officerNote,
      'reporterUid': reporterUid,
    };
  }
}
