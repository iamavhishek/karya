part of 'member_bloc.dart';

final class MemberState extends Equatable implements HasMutationResult {
  const MemberState({
    this.loaded = false,
    this.directory = const MemberDirectory(),
    this.result,
  });

  final bool loaded;
  final MemberDirectory directory;
  @override
  final MutationResult? result;

  List<Member> get members => directory.members;
  Member? get me => directory.me;

  @override
  List<Object?> get props => [loaded, directory, result];
}
