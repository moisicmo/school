import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';

class ProfileArgs {
  const ProfileArgs({required this.overview, required this.avatarColors});

  final ParentOverview? overview;
  final List<AvatarColors> avatarColors;
}
