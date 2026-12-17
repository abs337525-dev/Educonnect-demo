-- Cross-institute relationship integrity.
-- Test on a disposable Supabase project before production application.
-- Preserve the delete semantics of the existing single-column foreign keys.

begin;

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

alter table public.attendance
  add constraint attendance_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) on delete cascade not valid;

alter table public.fee_records
  add constraint fee_records_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) on delete cascade not valid;

alter table public.assessment_results
  add constraint assessment_results_same_institute_assessment_fk
  foreign key (institute_id, assessment_id)
  references public.assessments (institute_id, id) on delete cascade not valid;

alter table public.assessment_results
  add constraint assessment_results_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) on delete cascade not valid;

alter table public.course_lessons
  add constraint course_lessons_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) on delete cascade not valid;

alter table public.course_enrollments
  add constraint course_enrollments_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) on delete cascade not valid;

alter table public.course_enrollments
  add constraint course_enrollments_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) on delete cascade not valid;

alter table public.course_orders
  add constraint course_orders_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) on delete restrict not valid;

alter table public.course_access_grants
  add constraint course_access_grants_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) on delete cascade not valid;

-- PostgreSQL 17 supports a column list for SET NULL. Preserve institute_id
-- while clearing only the optional order_id when an order is deleted.
alter table public.course_access_grants
  add constraint course_access_grants_same_institute_order_fk
  foreign key (institute_id, order_id)
  references public.course_orders (institute_id, id)
  on delete set null (order_id) not valid;

alter table public.course_lesson_progress
  add constraint course_progress_same_institute_course_fk
  foreign key (institute_id, course_id)
  references public.courses (institute_id, id) on delete cascade not valid;

alter table public.course_lesson_progress
  add constraint course_progress_same_course_lesson_fk
  foreign key (institute_id, course_id, lesson_id)
  references public.course_lessons (institute_id, course_id, id)
  on delete cascade not valid;

alter table public.student_portal_links
  add constraint portal_links_same_institute_student_fk
  foreign key (institute_id, student_id)
  references public.students (institute_id, id) on delete cascade not valid;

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
