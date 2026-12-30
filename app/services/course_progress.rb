# Everyone registered for one course, and the course's numbers. Used by every Insights level:
# overall (one per course), the course page, a person's page, and a person-in-a-course page.
class CourseProgress
  Row = Struct.new(:user, :enrollment, :pathway, :percent, :status, :last_active_at,
                   :lessons_done, :assessments_done, :days_to_complete, keyword_init: true)

  attr_reader :course

  def initialize(course)
    @course = course
  end

  def lessons     = @lessons ||= course.lessons
  def assessments = @assessments ||= course.assessments
  def gathering?  = course.gathering?

  def rows
    @rows ||= course.enrollments.includes(:user).map do |e|
      p   = course.pathway_for(e.user)
      pct = course.steps.any? ? p.percent : 0
      done = e.completed? || (course.steps.any? && p.complete?)
      status = if done then :completed elsif e.started? then :in_progress else :registered end
      days = done && e.completed_at ? ((e.completed_at - e.registered_at) / 1.day).round(1) : nil
      Row.new(user: e.user, enrollment: e, pathway: p, percent: pct, status: status,
              last_active_at: e.last_activity_at || e.registered_at,
              lessons_done: p.lessons_done, assessments_done: p.assessments_done, days_to_complete: days)
    end.sort_by { |r| [-r.percent, r.user.last_name.to_s] }
  end

  def row_for(user) = rows.find { |r| r.user.id == user.id }

  def registered  = rows.size
  def started     = rows.count { |r| r.status != :registered }
  def completed   = rows.count { |r| r.status == :completed }
  def in_progress = rows.count { |r| r.status == :in_progress }
  def not_started = registered - started

  def completion_rate      = InsightMetrics.pct(completed, registered)
  def average_percent      = InsightMetrics.avg_i(rows.map(&:percent)) || 0
  def avg_lessons_done     = InsightMetrics.avg_1(rows.map(&:lessons_done))
  def avg_assessments_done = InsightMetrics.avg_1(rows.map(&:assessments_done))
  def avg_days_to_complete = InsightMetrics.avg_1(rows.map(&:days_to_complete))
  def active_last_30       = rows.count { |r| r.last_active_at && r.last_active_at > 30.days.ago }
  def rsvps                = rows.count { |r| r.user.appointment&.scheduled? }

  # Started but nothing done in 14+ days — the people most worth a personal check-in.
  def stalled = rows.select { |r| r.status == :in_progress && r.last_active_at < 14.days.ago }

  def user_ids = rows.map { |r| r.user.id }

  # [[lesson, people who watched it, % of registered]]
  def lesson_rates
    counts = LessonCompletion.where(user_id: user_ids, lesson_id: lessons.map(&:id)).group(:lesson_id).count
    lessons.map { |l| [l, counts[l.id].to_i, InsightMetrics.pct(counts[l.id].to_i, registered)] }
  end

  # Completed results for this course's assessments by the people registered for it.
  def results
    @results ||= AssessmentResult.where(user_id: user_ids, assessment_id: assessments.map(&:id)).where.not(completed_at: nil).to_a
  end

  # [[assessment, people who finished it, % of registered]]
  def assessment_rates
    assessments.map { |a| n = results.count { |r| r.assessment_id == a.id }; [a, n, InsightMetrics.pct(n, registered)] }
  end

  # [[assessment, InsightMetrics.category_stats rows]]
  def category_tables = assessments.map { |a| [a, InsightMetrics.category_stats(a, results)] }
end
