class AdminNote < ApplicationRecord
  belongs_to :user
  belongs_to :author, class_name: "User", optional: true
  def author_name = author&.full_name || "A former admin"
  validates :body, presence: true, length: { maximum: 5000 }
  scope :recent_first, -> { order(created_at: :desc) }
end
