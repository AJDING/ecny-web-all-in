# Home dashboard: what All In is, the courses (up to five), and the person's own activity.
class HomeController < ApplicationController
  HOME_COURSE_LIMIT = 5
  skip_before_action :authenticate_user!   # guests see the courses, with Login / Register

  def show
    @courses       = Course.listed.includes(steps: [:lessons, :assessments]).limit(HOME_COURSE_LIMIT).to_a
    @courses_total = Course.listed.count
    @intro         = @courses.find(&:intro?) || Course.intro
    return unless user_signed_in?
    @intro_enrollment = current_user.enrollment_for(@intro)
    @next          = pathway.next_step if pathway.seeded? && @intro_enrollment
    @activity      = current_user.activity
  end
end
