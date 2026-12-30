# Course pages (lessons, assessments, gathering, Soul Check, progress) need a registration for that
# course. Free courses register people automatically the first time they open them; locked courses
# (prerequisites not done) send them back to Courses. Admins always get through.
# Controllers default to Intro; others override enrollment_course.
module RequiresIntroEnrollment
  extend ActiveSupport::Concern

  included do
    before_action :require_intro_enrollment
  end

  private

  def enrollment_course = Course.intro

  def require_intro_enrollment
    return if current_user.admin?
    course = enrollment_course
    return redirect_to(courses_path, alert: course.unlock_message) if course&.locked_for?(current_user)
    enrollment = current_user.enrollment_for(course)
    enrollment ||= Enrollment.enroll!(current_user, course) if course&.open? && !course.paid?
    if enrollment
      enrollment.mark_started!
    else
      redirect_to courses_path, alert: "Register for #{course&.title || 'this course'} to begin."
    end
  end
end
