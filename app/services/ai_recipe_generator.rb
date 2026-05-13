# ABOUTME: Coordinates recipe generation through a replaceable AI provider.
# ABOUTME: Parses and validates JSON before callers persist generated recipes.
class AiRecipeGenerator
  class InvalidResponseError < StandardError; end

  REQUIRED_KEYS = %i[
    title summary time_minutes difficulty used_ingredients missing_ingredients
    ingredients steps substitutions tips warnings
  ].freeze

  ARRAY_KEYS = %i[
    used_ingredients missing_ingredients ingredients steps substitutions tips warnings
  ].freeze

  NONEMPTY_KEYS = %i[title summary difficulty used_ingredients ingredients steps].freeze

  def self.default_provider
    case ENV["COOKFLOW_AI_PROVIDER"]
    when "mock"
      Providers::MockRecipeProvider.new
    when "http_json"
      Providers::HttpJsonRecipeProvider.new
    when "openai", nil, ""
      Rails.env.test? ? Providers::MockRecipeProvider.new : Providers::OpenaiRecipeProvider.new
    else
      raise InvalidResponseError, "COOKFLOW_AI_PROVIDER must be openai, mock, or http_json"
    end
  end

  def initialize(provider: self.class.default_provider)
    @provider = provider
  end

  def generate(recipe_request)
    payload = parse_json(provider.generate_recipes(recipe_request))
    recipes = payload.fetch(:recipes) { raise InvalidResponseError, "AI response must include recipes" }

    raise InvalidResponseError, "AI response must include exactly 3 recipes" unless recipes.is_a?(Array) && recipes.size == 3

    recipes.map.with_index(1) do |recipe_payload, index|
      normalize_recipe(recipe_payload, index)
    end
  end

  private

  attr_reader :provider

  def parse_json(response)
    parsed = response.is_a?(String) ? JSON.parse(response) : response

    deep_symbolize(parsed)
  rescue JSON::ParserError
    raise InvalidResponseError, "AI response must be valid JSON"
  end

  def normalize_recipe(recipe_payload, index)
    recipe = deep_symbolize(recipe_payload)

    missing_keys = REQUIRED_KEYS.reject { |key| recipe.key?(key) }
    raise InvalidResponseError, "AI recipe is missing #{missing_keys.join(', ')}" if missing_keys.any?

    ARRAY_KEYS.each do |key|
      raise InvalidResponseError, "AI recipe #{key} must be an array" unless recipe[key].is_a?(Array)

      recipe[key] = recipe[key].map(&:to_s).map(&:strip).reject(&:blank?)
    end

    normalized = recipe.slice(*REQUIRED_KEYS).merge(
      candidate_index: index,
      title: recipe.fetch(:title).to_s.strip,
      summary: recipe.fetch(:summary).to_s.strip,
      time_minutes: Integer(recipe.fetch(:time_minutes)),
      difficulty: recipe.fetch(:difficulty).to_s.strip,
      source_payload: recipe_payload
    )

    validate_normalized_recipe(normalized)

    normalized
  rescue ArgumentError, TypeError
    raise InvalidResponseError, "AI recipe time_minutes must be an integer"
  end

  def validate_normalized_recipe(recipe)
    NONEMPTY_KEYS.each do |key|
      raise InvalidResponseError, "AI recipe #{key} cannot be blank" if recipe.fetch(key).blank?
    end

    generated_recipe = GeneratedRecipe.new(recipe.except(:source_payload))
    return unless generated_recipe.requires_food_safety_warning? && recipe.fetch(:warnings).blank?

    raise InvalidResponseError, "AI recipe must include a food safety warning when using meat, fish, or eggs"
  end

  def deep_symbolize(value)
    case value
    when Array
      value.map { |item| deep_symbolize(item) }
    when Hash
      value.to_h.each_with_object({}) do |(key, item), result|
        result[key.to_sym] = deep_symbolize(item)
      end
    else
      value
    end
  end
end
