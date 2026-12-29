class CoursesController < ApplicationController
  skip_before_action :authenticate_user!, only: :index
  def index
    @courses = Course.listed.includes(steps: [:lessons, :assessments]).to_a
  end

  # A course's page. Intro already has its full pathway screen (My Progress), so it goes there.
  def show
    @course = Course.listed.find_by!(slug: params[:id])
    enrollment = current_user.enrollment_for(@course)
    return redirect_to courses_path, alert: "Register for #{@course.title} to begin." unless enrollment || current_user.admin?
    enrollment&.mark_started!
    return redirect_to my_progress_path if @course.intro?
    @pathway = @course.pathway_for(current_user)
  end
end
