# Admin view of serve-team fits across a group of people (everyone, or one course).
class ServeTeamInsights
  Row = Struct.new(:team, :avg, :people_count, :recommended, keyword_init: true)   # recommended: [[user, fit], ...]

  def initialize(user_ids: nil)
    rs = AssessmentResult.where.not(completed_at: nil).includes(:user)
    rs = rs.where(user_id: user_ids) if user_ids
    @by_user = rs.group_by(&:user)
  end

  # { user => [Fit, ...] }
  def fits_by_user = @fits_by_user ||= @by_user.transform_values { |results| ServeTeams.fits(ServeTeams.scores_from(results)) }

  def people = fits_by_user.size

  # Church (or course) average fit per team: { team_key => avg }
  def averages
    @averages ||= ServeTeams::TEAMS.to_h do |t|
      vals = fits_by_user.values.filter_map { |fs| fs.find { |f| f.team.key == t.key }&.score }
      [t.key, InsightMetrics.avg_i(vals)]
    end
  end

  def rows
    @rows ||= ServeTeams::TEAMS.map do |t|
      rec = fits_by_user.filter_map { |u, fs| (f = fs.find { |x| x.team.key == t.key }) && f.tier == :high ? [u, f.score] : nil }
                        .sort_by { |u, s| [-s, u.last_name.to_s] }
      Row.new(team: t, avg: averages[t.key], people_count: fits_by_user.size, recommended: rec)
    end.sort_by { |r| -r.recommended.size }
  end
end
