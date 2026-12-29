class Course < ApplicationRecord
  STATUSES = %w[open coming_soon hidden].freeze
  INTRO_SLUG = "intro".freeze

  has_many :steps, -> { order(:position) }, dependent: :destroy
  has_many :enrollments, dependent: :destroy

  validates :slug, :title, presence: true
  validates :slug, uniqueness: true
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { order(:position, :id) }
  scope :listed,  -> { where.not(status: "hidden").ordered }   # what people see on Home / Courses

  def self.intro = find_by(slug: INTRO_SLUG)

  def to_param = slug
  def open?        = status == "open"
  def coming_soon? = status == "coming_soon"
  def intro?       = slug == INTRO_SLUG
  def paid?        = price_cents.to_i.positive?
  def price_label  = paid? ? format("$%.2f", price_cents / 100.0) : "Free"

  # Courses built from steps (like Intro) get the full lesson → assessment → gathering pathway.
  def pathway_for(user) = Pathway.new(user, self)
  def lesson_count     = steps.sum { |s| s.lessons.select(&:published).size }
  def assessment_count = steps.sum { |s| s.assessments.size }
end
