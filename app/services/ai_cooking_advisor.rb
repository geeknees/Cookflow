# ABOUTME: Coordinates cooking-session adjustment advice through a replaceable provider.
# ABOUTME: Supplies the original recipe context and stores practical assistant replies.
class AiCookingAdvisor
  def self.default_provider
    if Rails.env.development? || Rails.env.test?
      Providers::MockCookingAdviceProvider.new
    else
      Providers::HttpJsonCookingAdviceProvider.new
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
