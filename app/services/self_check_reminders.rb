# Soul Check reminder emails, sent by the evening run of the daily cron (6pm Eastern).
#   weekly — Sundays, to anyone in Soul Check who hasn't done this week's reflection (unless set to "off")
#   daily  — other days, to people set to "daily" who haven't checked in today
# At most one Soul Check email per person per day.
class SelfCheckReminders
  def self.run!(today: Date.current, dry_run: false)
    course = Course.self_check or return {}
    sent = Hash.new(0)
    users = User.joins(:enrollments).where(enrollments: { course_id: course.id }).where.not(self_check_reminders: "off")
    users.find_each do |u|
      kind = due_kind(u, today) or next
      sent[kind] += 1
      next if dry_run
      SelfCheckMailer.reminder(u, kind).deliver_later
      u.update_column(kind == "weekly" ? :self_check_weekly_reminded_on : :self_check_daily_reminded_on, today)
    end
    sent
  end

  def self.due_kind(user, today)
    return nil if user.self_check_daily_reminded_on == today || user.self_check_weekly_reminded_on == today
    if today.sunday? && !user.self_check_entries.weekly.exists?(period_on: SelfCheck.period_for("weekly", today))
      "weekly"
    elsif user.self_check_reminders == "daily" && !user.self_check_entries.daily.exists?(period_on: today)
      "daily"
    end
  end
end
