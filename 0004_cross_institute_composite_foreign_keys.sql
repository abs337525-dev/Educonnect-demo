-- Cross-institute relationship integrity.
-- Review and test on a disposable Supabase project before applying to production.
-- This migration intentionally does not change RLS policies or create sample data.

begin;

-- Candidate parent keys required by composite foreign keys.
alter table public.students
  add constraint students_institute_id_id_key unique (institute_id, id);
alter table public.assessments
  add constraint assessments_institute_id_id_key unique (institute_id, id);
alter table public.courses
  add constraint courses_institute_id_id_key unique (institute_id, id);
alter table public.course_orders
  add constraint course_orders_institute_id_id_key unique (institute_id, id);
alter table public.course_lessons
  add constraint course_lessons_institute_course_id_id_key unique (institute_id, course_id, id);

-- Student-owned records must point to a student in the same institute.
alter table public.attendance
  add constraint attendance_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) not valid;

alter table public.fee_records
  add constraint fee_records_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) not valid;

alter table public.assessment_results
  add constraint assessment_results_same_institute_assessment_fk
  foreign key (institute_id, assessment_id)
  references public.assessments (institute_id, id) not valid;

alter table public.assessment_results
  add constraint assessment_results_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) not valid;

-- Course records and enrollments must remain within one institute.
alter table public.course_lessons
  add constraint course_lessons_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) not valid;

alter table public.course_enrollments
  add constraint course_enrollments_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) not valid;

alter table public.course_enrollments
  add constraint course_enrollments_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) not valid;

alter table public.course_orders
  add constraint course_orders_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) not valid;

alter table public.course_access_grants
  add constraint course_access_grants_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) not valid;

alter table public.course_access_grants
  add constraint course_access_grants_same_institute_order_fk
  foreign key (institute_id, order_id)
  references public.course_orders (institute_id, id) not valid;

alter table public.course_lesson_progress
  add constraint course_progress_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) not valid;

alter table public.course_lesson_progress
  add constraint course_progress_same_course_lesson_fk
  foreign key (institute_id, course_id, lesson_id)
  references public.course_lessons (institute_id, course_id, id) not valid;

-- Portal relationships must reference a student in the same institute.
alter table public.student_portal_links
  add constraint portal_links_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) not valid;

-- Validate all newly added relationships before committing.
alter table public.attendance validate constraint attendance_same_institute_student_fk;
alter table public.fee_records validate constraint fee_records_same_institute_student_fk;
alter table public.assessment_results validate constraint assessment_results_same_institute_assessment_fk;
alter table public.assessment_results validate constraint assessment_results_same_institute_student_fk;
alter table public.course_lessons validate constraint course_lessons_same_institute_course_fk;
alter table public.course_enrollments validate constraint course_enrollments_same_institute_course_fk;
alter table public.course_enrollments validate constraint course_enrollments_same_institute_student_fk;
alter table public.course_orders validate constraint course_orders_same_institute_course_fk;
alter table public.course_access_grants validate constraint course_access_grants_same_institute_course_fk;
alter table public.course_access_grants validate constraint course_access_grants_same_institute_order_fk;
alter table public.course_lesson_progress validate constraint course_progress_same_institute_course_fk;
alter table public.course_lesson_progress validate constraint course_progress_same_course_lesson_fk;
alter table public.student_portal_links validate constraint portal_links_same_institute_student_fk;

commit;
