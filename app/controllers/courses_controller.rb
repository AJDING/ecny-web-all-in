class CoursesController < ApplicationController
  def index
    @courses = Course.listed.includes(steps: [:lessons, :assessments]).to_a
  end

  # A course's page. Intro already has its full pathway screen (My Progress), so it goes there.
  def show
    @course = Course.listed.find_by!(slug: params[:id])
    return redirect_to my_progress_path if @course.intro?
    @pathway = @course.pathway_for(current_user)
  end
end
