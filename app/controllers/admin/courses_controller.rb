# Admin → Insights → one course: everyone registered, the course averages, and its questionnaire results.
class Admin::CoursesController < Admin::BaseController
  def show
    @course   = Course.includes(steps: [:lessons, :assessments]).find_by!(slug: params[:id])
    @progress = CourseProgress.new(@course)
    @overall_avg = InsightMetrics.avg_i(Course.listed.includes(steps: [:lessons, :assessments]).flat_map { |c| CourseProgress.new(c).rows.map(&:percent) })
  end
end
