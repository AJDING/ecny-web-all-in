# Preview every email locally: run bin/dev, then open http://localhost:3000/rails/mailers
# Uses the first user/enrollment in your local database. Add ?stage=1m etc. to change the reminder stage.
class AllInMailerPreview < ActionMailer::Preview
  def welcome = AllInMailer.welcome(User.first)
  def reminder_generic = AllInMailer.reminder(User.first, params[:stage] || "7d")
  def reminder_tailored
    user = User.joins(:assessment_results).distinct.first || User.first
    AllInMailer.reminder(user, params[:stage] || "1m")
  end
end

class CourseMailerPreview < ActionMailer::Preview
  def registered = CourseMailer.registered(enrollment)
  def reminder   = CourseMailer.reminder(enrollment, params[:stage] || "1m")

  private

  def enrollment
    Enrollment.first || Enrollment.new(user: User.first, course: Course.intro, registered_at: Time.current, started_at: 3.days.ago)
  end
end
