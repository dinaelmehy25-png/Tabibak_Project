part of 'doctor_view_records_cubit.dart';

enum RecordsStatus { initial, loading, loaded, failure }

class DoctorViewRecordsState extends Equatable {
  const DoctorViewRecordsState({
    this.status = RecordsStatus.initial,
    this.patient,
    this.documents = const [],
    this.category = DocCategory.lab,
    this.openId,
    this.viewer,
    this.notes = const {},
    this.saved = const {},
    this.message,
    this.messageId = 0,
  });

  final RecordsStatus status;
  final PatientBriefModel? patient;
  final List<MedicalDocumentModel> documents;
  final DocCategory category;

  /// Id of the expanded document card (null = all collapsed).
  final int? openId;

  /// Document shown in the full-screen viewer (null = closed).
  final MedicalDocumentModel? viewer;

  final Map<int, String> notes;
  final Set<int> saved;

  /// One-shot text for a SnackBar. See [messageId].
  final String? message;
  final int messageId;

  List<MedicalDocumentModel> get visible =>
      documents.where((d) => d.category == category).toList();

  DoctorViewRecordsState copyWith({
    RecordsStatus? status,
    PatientBriefModel? patient,
    List<MedicalDocumentModel>? documents,
    DocCategory? category,
    int? openId,
    bool clearOpenId = false,
    MedicalDocumentModel? viewer,
    bool clearViewer = false,
    Map<int, String>? notes,
    Set<int>? saved,
    String? message,
    int? messageId,
  }) {
    return DoctorViewRecordsState(
      status: status ?? this.status,
      patient: patient ?? this.patient,
      documents: documents ?? this.documents,
      category: category ?? this.category,
      openId: clearOpenId ? null : (openId ?? this.openId),
      viewer: clearViewer ? null : (viewer ?? this.viewer),
      notes: notes ?? this.notes,
      saved: saved ?? this.saved,
      message: message ?? this.message,
      messageId: messageId ?? this.messageId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        patient,
        documents,
        category,
        openId,
        viewer,
        notes,
        saved,
        message,
        messageId,
      ];
}
