# Account-level emails: the welcome on sign-up, and the inactivity reminders.
class AllInMailer < ApplicationMailer
  def welcome(user)
    @user = user
    @intro = Course.intro
    @cta_url = app_url("/courses")
    mail to: user.email, subject: "Welcome to All In, #{user.first_name}"
  end

  # stage: a ReminderSchedule key ("7d", "14d", "1m", …). Tailored once they have assessment results (strengths, serve fits, growth areas).
  def reminder(user, stage)
    @user  = user
    @stage = stage
    @copy  = ReminderCopy.account(stage)
    @intro = Course.intro
    @tailored = user.strengths.any?   # they have at least one Your Design assessment result
    @strengths   = @tailored ? user.strengths : []
    @growth      = @tailored ? user.growth_areas : []
    @other_courses = Course.listed.where(status: "open").where.not(slug: Course::INTRO_SLUG).limit(3).to_a
    @cta_url = app_url("/")
    @unsubscribe_url = app_url("/email/unsubscribe?token=#{user.unsubscribe_token}")
    mail to: user.email, subject: @copy[:subject].call(user)
  end
end
