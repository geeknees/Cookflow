# ABOUTME: Coordinates cooking-session adjustment advice through a replaceable provider.
# ABOUTME: Supplies the original recipe context and stores practical assistant replies.
class AiCookingAdvisor
  def self.default_provider
    case ENV["COOKFLOW_AI_PROVIDER"]
    when "mock"
      Providers::MockCookingAdviceProvider.new
    when "http_json"
      Providers::HttpJsonCookingAdviceProvider.new
    when "openai", nil, ""
      Rails.env.test? ? Providers::MockCookingAdviceProvider.new : Providers::OpenaiCookingAdviceProvider.new
    else
      raise AiRecipeGenerator::InvalidResponseError, "COOKFLOW_AI_PROVIDER must be openai, mock, or http_json"
    end
  end

  def initialize(provider: self.class.default_provider)
    @provider = provider
  end

  def advise(cooking_session, question)
    provider.advise(cooking_session, question).to_s.strip
  end

  private

  attr_reader :provider
end
