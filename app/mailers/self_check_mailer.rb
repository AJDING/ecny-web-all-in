class SelfCheckMailer < ApplicationMailer
  def reminder(user, kind)
    @user = user
    @kind = kind
    @truth = SelfCheck.truth_for(Date.current)
    @cta_url = app_url("/soul-check/#{kind}")
    @settings_url = app_url("/account/settings")
    @unsubscribe_url = app_url("/email/unsubscribe?token=#{user.unsubscribe_token}&kind=soul_check")
    subject = kind == "weekly" ? "Your weekly Soul Check (#{SelfCheck.minutes('weekly')} minutes)" : "Today's Soul Check (#{SelfCheck.minutes('daily')} minutes)"
    mail to: user.email, subject: subject
  end
end
