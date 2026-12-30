class AssessmentsController < ApplicationController
  include RequiresIntroEnrollment
  skip_before_action :require_intro_enrollment, only: %i[plan results]
  before_action :set_assessment, only: %i[show create results]
  before_action :require_unlocked, only: %i[show create]

  def index
    redirect_to course_page
  end

  def show
    @questions = @assessment.questions
    @existing  = current_user.result_for(@assessment)
  end

  def create
    result = AssessmentResult.build_from(user: current_user, assessment: @assessment, answers: params.fetch(:answers, {}).to_unsafe_h)
    existed = result.persisted? && result.completed_at_was.present?
    if result.complete? && result.save
      current_user.assessment_results.reset
      current_user.enrollment_for(pathway.course)&.mark_completed! if pathway.reload_if_possible.complete?
      redirect_to results_assessment_path(@assessment), notice: (existed ? "Your #{@assessment.title} answers were updated." : "#{@assessment.title} complete.")
    else
      @questions = @assessment.questions
      @existing  = result
      flash.now[:alert] = "Answer every question to see your results."
      render :show, status: :unprocessable_entity
    end
  end

  def results
    @result = current_user.result_for(@assessment)
    redirect_to assessment_path(@assessment) and return unless @result&.complete?
    @ranked = @assessment.ranked(@result)
  end

  # Personal Ministry Plan — every completed result on one page.
  def plan
    @results = current_user.assessment_results.includes(:assessment).select(&:complete?)
      .sort_by { |r| r.assessment.position }
  end

  private

  # The assessments live in "Your Design: Gifted to Serve" (falls back to Intro before that course exists).
  def enrollment_course = Course.second_steps || Course.intro
  def pathway           = @course_pathway ||= enrollment_course.pathway_for(current_user)
  def course_page       = enrollment_course&.second_steps? ? course_path(enrollment_course) : intro_course_path
  helper_method :course_page

  def set_assessment
    @assessment = Assessment.find_by_param!(params[:id])
  end

  def require_unlocked
    return if current_user.admin?
    return if pathway.assessment_unlocked?(@assessment)
    redirect_to course_page, alert: "Finish the videos to unlock the assessments."
  end
end
