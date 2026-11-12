// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers =
    (Serializers().toBuilder()
          ..add(AddAdminDto.serializer)
          ..add(AddAdminResponseDto.serializer)
          ..add(AddGuardianDto.serializer)
          ..add(AddGuardianResponseDto.serializer)
          ..add(AdminAccountDto.serializer)
          ..add(AdminAccountDtoRolesInner.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf1.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf1RoleEnum.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf2.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf2RoleEnum.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf3.serializer)
          ..add(AdminAccountDtoRolesInnerOneOf3RoleEnum.serializer)
          ..add(AdminAccountDtoRolesInnerOneOfRoleEnum.serializer)
          ..add(AdminDto.serializer)
          ..add(AdminMosqueStudentDto.serializer)
          ..add(AdminMosqueStudentDtoStatusEnum.serializer)
          ..add(AssignManagerDto.serializer)
          ..add(AssignTeacherDto.serializer)
          ..add(ChangePasswordDto.serializer)
          ..add(CircleDto.serializer)
          ..add(CircleDtoStatusEnum.serializer)
          ..add(CircleWithInviteDto.serializer)
          ..add(CirclesControllerInviteTeacher201Response.serializer)
          ..add(CorrectRecitationDto.serializer)
          ..add(CorrectRecitationDtoFrom.serializer)
          ..add(CorrectRecitationDtoGradeEnum.serializer)
          ..add(CorrectRecitationDtoMistakesInner.serializer)
          ..add(CorrectRecitationDtoMistakesInnerTypeEnum.serializer)
          ..add(CreateCircleDto.serializer)
          ..add(CreateMosqueDto.serializer)
          ..add(CreatePaperHistoryDto.serializer)
          ..add(CreatePaperHistoryDtoEntriesInner.serializer)
          ..add(CreatePaperHistoryDtoEntriesInnerKindEnum.serializer)
          ..add(CreatePaperHistoryResponseDto.serializer)
          ..add(CreateStudentDto.serializer)
          ..add(CreateStudentDtoGenderEnum.serializer)
          ..add(CreatedStudentResponseDto.serializer)
          ..add(CreatedStudentResponseDtoInvitesInner.serializer)
          ..add(ErrorResponseDto.serializer)
          ..add(ErrorResponseDtoError.serializer)
          ..add(HealthDto.serializer)
          ..add(HealthDtoStatusEnum.serializer)
          ..add(InviteWithheldDto.serializer)
          ..add(IssuedInviteDto.serializer)
          ..add(LoginDto.serializer)
          ..add(LogoutDto.serializer)
          ..add(MeResponseDto.serializer)
          ..add(MosqueDto.serializer)
          ..add(MosqueDtoStatusEnum.serializer)
          ..add(MosqueOverviewDto.serializer)
          ..add(MosqueOverviewDtoCirclesInner.serializer)
          ..add(MosqueWithInviteDto.serializer)
          ..add(MoveStudentDto.serializer)
          ..add(NeedsAttentionDto.serializer)
          ..add(NeedsAttentionDtoFrequentAbsencesInner.serializer)
          ..add(NeedsAttentionDtoMissedSessionsInner.serializer)
          ..add(NeedsAttentionDtoStudentsWithoutRecitationInner.serializer)
          ..add(OpenSessionDto.serializer)
          ..add(PaperHistoryEntryDto.serializer)
          ..add(PaperHistoryEntryDtoKindEnum.serializer)
          ..add(PaperHistoryEntryDtoStatusEnum.serializer)
          ..add(ReactivateStudentDto.serializer)
          ..add(RecitationDto.serializer)
          ..add(RecitationDtoGradeEnum.serializer)
          ..add(RecitationPageDto.serializer)
          ..add(RedeemInviteDto.serializer)
          ..add(RedeemTransferDto.serializer)
          ..add(RedeemTransferResponseDto.serializer)
          ..add(RefreshDto.serializer)
          ..add(RegisterDeviceDto.serializer)
          ..add(RegisterDeviceDtoPlatformEnum.serializer)
          ..add(RenameMosqueDto.serializer)
          ..add(ReplayedStudentResponseDto.serializer)
          ..add(ReplayedStudentResponseDtoInvitesInner.serializer)
          ..add(SaveAttendanceDto.serializer)
          ..add(SaveAttendanceDtoRecordsInner.serializer)
          ..add(SaveAttendanceDtoRecordsInnerStatusEnum.serializer)
          ..add(SaveAttendanceResponseDto.serializer)
          ..add(SaveAttendanceResponseDtoRecordsInner.serializer)
          ..add(SaveAttendanceResponseDtoRecordsInnerStatusEnum.serializer)
          ..add(SessionDto.serializer)
          ..add(SessionDtoKindEnum.serializer)
          ..add(StudentAttendanceEntryDto.serializer)
          ..add(StudentAttendanceEntryDtoKindEnum.serializer)
          ..add(StudentAttendanceEntryDtoStatusEnum.serializer)
          ..add(StudentDetailDto.serializer)
          ..add(StudentDetailDtoGenderEnum.serializer)
          ..add(StudentDetailDtoGuardiansInner.serializer)
          ..add(StudentDetailDtoStatusEnum.serializer)
          ..add(StudentDetailDtoViewEnum.serializer)
          ..add(StudentDto.serializer)
          ..add(StudentDtoGenderEnum.serializer)
          ..add(StudentDtoStatusEnum.serializer)
          ..add(StudentHistoryViewDto.serializer)
          ..add(StudentHistoryViewDtoStatusEnum.serializer)
          ..add(StudentHistoryViewDtoViewEnum.serializer)
          ..add(StudentProgressDto.serializer)
          ..add(StudentProgressDtoPagesEnum.serializer)
          ..add(StudentProgressDtoSources.serializer)
          ..add(StudentProgressDtoSurahsInner.serializer)
          ..add(StudentProgressDtoSurahsInnerStatusEnum.serializer)
          ..add(StudentsControllerGet200Response.serializer)
          ..add(SubmitRecitationDto.serializer)
          ..add(SubmitRecitationDtoGradeEnum.serializer)
          ..add(SyncAttendanceDto.serializer)
          ..add(SyncAttendanceDtoRecordsInner.serializer)
          ..add(SyncAttendanceDtoRecordsInnerStatusEnum.serializer)
          ..add(SyncAttendanceResponseDto.serializer)
          ..add(SyncAttendanceResponseDtoResultsInner.serializer)
          ..add(SyncAttendanceResponseDtoResultsInnerOutcomeEnum.serializer)
          ..add(SyncAttendanceResponseDtoStudentsInner.serializer)
          ..add(SyncAttendanceResponseDtoStudentsInnerStatusEnum.serializer)
          ..add(TodaySessionResponseDto.serializer)
          ..add(TokenPairDto.serializer)
          ..add(TransferCodeDto.serializer)
          ..add(UpdateCircleDto.serializer)
          ..add(UpdateMeDto.serializer)
          ..add(UpdateStudentDto.serializer)
          ..add(UpdateStudentDtoGenderEnum.serializer)
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(AddGuardianDto)]),
            () => ListBuilder<AddGuardianDto>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(AdminAccountDtoRolesInner),
            ]),
            () => ListBuilder<AdminAccountDtoRolesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(AdminAccountDtoRolesInner),
            ]),
            () => ListBuilder<AdminAccountDtoRolesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CorrectRecitationDtoMistakesInner),
            ]),
            () => ListBuilder<CorrectRecitationDtoMistakesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CorrectRecitationDtoMistakesInner),
            ]),
            () => ListBuilder<CorrectRecitationDtoMistakesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CorrectRecitationDtoMistakesInner),
            ]),
            () => ListBuilder<CorrectRecitationDtoMistakesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(int)]),
            () => ListBuilder<int>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CreatePaperHistoryDtoEntriesInner),
            ]),
            () => ListBuilder<CreatePaperHistoryDtoEntriesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CreatedStudentResponseDtoInvitesInner),
            ]),
            () => ListBuilder<CreatedStudentResponseDtoInvitesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(MosqueOverviewDtoCirclesInner),
            ]),
            () => ListBuilder<MosqueOverviewDtoCirclesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(NeedsAttentionDtoStudentsWithoutRecitationInner),
            ]),
            () =>
                ListBuilder<NeedsAttentionDtoStudentsWithoutRecitationInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(NeedsAttentionDtoFrequentAbsencesInner),
            ]),
            () => ListBuilder<NeedsAttentionDtoFrequentAbsencesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(NeedsAttentionDtoMissedSessionsInner),
            ]),
            () => ListBuilder<NeedsAttentionDtoMissedSessionsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(PaperHistoryEntryDto),
            ]),
            () => ListBuilder<PaperHistoryEntryDto>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(RecitationDto)]),
            () => ListBuilder<RecitationDto>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(ReplayedStudentResponseDtoInvitesInner),
            ]),
            () => ListBuilder<ReplayedStudentResponseDtoInvitesInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SaveAttendanceDtoRecordsInner),
            ]),
            () => ListBuilder<SaveAttendanceDtoRecordsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SaveAttendanceResponseDtoRecordsInner),
            ]),
            () => ListBuilder<SaveAttendanceResponseDtoRecordsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(StudentDetailDtoGuardiansInner),
            ]),
            () => ListBuilder<StudentDetailDtoGuardiansInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(StudentProgressDtoPagesEnum),
            ]),
            () => ListBuilder<StudentProgressDtoPagesEnum>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(StudentProgressDtoSurahsInner),
            ]),
            () => ListBuilder<StudentProgressDtoSurahsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SyncAttendanceDtoRecordsInner),
            ]),
            () => ListBuilder<SyncAttendanceDtoRecordsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SyncAttendanceResponseDtoStudentsInner),
            ]),
            () => ListBuilder<SyncAttendanceResponseDtoStudentsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SyncAttendanceResponseDtoStudentsInner),
            ]),
            () => ListBuilder<SyncAttendanceResponseDtoStudentsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(SyncAttendanceResponseDtoResultsInner),
            ]),
            () => ListBuilder<SyncAttendanceResponseDtoResultsInner>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(int)]),
            () => ListBuilder<int>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(int)]),
            () => ListBuilder<int>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(int)]),
            () => ListBuilder<int>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(num)]),
            () => ListBuilder<num>(),
          ))
        .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
