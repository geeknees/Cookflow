# ABOUTME: Defines OpenAI structured output schemas and extraction helpers.
# ABOUTME: Keeps parsed SDK responses normalized before app-level validation.
require "openai"

module Providers
  module OpenaiStructuredOutput
    DEFAULT_MODEL = "gpt-5.5".freeze

    class RecipeCandidate < OpenAI::BaseModel
      required :title, String
      required :summary, String
      required :time_minutes, Integer
      required :difficulty, String
      required :used_ingredients, OpenAI::ArrayOf[String]
      required :missing_ingredients, OpenAI::ArrayOf[String]
      required :ingredients, OpenAI::ArrayOf[String]
      required :steps, OpenAI::ArrayOf[String]
      required :substitutions, OpenAI::ArrayOf[String]
      required :tips, OpenAI::ArrayOf[String]
      required :warnings, OpenAI::ArrayOf[String]
    end

    class RecipeCandidates < OpenAI::BaseModel
      required :recipes, OpenAI::ArrayOf[RecipeCandidate]
    end

    class CookingAdvice < OpenAI::BaseModel
      required :advice, String
    end

    module_function

    def client
      OpenAI::Client.new
    rescue ArgumentError => error
      raise AiRecipeGenerator::InvalidResponseError, error.message
    end

    def model
      ENV.fetch("OPENAI_MODEL", DEFAULT_MODEL)
    end

    def parsed_response(response)
      content = response.output.flat_map(&:content).find do |item|
        item.respond_to?(:parsed) && item.parsed.present?
      end

      raise AiRecipeGenerator::InvalidResponseError, "OpenAI response did not include parsed structured output" if content.blank?

      normalize_value(content.parsed)
    end

    def normalize_value(value)
      case value
      when Array
        value.map { |item| normalize_value(item) }
      when Hash
        value.transform_keys(&:to_sym).transform_values { |item| normalize_value(item) }
      else
        normalize_model(value)
      end
    end

    def normalize_model(value)
      return value.to_h.transform_keys(&:to_sym).transform_values { |item| normalize_value(item) } if value.respond_to?(:to_h)
      return JSON.parse(value.to_json, symbolize_names: true) if value.respond_to?(:to_json) && !value.is_a?(String)

      value
    end
  end
end
