# Admin → Course progress: where every registered person is in one course.
class Admin::CoursesController < Admin::BaseController
  def show
    @course   = Course.find_by!(slug: params[:id])
    @progress = CourseProgress.new(@course)
  end
end
