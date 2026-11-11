import 'package:sunbula_api/sunbula_api.dart';

import '../domain/profile.dart';

/// The `GET /me` body as a [Profile]. The platform admin role has no home in
/// the app and is left out.
Profile profileFromMe(MeResponseDto me) => Profile(
  accountId: me.accountId,
  phone: me.phone,
  fullName: me.fullName,
  roles: [for (final role in me.roles) ?_roleOf(role.oneOf.value)],
);

AccountRole? _roleOf(Object? value) => switch (value) {
  AdminAccountDtoRolesInnerOneOf1(
    :final mosqueId,
    :final mosqueName,
    :final activeCircleCount,
    :final activeStudentCount,
  ) =>
    ManagerRole(
      mosqueId: mosqueId,
      mosqueName: mosqueName,
      activeCircleCount: activeCircleCount,
      activeStudentCount: activeStudentCount,
    ),
  AdminAccountDtoRolesInnerOneOf2(
    :final circleId,
    :final circleName,
    :final mosqueId,
    :final mosqueName,
    :final scheduleDays,
  ) =>
    TeacherRole(
      circleId: circleId,
      circleName: circleName,
      mosqueId: mosqueId,
      mosqueName: mosqueName,
      scheduleDays: List.unmodifiable(scheduleDays),
    ),
  AdminAccountDtoRolesInnerOneOf3(
    :final studentId,
    :final studentName,
    :final mosqueName,
  ) =>
    GuardianRole(
      studentId: studentId,
      studentName: studentName,
      mosqueName: mosqueName,
    ),
  // ADMIN, or a role this version of the app does not know yet.
  _ => null,
};
