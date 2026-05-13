# ABOUTME: Stores one user or assistant message in a cooking session chat.
# ABOUTME: Preserves practical adjustment advice alongside the original recipe.
class CookingMessage < ApplicationRecord
  ROLES = %w[user assistant].freeze

  belongs_to :cooking_session

  validates :role, inclusion: { in: ROLES }
  validates :content, presence: true

  scope :oldest_first, -> { order(created_at: :asc, id: :asc) }
end
