part of 'edit_doctor_profile_cubit.dart';

enum ProfileStatus { initial, loading, ready, failure }

class EditDoctorProfileState extends Equatable {
  const EditDoctorProfileState({
    this.status = ProfileStatus.initial,
    this.saved,
    this.draft,
    this.saving = false,
    this.formVersion = 0,
    this.photo,
    this.photoVersion = 0,
    this.savedPhotoVersion = 0,
    this.message,
    this.messageId = 0,
    this.isArabic = true,
  });

  final ProfileStatus status;

  /// Last version stored in Hive.
  final DoctorProfileModel? saved;

  /// What the form shows now (saved + the user's edits).
  final DoctorProfileModel? draft;

  final bool saving;

  /// Bumped on cancel so the screen rebuilds its fields with the draft values.
  final int formVersion;

  /// Profile photo shown now (bytes stored in Hive under `photo:<id>`).
  /// It is NOT in [props] (comparing bytes is slow): [photoVersion] is.
  final Uint8List? photo;
  final int photoVersion;
  final int savedPhotoVersion;

  /// One-shot text for a SnackBar. [messageId] makes equal texts fire again.
  final String? message;
  final int messageId;

  /// شكل فقط حاليا: true = عربي
  final bool isArabic;

  bool get changed => saved != draft || photoVersion != savedPhotoVersion;

  EditDoctorProfileState copyWith({
    ProfileStatus? status,
    DoctorProfileModel? saved,
    DoctorProfileModel? draft,
    bool? saving,
    int? formVersion,
    Uint8List? photo,
    bool clearPhoto = false,
    int? photoVersion,
    int? savedPhotoVersion,
    String? message,
    int? messageId,
    bool? isArabic,
  }) {
    return EditDoctorProfileState(
      status: status ?? this.status,
      saved: saved ?? this.saved,
      draft: draft ?? this.draft,
      saving: saving ?? this.saving,
      formVersion: formVersion ?? this.formVersion,
      photo: clearPhoto ? null : (photo ?? this.photo),
      photoVersion: photoVersion ?? this.photoVersion,
      savedPhotoVersion: savedPhotoVersion ?? this.savedPhotoVersion,
      message: message ?? this.message,
      messageId: messageId ?? this.messageId,
      isArabic: isArabic ?? this.isArabic,
    );
  }

  @override
  List<Object?> get props => [
        status,
        saved,
        draft,
        saving,
        formVersion,
        photoVersion,
        savedPhotoVersion,
        message,
        messageId,
        isArabic,
      ];
}