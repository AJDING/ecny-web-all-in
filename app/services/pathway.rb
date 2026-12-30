# Computes what a user can see, what is locked, and what their next step is, for one course.
# A course can have any of three kinds of step, in order:
#   learn  — videos, unlocked one after another
#   assess — assessments, unlocked once the videos (if any) are done
#   meet   — the gathering RSVP, unlocked once everything before it is done
#   check  — Soul Check: complete after a first daily and a first weekly check-in (then ongoing)
# Intro = learn + meet. Soul Check = check. Your Design: Gifted to Serve = assess.
class Pathway
  Item = Struct.new(:record, :status, keyword_init: true) # status: :complete | :current | :locked

  attr_reader :user, :course

  # course defaults to Intro so every existing caller (Pathway.new(user)) keeps working.
  def initialize(user, course = nil)
    @user   = user
    @course = course || Course.intro
  end

  # Drop memoised state after a write in the same request.
  def reload_if_possible
    @lesson_items = @assessment_items = @daily_checked = @weekly_checked = nil
    user.assessment_results.reset
    self
  end

  def steps        = @steps        ||= (course ? course.steps : Step.none).ordered.includes(lessons: { thumbnail_attachment: :blob }, assessments: :questions).to_a
  def learn_step   = steps.find { |s| s.slug == "learn" }
  def assess_step  = steps.find { |s| s.slug == "assess" }
  def meet_step    = steps.find { |s| s.slug == "meet" }
  def check_step   = steps.find { |s| s.slug == "check" }

  def seeded?      = steps.any?
  def lessons      = @lessons ||= (learn_step ? learn_step.lessons.select(&:published) : [])
  def assessments  = @assessments ||= (assess_step ? assess_step.assessments.to_a : [])

  # ----- Step 1 -----
  def lesson_items
    @lesson_items ||= begin
      unlocked = true
      lessons.map do |l|
        done = user.completed?(l)
        status = done ? :complete : (unlocked ? :current : :locked)
        unlocked = false unless done
        Item.new(record: l, status: status)
      end
    end
  end

  def lesson_unlocked?(lesson)
    lesson_items.find { |i| i.record.id == lesson.id }&.status != :locked
  end

  def lessons_done  = lesson_items.count { |i| i.status == :complete }
  def lessons_total = lessons.size
  def learn_complete? = lessons_total.positive? && lessons_done == lessons_total
  def learn_done?     = learn_step.nil? || learn_complete?     # nothing to watch counts as done

  def next_lesson_after(lesson)
    idx = lessons.index { |l| l.id == lesson.id }
    lessons[idx + 1]
  end

  def previous_lesson(lesson)
    idx = lessons.index { |l| l.id == lesson.id }
    idx.positive? ? lessons[idx - 1] : nil
  end

  # ----- Step 2 -----
  def assessment_items
    @assessment_items ||= assessments.map do |a|
      r = user.result_for(a)
      status = if r&.complete? then :complete
               elsif learn_done? then :current
               else :locked
               end
      Item.new(record: a, status: status)
    end
  end

  def assessment_unlocked?(_assessment) = learn_done?
  def assessments_done  = assessment_items.count { |i| i.status == :complete }
  def assess_complete?  = assessments.any? && assessments_done == assessments.size
  def assess_done?      = assess_step.nil? || assess_complete?

  # ----- Soul Check -----
  def daily_checked?   = @daily_checked  ||= user.self_check_entries.daily.exists?
  def weekly_checked?  = @weekly_checked ||= user.self_check_entries.weekly.exists?
  def checks_done      = (daily_checked? ? 1 : 0) + (weekly_checked? ? 1 : 0)
  def check_done?      = check_step.nil? || (daily_checked? && weekly_checked?)

  # ----- Step 3 -----
  def meet_unlocked? = learn_done? && assess_done?
  def appointment    = user.appointment
  def complete?
    return false if steps.empty?
    meet_step ? (meet_unlocked? && appointment&.scheduled?).present? : (learn_done? && assess_done? && check_done?)
  end

  # ----- "My Next Step" card -----
  # Returns a hash the dashboard renders: which step, headline, cta path.
  def next_step
    if learn_step && !learn_complete?
      current = lesson_items.find { |i| i.status == :current }&.record || lessons.first
      { step: learn_step, progress: "#{lessons_done}/#{lessons_total} complete", cta: "Continue",
        lesson: current, thumb: current }
    elsif assess_step && !assess_complete?
      current = assessment_items.find { |i| i.status == :current }&.record || assessments.first
      { step: assess_step, progress: "#{assessments_done}/#{assessments.size} complete", cta: "Continue",
        assessment: current, thumb: lessons.first }
    elsif meet_step && !complete?
      { step: meet_step, progress: "Ready to RSVP", cta: "RSVP", appointment: true, thumb: lessons.last }
    elsif meet_step
      { step: meet_step, progress: "You're all in", cta: "View my profile", done: true, thumb: lessons.last }
    elsif check_step && !check_done?
      { step: check_step, progress: "#{checks_done}/2 first check-ins", cta: (daily_checked? ? "Weekly check-in" : "Daily check-in"), self_check: true }
    elsif check_step
      { step: check_step, progress: "Ongoing", cta: "Check in", self_check: true, done: true }
    else
      { step: steps.last, progress: "Complete", cta: "See your full design", done: true, thumb: lessons.last }
    end
  end

  def started? = lessons_done.positive? || assessments_done.positive? || (check_step.present? && checks_done.positive?)

  def percent
    gathering = meet_step ? 1 : 0
    checks    = check_step ? 2 : 0
    total = lessons_total + assessments.size + gathering + checks
    done  = lessons_done + assessments_done + (meet_step && complete? ? 1 : 0) + (check_step ? checks_done : 0)
    total.zero? ? 0 : (done * 100.0 / total).round
  end
end
