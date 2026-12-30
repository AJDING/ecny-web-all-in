# What admins can see about Soul Check: participation and ANONYMOUS encouragement topics only.
# Never anyone's answers. Topic counts appear only when at least MIN_GROUP people took part,
# and any topic with fewer than MIN_GROUP people is shown as "fewer than 5", so no one can be singled out.
class SelfCheckInsights
  MIN_GROUP = 5

  def initialize(user_ids: nil, since: 30.days.ago.to_date)
    @user_ids = user_ids
    @since = since
  end

  def scope
    s = SelfCheckEntry.all
    s = s.where(user_id: @user_ids) if @user_ids
    s
  end

  def recent         = @recent ||= scope.where("period_on >= ?", @since).to_a
  def participants   = recent.map(&:user_id).uniq.size
  def ever           = scope.distinct.count(:user_id)
  def daily_count    = recent.count { |e| e.kind == "daily" }
  def weekly_count   = recent.count { |e| e.kind == "weekly" }
  def avg_daily_per_participant
    return nil if participants.zero?
    (daily_count.to_f / participants).round(1)
  end
  def avg_weekly_per_participant
    return nil if participants.zero?
    (weekly_count.to_f / participants).round(1)
  end

  def enough_for_topics? = participants >= MIN_GROUP

  # [[area_key, people encouraged (Integer or nil when under MIN_GROUP)]], most common first.
  # "Encouraged" = they received at least one next step in that area in the last 30 days.
  def topics
    return [] unless enough_for_topics?
    by_area = Hash.new { |h, k| h[k] = Set.new }
    recent.each { |e| e.nudges.each { |q| by_area[q.area] << e.user_id } }
    SelfCheck::AREAS.keys.map { |a| n = by_area[a].size; [a, n >= MIN_GROUP ? n : nil, n] }
      .sort_by { |_, _, n| -n }.map { |a, shown, _| [a, shown] }
  end

  # Church-level ideas for the two most common topics (only once there's enough data).
  def recommendations
    topics.select { |_, n| n }.first(2).map { |a, _| [a, SelfCheck::AREAS[a][:church_idea]] }
  end
end
