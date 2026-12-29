# "Register" on a course card. Free courses register immediately and send a welcome-to-the-course
# email; paid courses are refused here until online payment is set up (the card shows a payment dialog).
class EnrollmentsController < ApplicationController
  def create
    course = Course.listed.find_by!(slug: params[:course_id])
    return redirect_back(fallback_location: courses_path, alert: "#{course.title} isn't open for registration yet.") unless course.open?
    return redirect_back(fallback_location: courses_path, alert: "Online payment isn't available yet. Contact #{settings[:church_email]} to register for #{course.title}.") if course.paid?

    enrollment = Enrollment.find_or_initialize_by(user: current_user, course: course)
    if enrollment.new_record?
      enrollment.registered_at = Time.current
      enrollment.save!
      CourseMailer.registered(enrollment).deliver_later
    end
    redirect_back fallback_location: courses_path, notice: "You're registered for #{course.title}. Press Start course when you're ready."
  end
end
