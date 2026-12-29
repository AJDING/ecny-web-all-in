# Course-level emails: welcome-to-the-course on registration, and "pick up where you left off" reminders.
class CourseMailer < ApplicationMailer
  def registered(enrollment)
    @enrollment = enrollment
    @user   = enrollment.user
    @course = enrollment.course
    @cta_url = app_url("/courses/#{@course.slug}")
    mail to: @user.email, subject: "You're registered: #{@course.title}"
  end

  def reminder(enrollment, stage)
    @enrollment = enrollment
    @user   = enrollment.user
    @course = enrollment.course
    @stage  = stage
    @copy   = ReminderCopy.course(stage)
    @early  = (ReminderSchedule.find(stage)&.duration || 1.month) < 1.month
    @pathway = @course.pathway_for(@user)
    @next    = @pathway.next_step if @pathway.seeded?
    @cta_url = app_url("/courses/#{@course.slug}")
    @unsubscribe_url = app_url("/email/unsubscribe?token=#{@user.unsubscribe_token}")
    mail to: @user.email, subject: @copy[:subject].call(@user, @course)
  end
end
