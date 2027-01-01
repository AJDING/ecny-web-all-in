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

  CORE_KEYS = (SelfCheck::DAILY + SelfCheck::WEEKLY).select(&:core?).map(&:key).freeze

  # Each participant's most recent check-in of each kind (their current picture).
  def latest_entries = recent.group_by { |e| [e.user_id, e.kind] }.values.map { |es| es.max_by(&:period_on) }

  # Support & connection (weighted): share of people whose latest check-ins answered "Yes" to every
  # core support question they were asked. nil under MIN_GROUP people, to protect privacy.
  def supported_share
    return nil unless enough_for_topics?
    by_user = latest_entries.group_by(&:user_id)
    ok = by_user.count { |_, es| es.all? { |e| e.questions.select { |q| q.core? && e.answers.key?(q.key) }.all? { |q| e.yes?(q.key) } } }
    InsightMetrics.pct(ok, by_user.size)
  end

  # How many people said they're open to community / a spiritual father / a spiritual mother
  # (anonymous; counts under MIN_GROUP show as nil = "fewer than 5").
  def openness
    return [] unless enough_for_topics?
    SelfCheck.follow_ups("weekly").map do |f|
      n = latest_entries.select { |e| e.answers[f.key] == true }.map(&:user_id).uniq.size
      [f.topic, n >= MIN_GROUP ? n : nil]
    end
  end

  # Church-level ideas for the two most common topics (only once there's enough data).
  def recommendations
    ideas = topics.select { |_, n| n }.first(2).map { |a, _| [a, SelfCheck::AREAS[a][:church_idea]] }
    if (s = supported_share) && s < 70 && ideas.none? { |a, _| a == "people" }
      ideas.unshift(["people", SelfCheck::AREAS["people"][:church_idea]])
    end
    ideas
  end
end
