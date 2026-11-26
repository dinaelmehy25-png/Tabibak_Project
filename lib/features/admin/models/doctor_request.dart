/// Review state of a doctor's sign-up request.
///
/// PROPOSED mapping to Firestore (not approved, not applied anywhere):
///   pending  -> isApproved == false and no rejection marker
///   approved -> isApproved == true
///   rejected -> isApproved == false and reviewStatus 'rejected' + reason
///   suspended -> isApproved == false and reviewStatus 'suspended' + reason
///                (an accepted doctor stopped by the admin, reversible)
enum DoctorRequestStatus { pending, approved, rejected, suspended }

/// What the admin screens need from a doctor's users/{uid} document.
/// Field names match the existing UserModel (name, email, specialty, degree,
/// licenseNumber, yearsOfExperience, syndicateCardUrl, createdAt in ms).
class DoctorRequest {
  const DoctorRequest({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
    this.status = DoctorRequestStatus.pending,
    this.specialty,
    this.degree,
    this.licenseNumber,
    this.yearsOfExperience,
    this.syndicateCardUrl,
    this.rejectionReason,
  });

  // rejectionReason holds the reason for both rejection and suspension
  // (same Firestore field, so the existing rules fields stay the same).

  final String uid;
  final String name;
  final String email;
  final int createdAt;
  final DoctorRequestStatus status;
  final String? specialty;
  final String? degree;
  final String? licenseNumber;
  final int? yearsOfExperience;
  final String? syndicateCardUrl;
  final String? rejectionReason;

  DoctorRequest copyWith({
    DoctorRequestStatus? status,
    String? rejectionReason,
    bool clearRejectionReason = false,
  }) =>
      DoctorRequest(
        uid: uid,
        name: name,
        email: email,
        createdAt: createdAt,
        status: status ?? this.status,
        specialty: specialty,
        degree: degree,
        licenseNumber: licenseNumber,
        yearsOfExperience: yearsOfExperience,
        syndicateCardUrl: syndicateCardUrl,
        rejectionReason:
        clearRejectionReason ? null : (rejectionReason ?? this.rejectionReason),
      );
}
