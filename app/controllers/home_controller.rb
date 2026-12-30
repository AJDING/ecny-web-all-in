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
    # "Pick up where you left off": the first course (in order) they're registered for and haven't finished.
    @next_course = @courses.find do |c|
      e = current_user.enrollment_for(c)
      e && !e.completed? && c.open? && c.steps.any? && !c.pathway_for(current_user).complete?
    end
    @next_course ||= @intro if @intro_enrollment && @intro&.steps&.any?
    @next = @next_course&.pathway_for(current_user)&.next_step
    @activity      = current_user.activity
  end
end
