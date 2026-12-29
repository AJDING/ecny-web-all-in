# Who is where in a course: one row per registered person, plus summary counts.
# Used by Admin → Insights (all courses) and Admin → Course progress (one course).
class CourseProgress
  Row = Struct.new(:user, :enrollment, :percent, :status, :last_active_at, keyword_init: true)

  attr_reader :course

  def initialize(course)
    @course = course
  end

  def rows
    @rows ||= course.enrollments.includes(:user).map do |e|
      pct = course.steps.any? ? course.pathway_for(e.user).percent : 0
      status = if e.completed? || pct >= 100 then :completed
               elsif e.started? then :in_progress
               else :registered end
      Row.new(user: e.user, enrollment: e, percent: pct, status: status, last_active_at: e.last_activity_at || e.registered_at)
    end.sort_by { |r| [-r.percent, r.user.last_name.to_s] }
  end

  def registered  = rows.size
  def started     = rows.count { |r| r.status != :registered }
  def completed   = rows.count { |r| r.status == :completed }
  def in_progress = rows.count { |r| r.status == :in_progress }
  def average_percent = rows.empty? ? 0 : (rows.sum(&:percent).to_f / rows.size).round
  def active_last_30  = rows.count { |r| r.last_active_at && r.last_active_at > 30.days.ago }
  # Started but nothing done in 14+ days — the people most worth a personal check-in.
  def stalled = rows.select { |r| r.status == :in_progress && r.last_active_at < 14.days.ago }
end
