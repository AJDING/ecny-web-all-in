# Personal metrics for the home dashboard: how often someone visits, how active they are,
# and where they are in each course. All derived from user_visits plus the timestamps on
# lesson completions, assessment results, growth interests and RSVPs.
class UserActivity
  WEEKS = 8

  def initialize(user, today: Time.zone.today)
    @user  = user
    @today = today
  end

  def visits = @visits ||= @user.user_visits.where(visited_on: (@today - (WEEKS * 7 - 1))..@today).order(:visited_on).to_a

  def days_active_last_30 = visits.count { |v| v.visited_on > @today - 30 }
  def visits_last_30      = visits.select { |v| v.visited_on > @today - 30 }.sum(&:sessions)
  def visits_this_week    = visits.select { |v| v.visited_on >= @today.beginning_of_week }.sum(&:sessions)
  def last_visit_at       = @user.user_visits.maximum(:last_seen_at)
  def member_since        = @user.created_at.to_date

  # Consecutive days with a visit, ending today (or yesterday, so the streak survives until tonight).
  def streak
    days = @user.user_visits.where(visited_on: ..@today).order(visited_on: :desc).limit(400).pluck(:visited_on)
    return 0 if days.empty? || days.first < @today - 1
    count = 1
    days.each_cons(2) { |a, b| break unless a - 1 == b; count += 1 }
    count
  end

  # Things done on the site (lesson finished, assessment completed, growth area chosen, RSVP).
  def events
    @events ||= begin
      since = (@today - (WEEKS * 7 - 1)).beginning_of_day
      @user.lesson_completions.where(created_at: since..).pluck(:created_at) +
        @user.assessment_results.where(completed_at: since..).pluck(:completed_at) +
        @user.growth_interests.where(created_at: since..).pluck(:created_at) +
        @user.self_check_entries.where(created_at: since..).pluck(:created_at) +
        Appointment.where(user: @user, status: %w[scheduled completed], updated_at: since..).pluck(:updated_at)
    end
  end

  def actions_last_30 = events.count { |t| t.to_date > @today - 30 }

  # [{ label: "Nov 3", visits: n, actions: n }, …] oldest → newest, one per week.
  def weekly
    start = @today.beginning_of_week - (WEEKS - 1).weeks
    (0...WEEKS).map do |i|
      wk = start + i.weeks
      range = wk..(wk + 6)
      { label: wk.strftime("%b %-d"),
        visits: visits.select { |v| range.cover?(v.visited_on) }.sum(&:sessions),
        actions: events.count { |t| range.cover?(t.to_date) } }
    end
  end

  # Plain-language read of how often they come back.
  def frequency_label
    d = days_active_last_30
    if d >= 12 then "Most days"
    elsif d >= 4 then "About #{(d / 4.3).round.clamp(1, 7)}× a week"
    elsif d >= 1 then "#{d} day#{'s' unless d == 1} this month"
    else "New here"
    end
  end
end
