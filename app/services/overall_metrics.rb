# Admin → Insights (overall): everyone, across all of All In. A person's page compares against these.
class OverallMetrics
  attr_reader :courses

  def initialize
    @courses = Course.listed.includes(steps: [:lessons, :assessments]).map { |c| CourseProgress.new(c) }
  end

  def people        = @people ||= User.count
  def rows          = @rows ||= courses.flat_map(&:rows)            # one per registration
  def registered_people = rows.map { |r| r.user.id }.uniq.size
  def registrations = rows.size
  def completions   = rows.count { |r| r.status == :completed }
  def in_progress   = rows.count { |r| r.status == :in_progress }

  def completion_rate        = InsightMetrics.pct(completions, registrations)
  def avg_progress           = InsightMetrics.avg_i(rows.map(&:percent)) || 0
  def avg_days_to_complete   = InsightMetrics.avg_1(rows.map(&:days_to_complete))
  def avg_courses_per_person = per_person(registrations)
  def avg_completed_per_person = per_person(completions)

  def visit_days    = @visit_days ||= InsightMetrics.visit_days_by_user
  def active_30     = visit_days.size
  def avg_visit_days = per_person(visit_days.values.sum)

  def videos_watched  = @videos ||= LessonCompletion.joins(:lesson).merge(Lesson.published).count
  def avg_videos      = per_person(videos_watched)
  def results         = @results ||= AssessmentResult.where.not(completed_at: nil).to_a
  def assessments_done = results.size
  def avg_assessments = per_person(assessments_done)
  def rsvps           = Appointment.where(status: %w[scheduled completed]).count

  def self_check      = @self_check ||= SelfCheckInsights.new
  def avg_check_ins   = per_person(self_check.daily_count + self_check.weekly_count)   # last 30 days, per person
  def assessments     = @assessments ||= Assessment.ordered.to_a
  def category_tables = assessments.map { |a| [a, InsightMetrics.category_stats(a, results), results.count { |r| r.assessment_id == a.id }] }

  private

  def per_person(total) = people.zero? ? nil : (total.to_f / people).round(1)
end
