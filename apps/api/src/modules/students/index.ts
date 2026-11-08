export { StudentsModule } from './students.module';
/** For modules that write records of a student (paper history, sessions, recitations). */
export { STUDENT_REPOSITORY, type StudentRepository } from './application/student.repository.port';
export { loadStudentForTeachingWrite } from './application/load-student';
export type { Student } from './domain/student';
