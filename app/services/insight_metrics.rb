# Small shared formulas for Admin → Insights, so "average" means the same thing on every level:
#   overall (everyone) · one person · one course · one person in one course.
module InsightMetrics
  module_function

  def avg(values)
    values = values.compact
    values.empty? ? nil : values.sum.to_f / values.size
  end

  def avg_i(values) = avg(values)&.round
  def avg_1(values) = avg(values)&.round(1)
  def pct(part, whole) = whole.to_i.zero? ? nil : (part * 100.0 / whole).round

  # Days each person was on the site in the last 30 days: { user_id => days }
  def visit_days_by_user(since = 30.days.ago.to_date)
    UserVisit.where("visited_on >= ?", since).group(:user_id).count
  end

  # Per category of one assessment, across the given completed results:
  # average score, how many people scored it, how many have it as their #1, and the highest score.
  def category_stats(assessment, results)
    rs = results.select { |r| r.assessment_id == assessment.id }
    firsts = rs.map { |r| r.scores.max_by { |_, s| s.to_f }&.first }.tally
    assessment.categories.keys.map do |cat|
      vals = rs.filter_map { |r| r.scores[cat] }
      { category: cat, avg: avg_i(vals), n: vals.size, top_count: firsts[cat].to_i, high: vals.max }
    end.sort_by { |h| -(h[:avg] || -1) }
  end
end
