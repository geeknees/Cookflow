# ABOUTME: Represents a user's cooking brief for dynamic recipe generation.
# ABOUTME: Normalizes input constraints before AI recipe candidates are created.
class RecipeRequest < ApplicationRecord
  TIME_LIMITS = [ "15分以内", "30分以内", "45分以内", "60分以内" ].freeze
  MOODS = [ "ほっとする", "やさしい", "軽め", "しっかり", "元気が出る", "おしゃれ" ].freeze
  SKILL_LEVELS = [ "初心者", "ふつう", "慣れている" ].freeze
  TOOL_OPTIONS = [ "フライパン", "鍋", "電子レンジ", "オーブン", "炊飯器", "トースター" ].freeze

  has_many :generated_recipes, dependent: :destroy

  attribute :tools, default: -> { [] }
  attribute :avoid_ingredients, default: ""
  attribute :notes, default: ""

  before_validation :normalize_tools
  before_validation :normalize_optional_text

  validates :ingredients, :time_limit, :mood, :skill_level, presence: true
  validates :servings, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 8 }
  validates :time_limit, inclusion: { in: TIME_LIMITS }, allow_blank: true
  validates :mood, inclusion: { in: MOODS }, allow_blank: true
  validates :skill_level, inclusion: { in: SKILL_LEVELS }, allow_blank: true

  scope :recent, -> { order(created_at: :desc) }

  private

  def normalize_tools
    self.tools = Array(tools).compact_blank
  end

  def normalize_optional_text
    self.avoid_ingredients = avoid_ingredients.to_s
    self.notes = notes.to_s
  end
end
