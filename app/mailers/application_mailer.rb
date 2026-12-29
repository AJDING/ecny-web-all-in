class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "All In <allin@encounterny.com>") },
          reply_to: -> { AllIn::SETTINGS[:church_email] }
  layout "mailer"
  helper :application

  private

  def app_url(path = "/") = "https://#{ENV.fetch('APP_HOST', 'allin.encounterny.com')}#{path}"
end
