# How one person's assessment scores compare with everyone else who completed the same assessment.
# percentile = share of other people scoring lower (ties count half), so 90 means "higher than ~9 in 10".
class CommunityStanding
  Row = Struct.new(:category, :score, :average, :percentile, :rank, :pool, keyword_init: true)

  # only: limit to these assessments (e.g. one course's)
  def initialize(user, only: nil)
    @user = user
    @only = only&.map(&:id)
  end

  # [[assessment, [Row, …] sorted by the person's score high→low], …]
  def by_assessment
    @user.assessment_results.includes(:assessment).select(&:complete?)
         .select { |r| @only.nil? || @only.include?(r.assessment_id) }.sort_by { |r| r.assessment.position }.map do |mine|
      pool = AssessmentResult.where(assessment_id: mine.assessment_id).where.not(completed_at: nil).pluck(:user_id, :scores)
      others = pool.reject { |uid, _| uid == @user.id }
      rows = mine.assessment.categories.keys.filter_map do |cat|
        score = mine.scores[cat] or next
        all_scores   = pool.map { |_, s| s[cat] }.compact
        other_scores = others.map { |_, s| s[cat] }.compact
        pct = if other_scores.empty? then nil
              else ((other_scores.count { |x| x < score } + 0.5 * other_scores.count { |x| x == score }) * 100.0 / other_scores.size).round
              end
        Row.new(category: cat, score: score,
                average: all_scores.empty? ? score : (all_scores.sum.to_f / all_scores.size).round,
                percentile: pct, rank: all_scores.count { |x| x > score } + 1, pool: all_scores.size)
      end
      [mine.assessment, rows.sort_by { |r| -r.score }]
    end
  end
end
