# Soul Check: a two-minute daily check-in and a short weekly reflection (yes/no + optional written).
# Answers are private: only the person ever sees them. No scores; each "No" gets a gentle next step.
class SelfChecksController < ApplicationController
  include RequiresIntroEnrollment
  before_action :set_kind, only: %i[new create]

  def show
    @today        = Date.current
    @daily_today  = entry_for("daily", @today)
    @weekly_now   = entry_for("weekly", @today)
    @daily_recent = current_user.self_check_entries.daily.where(period_on: (@today - 13)..@today).index_by(&:period_on)
    weeks = (0..7).map { |i| SelfCheck.period_for("weekly", @today - (i * 7)) }.reverse
    @weekly_recent = current_user.self_check_entries.weekly.where(period_on: weeks).index_by(&:period_on)
    @weeks        = weeks
    @history      = current_user.self_check_entries.recent_first.limit(12)
    @days_this_month = current_user.self_check_entries.daily.where(period_on: @today.beginning_of_month..@today).count
    @streak       = daily_streak
    @weekly_total = current_user.self_check_entries.weekly.count
  end

  def new
    @entry = entry_for(@kind, Date.current) || current_user.self_check_entries.new(kind: @kind, period_on: SelfCheck.period_for(@kind))
  end

  def create
    period = SelfCheck.period_for(@kind)
    @entry = entry_for(@kind, Date.current) || current_user.self_check_entries.new(kind: @kind, period_on: period)
    @entry.answers = answers_from_params
    assign_written
    if @entry.save
      pathway = enrollment_course.pathway_for(current_user)
      current_user.enrollment_for(enrollment_course)&.mark_completed! if pathway.complete?
      redirect_to self_check_result_path(@entry)
    else
      flash.now[:alert] = @entry.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  # Change the answers of any past check-in (your own only).
  def edit
    @entry = current_user.self_check_entries.find(params[:id])
    @kind  = @entry.kind
  end

  def update
    @entry = current_user.self_check_entries.find(params[:id])
    @kind  = @entry.kind
    @entry.answers = answers_from_params
    assign_written
    if @entry.save
      redirect_to self_check_result_path(@entry), notice: "Your answers were updated."
    else
      flash.now[:alert] = @entry.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  def result
    @entry = current_user.self_check_entries.find(params[:id])   # only ever your own
    @truth = SelfCheck.truth_for(@entry.period_on)
  end

  private

  def enrollment_course = Course.self_check || Course.intro

  # Optional written reflections (private) + prayer request (shared only if they tick the box).
  def assign_written
    raw = params.fetch(:reflections, {}).permit!.to_h
    @entry.reflections = SelfCheck.written(@kind).each_with_object({}) do |p, h|
      text = raw[p.key].to_s.strip.first(SelfCheck::MAX_TEXT)
      h[p.key] = text if text.present?
    end
    @entry.prayer_request = params[:prayer_request].to_s.strip.first(SelfCheck::MAX_TEXT).presence
    @entry.share_prayer_request = params[:share_prayer_request] == "1"
    @entry.connect_request = params[:connect_request] == "1"
  end

  def answers_from_params
    raw = params.fetch(:answers, {}).permit!.to_h
    SelfCheck.questions(@kind).each_with_object({}) do |q, h|
      h[q.key] = raw[q.key] == "yes" if %w[yes no].include?(raw[q.key])
      f = q.follow_up
      h[f.key] = raw[f.key] == "yes" if f && h[q.key] == false && %w[yes no].include?(raw[f.key])
    end
  end

  def set_kind
    @kind = params[:kind].to_s
    redirect_to self_check_path unless SelfCheck::KINDS.include?(@kind)
  end

  def entry_for(kind, date) = current_user.self_check_entries.find_by(kind: kind, period_on: SelfCheck.period_for(kind, date))

  # Consecutive days with a daily check-in, counting back from today (or yesterday if today isn't done yet).
  def daily_streak
    days = current_user.self_check_entries.daily.where("period_on >= ?", Date.current - 400).pluck(:period_on).to_set
    day = days.include?(Date.current) ? Date.current : Date.current - 1
    n = 0
    while days.include?(day)
      n += 1
      day -= 1
    end
    n
  end
end
