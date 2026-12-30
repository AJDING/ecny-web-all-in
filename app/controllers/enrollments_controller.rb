# Registering for a course. Free courses don't need this (opening them registers you), but old links
# still work. Paid courses are refused until online payment is set up (the card shows a payment dialog).
class EnrollmentsController < ApplicationController
  def create
    course = Course.listed.find_by_param!(params[:course_id])
    return redirect_back(fallback_location: courses_path, alert: "#{course.title} isn't open for registration yet.") unless course.open?
    return redirect_back(fallback_location: courses_path, alert: "Online payment isn't available yet. Contact #{settings[:church_email]} to register for #{course.title}.") if course.paid?

    return redirect_back(fallback_location: courses_path, alert: course.unlock_message) if course.locked_for?(current_user)
    Enrollment.enroll!(current_user, course)
    redirect_to course_path(course)
  end
end
