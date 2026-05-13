# ABOUTME: Represents one validated recipe candidate generated for a request.
# ABOUTME: Provides helpers for save state and food-safety warning requirements.
class GeneratedRecipe < ApplicationRecord
  ANIMAL_PROTEIN_TERMS = %w[
    卵 たまご 玉子 egg eggs
    肉 牛肉 豚肉 鶏肉 ひき肉 ハム ベーコン sausage chicken pork beef
    魚 鮭 サーモン まぐろ マグロ さば 鯖 いわし えび エビ shrimp fish salmon tuna
  ].freeze

  belongs_to :recipe_request
  has_many :cooking_sessions, dependent: :destroy

  validates :candidate_index, numericality: { only_integer: true, greater_than: 0 }
  validates :title, :summary, :difficulty, presence: true
  validates :time_minutes, numericality: { only_integer: true, greater_than: 0 }
  validate :required_arrays_are_present
  validate :food_safety_warning_is_present

  scope :recent, -> { order(created_at: :desc) }
  scope :saved, -> { where.not(saved_at: nil) }

  def save_for_later!
    update!(saved_at: Time.current)
  end

  def saved?
    saved_at.present?
  end

  def requires_food_safety_warning?
    searchable_text = (ingredients + used_ingredients + [ title, summary ]).join(" ").downcase

    ANIMAL_PROTEIN_TERMS.any? { |term| searchable_text.include?(term.downcase) }
  end

  private

  def required_arrays_are_present
    validate_array_presence(:ingredients)
    validate_array_presence(:steps)
    validate_array(:used_ingredients)
    validate_array(:missing_ingredients)
    validate_array(:substitutions)
    validate_array(:tips)
    validate_array(:warnings)
  end

  def validate_array_presence(attribute)
    value = public_send(attribute)

    errors.add(attribute, "must include at least one item") unless value.is_a?(Array) && value.any?
  end

  def validate_array(attribute)
    errors.add(attribute, "must be an array") unless public_send(attribute).is_a?(Array)
  end

  def food_safety_warning_is_present
    return unless requires_food_safety_warning?
    return if warnings.any?(&:present?)

    errors.add(:warnings, "must include a food safety warning")
  end
end
