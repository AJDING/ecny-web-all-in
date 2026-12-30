class CoursesController < ApplicationController
  skip_before_action :authenticate_user!, only: :index
  def index
    @courses = Course.listed.includes(steps: [:lessons, :assessments]).to_a
  end

  # A course's page. Intro has its pathway screen (My Progress); Soul Check has its own page.
  def show
    @course = Course.listed.find_by!(slug: params[:id])
    return redirect_to(courses_path, alert: @course.unlock_message) if @course.locked_for?(current_user)
    enrollment = current_user.enrollment_for(@course)
    enrollment ||= Enrollment.enroll!(current_user, @course) if @course.open? && !@course.paid?   # free: no Register step
    return redirect_to courses_path, alert: "Register for #{@course.title} to begin." unless enrollment || current_user.admin?
    enrollment&.mark_started!
    return redirect_to my_progress_path if @course.intro?
    return redirect_to self_check_path if @course.self_check?
    @pathway = @course.pathway_for(current_user)
    render "progress/show" if @course.steps.any?
  end
end
