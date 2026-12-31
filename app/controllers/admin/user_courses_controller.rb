# Admin → Insights → one person in one course, compared with everyone in that course.
class Admin::UserCoursesController < Admin::BaseController
  def show
    @user   = User.find(params[:user_id])
    @course = Course.includes(steps: [:lessons, :assessments]).find_by_param!(params[:id])
    return redirect_to(admin_user_path(@user), notice: "Soul Check is private to each person, so it isn't shown per person.") if @course.self_check?
    @progress = CourseProgress.new(@course)
    @row = @progress.row_for(@user)
    return redirect_to(admin_user_path(@user), alert: "#{@user.first_name} isn't registered for #{@course.title}.") unless @row
    @lesson_done_at = @user.lesson_completions.where(lesson_id: @progress.lessons.map(&:id)).pluck(:lesson_id, :created_at).to_h
    @standing = CommunityStanding.new(@user, only: @progress.assessments).by_assessment
  end
end
