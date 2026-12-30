class Admin::AssessmentsController < Admin::BaseController
  def index
    @assessments = Assessment.ordered.includes(:questions)
  end

  def show
    @assessment = Assessment.find_by_param!(params[:id])
    @questions  = @assessment.questions
    @interest_counts = GrowthInterest.where(assessment: @assessment).group(:category).count
  end
end
