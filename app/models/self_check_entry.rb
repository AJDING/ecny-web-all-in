class SelfCheckEntry < ApplicationRecord
  belongs_to :user

  validates :kind, inclusion: { in: SelfCheck::KINDS }
  validates :period_on, presence: true, uniqueness: { scope: %i[user_id kind] }
  validate  :every_question_answered

  scope :daily,  -> { where(kind: "daily") }
  scope :weekly, -> { where(kind: "weekly") }
  scope :recent_first, -> { order(period_on: :desc, created_at: :desc) }
  scope :shared_prayers, -> { where(share_prayer_request: true).where.not(prayer_request: [nil, ""]) }

  before_validation { self.share_prayer_request = false if prayer_request.blank? }
  validates :prayer_request, length: { maximum: SelfCheck::MAX_TEXT }

  def reflection(key) = reflections.to_h[key].to_s
  def prayer_shared?  = share_prayer_request && prayer_request.present?

  def questions = SelfCheck.questions(kind)
  def yes?(key) = answers[key] == true
  def nudges    = questions.reject { |q| yes?(q.key) }   # the "No" answers → a next step each

  # { area => [yes_count, question_count] } for the areas this check covers
  def by_area
    questions.group_by(&:area).transform_values { |qs| [qs.count { |q| yes?(q.key) }, qs.size] }
  end

  def label = kind == "weekly" ? "Week of #{I18n.l(period_on, format: :long)}" : I18n.l(period_on, format: :long)

  private

  def every_question_answered
    missing = questions.map(&:key) - answers.keys
    errors.add(:base, "Answer every question to finish your check-in.") if missing.any?
  end
end
