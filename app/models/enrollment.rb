class Enrollment < ApplicationRecord
  belongs_to :user
  belongs_to :course
  validates :course_id, uniqueness: { scope: :user_id }

  def started?   = started_at.present?
  def completed? = completed_at.present?
  def in_progress? = started? && !completed?

  # Registers (once) and sends the welcome-to-the-course email. Returns the enrollment.
  def self.enroll!(user, course, start: false)
    e = find_or_initialize_by(user: user, course: course)
    if e.new_record?
      e.registered_at = Time.current
      e.started_at = Time.current if start
      e.save!
      CourseMailer.registered(e).deliver_later
    end
    e
  rescue ActiveRecord::RecordNotUnique
    find_by!(user: user, course: course)
  end

  def mark_started!   = (update!(started_at: Time.current) unless started?)
  def mark_completed! = (update!(completed_at: Time.current) unless completed?)

  # Last time they did something in this course (opened it, finished a video, an assessment, RSVP'd).
  def last_activity_at
    lesson_ids = course.steps.flat_map { |s| s.lessons.map(&:id) }
    assessment_ids = course.steps.flat_map { |s| s.assessments.map(&:id) }
    [
      started_at,
      user.lesson_completions.where(lesson_id: lesson_ids).maximum(:created_at),
      user.assessment_results.where(assessment_id: assessment_ids).maximum(:updated_at),
      (course.intro? ? user.appointment&.updated_at : nil),
      (course.self_check? ? user.self_check_entries.maximum(:updated_at) : nil)
    ].compact.max
  end
end
