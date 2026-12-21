import 'package:bloc_test/bloc_test.dart';
import 'package:latih_tryout/data/repositories/auth_repository.dart';
import 'package:latih_tryout/data/repositories/exam_session_repository.dart';
import 'package:latih_tryout/data/repositories/skd_repository.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSkdRepository extends Mock implements SkdRepository {}

class MockExamSessionRepository extends Mock implements ExamSessionRepository {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}
