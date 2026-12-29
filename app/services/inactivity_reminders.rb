# Daily job (bin/rails all_in:send_reminders, run by a Render Cron Job).
#
# Two tracks, at most ONE email per person per day:
#   course  — they started a course and haven't done anything in it since; reminds them to continue.
#   account — no visits to All In at all; generic, or tailored to their results if Intro is complete.
# People with a course in progress get the course track instead of the account track.
#
# Stages are measured from the last activity ("anchor"). Only the highest stage reached is sent, once
# per anchor; when the person comes back, the anchor moves and the sequence starts again at 7 days.
class InactivityReminders
  STAGES = [
    ["7d", 7.days], ["14d", 14.days], ["1m", 1.month], ["2m", 2.months], ["4m", 4.months],
    ["6m", 6.months], ["9m", 9.months], ["11m", 11.months], ["12m", 12.months]
  ].freeze

  def self.run!(now: Time.current, dry_run: false) = new(now: now, dry_run: dry_run).run

  def initialize(now:, dry_run:)
    @now, @dry_run = now, dry_run
    @log = Hash.new(0)
  end

  def run
    User.where(email_reminders: true).includes(enrollments: { course: { steps: [:lessons, :assessments] } }).find_each do |user|
      next if user.reminder_deliveries.where(sent_at: @now.beginning_of_day..).exists?
      in_progress = user.enrollments.select { |e| e.in_progress? && e.course.open? }
      if in_progress.any?
        in_progress.each { |e| break if course_reminder(user, e) }
      else
        account_reminder(user)
      end
    rescue => e
      @log[:errors] += 1
      Rails.logger.error("[reminders] user #{user.id}: #{e.class}: #{e.message}")
    end
    Rails.logger.info("[reminders] #{@log.inspect}")
    @log
  end

  private

  def due_stage(anchor)
    STAGES.select { |_, wait| anchor + wait <= @now }.last&.first
  end

  def course_reminder(user, enrollment)
    anchor = enrollment.last_activity_at or return false
    stage  = due_stage(anchor) or return false
    return false if already_sent?(user, "course", enrollment.course_id, anchor, stage)
    deliver(user, "course", enrollment.course_id, anchor, stage) { CourseMailer.reminder(enrollment, stage) }
  end

  def account_reminder(user)
    anchor = user.last_active_at
    stage  = due_stage(anchor) or return false
    return false if already_sent?(user, "account", nil, anchor, stage)
    deliver(user, "account", nil, anchor, stage) { AllInMailer.reminder(user, stage) }
  end

  def already_sent?(user, track, course_id, anchor, stage)
    ReminderDelivery.exists?(user: user, track: track, course_id: course_id, anchor_at: anchor, stage: stage)
  end

  def deliver(user, track, course_id, anchor, stage)
    @log[:"#{track}_#{stage}"] += 1
    return true if @dry_run
    yield.deliver_now
    ReminderDelivery.create!(user: user, track: track, course_id: course_id, anchor_at: anchor, stage: stage, sent_at: @now)
    true
  end
end
