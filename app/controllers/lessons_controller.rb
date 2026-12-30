class LessonsController < ApplicationController
  include RequiresIntroEnrollment
  before_action :set_lesson
  before_action :require_unlocked

  def show
    @index    = pathway.lessons.index { |l| l.id == @lesson.id } + 1
    @total    = pathway.lessons_total
    @previous = pathway.previous_lesson(@lesson)
    @next     = pathway.next_lesson_after(@lesson)
    @complete = current_user.completed?(@lesson)
  end

  # POST /lessons/:slug/complete — called by the Vimeo "ended" event (video) or the Next button (text).
  def complete
    LessonCompletion.find_or_create_by!(user: current_user, lesson: @lesson)
    pathway.reload_if_possible
    Appointment.find_or_create_by!(user: current_user) if pathway.meet_unlocked?   # shows in Admin → RSVPs as "unlocked"
    next_lesson = pathway.next_lesson_after(@lesson)
    respond_to do |format|
      format.json { render json: { ok: true, next_url: next_lesson ? lesson_path(next_lesson) : intro_course_path } }
      format.html { redirect_to next_lesson ? lesson_path(next_lesson) : intro_course_path, status: :see_other }
    end
  end

  private

  def set_lesson
    @lesson = Lesson.published.find_by_param!(params[:id])
  end

  def require_unlocked
    return if current_user.admin?
    return if pathway.lesson_unlocked?(@lesson)
    redirect_to intro_course_path, alert: "Finish the previous lessons to unlock this one."
  end
end
