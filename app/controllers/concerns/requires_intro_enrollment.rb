# Intro's lessons, assessments, gathering and progress pages are for people who've registered.
# Admins always get through. Opening any of these counts as starting the course.
module RequiresIntroEnrollment
  extend ActiveSupport::Concern

  included do
    before_action :require_intro_enrollment
  end

  private

  def require_intro_enrollment
    return if current_user.admin?
    intro = Course.intro
    enrollment = current_user.enrollment_for(intro)
    if enrollment
      enrollment.mark_started!
    else
      redirect_to courses_path, alert: "Register for #{intro&.title || 'Intro'} to begin."
    end
  end
end
