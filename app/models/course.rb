class Course < ApplicationRecord
  include TitleParam   # URL = the course title, e.g. /intro-all-in-first-steps
  STATUSES = %w[open coming_soon hidden].freeze
  INTRO_SLUG = "intro".freeze
  SECOND_STEPS_SLUG = "second-steps".freeze   # "Your Design: Gifted to Serve" — the three assessments (slug kept from its first name)
  SELF_CHECK_SLUG   = "soul-check".freeze     # "Soul Check" — daily & weekly check-ins

  # A course stays locked (shown blurred) until these are completed.
  PREREQUISITES = { SECOND_STEPS_SLUG => [INTRO_SLUG, SELF_CHECK_SLUG] }.freeze

  has_many :steps, -> { order(:position) }, dependent: :destroy
  has_many :enrollments, dependent: :destroy

  validates :slug, :title, presence: true
  validates :slug, uniqueness: true
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { order(:position, :id) }
  scope :listed,  -> { where.not(status: "hidden").ordered }   # what people see on Home / Courses

  def self.intro        = find_by(slug: INTRO_SLUG)
  def self.second_steps = find_by(slug: SECOND_STEPS_SLUG)
  def self.self_check   = find_by(slug: SELF_CHECK_SLUG)

  def open?        = status == "open"
  def coming_soon? = status == "coming_soon"
  def intro?       = slug == INTRO_SLUG
  def second_steps? = slug == SECOND_STEPS_SLUG
  def lessons      = steps.flat_map { |s| s.lessons.select(&:published) }
  def assessments  = steps.flat_map { |s| s.assessments.to_a }
  def gathering?   = steps.any? { |s| s.slug == "meet" }
  def self_check?  = slug == SELF_CHECK_SLUG

  # ---- Availability ----
  def prerequisites = @prerequisites ||= Course.where(slug: PREREQUISITES[slug] || []).ordered.to_a

  def completed_by?(user)
    e = user&.enrollment_for(self)
    e.present? && (e.completed? || (steps.any? && pathway_for(user).complete?))
  end

  # Locked until every prerequisite is complete. Admins are never locked out, and anyone who had
  # already started the course before it got prerequisites keeps their access.
  def locked_for?(user)
    return false if prerequisites.empty? || user&.admin?
    return true if user.nil?
    e = user.enrollment_for(self)
    return false if e&.started? || e&.completed?
    prerequisites.any? { |c| !c.completed_by?(user) }
  end

  def unlock_message = "Complete #{prerequisites.map(&:title).to_sentence} first to unlock #{title}."
  def paid?        = price_cents.to_i.positive?
  def price_label  = paid? ? format("$%.2f", price_cents / 100.0) : "Free"

  # True only when the cover photo file is actually in the app, so a missing file never breaks a page.
  def image? = image_path.present? && Rails.root.join("app/assets/images", image_path).exist?

  # Any mix of steps: videos ("learn"), assessments ("assess"), gathering RSVP ("meet").
  def pathway_for(user) = Pathway.new(user, self)
  def lesson_count     = steps.sum { |s| s.lessons.select(&:published).size }
  def assessment_count = steps.sum { |s| s.assessments.size }
end
