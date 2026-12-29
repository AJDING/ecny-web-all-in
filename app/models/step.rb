class Step < ApplicationRecord
  belongs_to :course
  has_many :lessons, -> { order(:position) }, dependent: :destroy
  has_many :assessments, -> { order(:position) }, dependent: :destroy
  validates :position, :slug, :title, presence: true
  validates :slug, uniqueness: { scope: :course_id }
  validates :position, uniqueness: { scope: :course_id }
  scope :ordered, -> { order(:position) }

  def ordinal_word = %w[Zero One Two Three Four Five][position]
end
