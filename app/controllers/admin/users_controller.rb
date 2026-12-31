require "csv"

class Admin::UsersController < Admin::BaseController
  def index
    @users = User.order(created_at: :desc)
    @users = @users.where("email ILIKE :q OR first_name ILIKE :q OR last_name ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @page  = [params[:page].to_i, 1].max
    @per   = 50
    @total = @users.count
    @users = @users.includes(enrollments: { course: { steps: [:lessons, :assessments] } }).offset((@page - 1) * @per).limit(@per)

    respond_to do |format|
      format.html
      format.csv do
        courses = Course.listed.to_a
        rows = User.order(:created_at).includes(:enrollments).map do |u|
          per_course = courses.map { |c| c.self_check? ? "private" : ((e = u.enrollment_for(c)) ? "#{c.pathway_for(u).percent}%#{' (done)' if e.completed?}" : "not registered") }
          [u.first_name, u.last_name, u.email, u.phone, u.created_at.to_date, *per_course,
           u.appointment&.status,
           u.strengths.map { |a, top| "#{a.title}: #{top.map(&:first).join('/')}" }.join(" | "),
           u.growth_areas.map { |a, cats| "#{a.title}: #{cats.join('/')}" }.join(" | ")]
        end
        csv = (["First", "Last", "Email", "Phone", "Joined", *courses.map(&:title), "Gathering RSVP", "Strengths", "Learn more"].to_csv +
               rows.map(&:to_csv).join)
        send_data csv, filename: "all-in-people-#{Date.current}.csv"
      end
    end
  end

  # Person insights: this person across all of All In, compared with everyone.
  def show
    @user     = User.find(params[:id])
    @overall  = OverallMetrics.new
    @courses  = @user.enrollments.includes(:course).sort_by { |e| e.course.position.to_i }.map do |e|
      cp = @overall.courses.find { |c| c.course.id == e.course_id } || CourseProgress.new(e.course)
      [e.course, cp, cp.row_for(@user)]
    end.select { |c, _, row| row && !c.self_check? }   # Soul Check is private: never shown per person
    rows = @courses.map(&:last)
    @mine = {
      registered:   rows.size,
      completed:    rows.count { |r| r.status == :completed },
      avg_progress: InsightMetrics.avg_i(rows.map(&:percent)),
      avg_days:     InsightMetrics.avg_1(rows.map(&:days_to_complete)),
      videos:       @user.lesson_completions.joins(:lesson).merge(Lesson.published).count,
      assessments:  @user.assessment_results.where.not(completed_at: nil).count,
      visit_days:   @overall.visit_days[@user.id].to_i,
    }
    @prayers  = @user.self_check_entries.shared_prayers.recent_first.limit(20)   # only requests they chose to share
    @standing = CommunityStanding.new(@user).by_assessment
    @serve_fits = ServeTeams.fits_for(@user)
    @serve_avgs = ServeTeamInsights.new.averages
    @notes    = @user.admin_notes.includes(:author).recent_first
  end
end
