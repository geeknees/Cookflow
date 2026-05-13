# ABOUTME: Tracks a user's active or completed cooking run for one recipe.
# ABOUTME: Stores completion feedback used by the recipe history page.
class CookingSession < ApplicationRecord
  STATUSES = %w[active completed].freeze
  RATINGS = %w[good okay bad].freeze

  belongs_to :generated_recipe
  has_many :cooking_messages, dependent: :destroy

  validates :status, inclusion: { in: STATUSES }
  validates :rating, inclusion: { in: RATINGS }, allow_nil: true

  scope :recent, -> { order(created_at: :desc) }
  scope :completed, -> { where(status: "completed").where.not(cooked_at: nil) }

  def mark_cooked!(rating:, memo:)
    assign_attributes(
      status: "completed",
      rating: rating,
      memo: memo,
      cooked_at: Time.current
    )

    save!
  end
end
