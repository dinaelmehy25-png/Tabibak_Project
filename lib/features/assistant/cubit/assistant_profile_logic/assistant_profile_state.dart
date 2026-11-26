 part of 'assistant_profile_cubit.dart';

sealed class AssistantProfileState extends Equatable {
  const AssistantProfileState();

  @override
  List<Object?> get props => [];
}

final class AssistantProfileLoading extends AssistantProfileState {
  const AssistantProfileLoading();
}

final class AssistantProfileLoaded extends AssistantProfileState {
  const AssistantProfileLoaded({
    required this.profile,
    this.editing = false,
    this.saving = false,
  });

  final AssistantProfileModel profile;
  final bool editing;
  final bool saving;

  AssistantProfileLoaded copyWith({
    AssistantProfileModel? profile,
    bool? editing,
    bool? saving,
  }) =>
      AssistantProfileLoaded(
        profile: profile ?? this.profile,
        editing: editing ?? this.editing,
        saving: saving ?? this.saving,
      );

  @override
  List<Object?> get props => [profile, editing, saving];
}
