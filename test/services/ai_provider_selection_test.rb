# ABOUTME: Tests default AI provider selection across environments and overrides.
# ABOUTME: Keeps development OpenAI usage and test mock isolation explicit.
require "test_helper"

class AiProviderSelectionTest < ActiveSupport::TestCase
  test "test environment uses mock providers by default" do
    with_env("COOKFLOW_AI_PROVIDER" => nil) do
      assert_instance_of Providers::MockRecipeProvider, AiRecipeGenerator.default_provider
      assert_instance_of Providers::MockCookingAdviceProvider, AiCookingAdvisor.default_provider
    end
  end

  test "development environment uses OpenAI providers by default" do
    with_rails_env("development") do
      with_env("COOKFLOW_AI_PROVIDER" => nil) do
        assert_instance_of Providers::OpenaiRecipeProvider, AiRecipeGenerator.default_provider
        assert_instance_of Providers::OpenaiCookingAdviceProvider, AiCookingAdvisor.default_provider
      end
    end
  end

  test "mock override works outside test" do
    with_rails_env("development") do
      with_env("COOKFLOW_AI_PROVIDER" => "mock") do
        assert_instance_of Providers::MockRecipeProvider, AiRecipeGenerator.default_provider
        assert_instance_of Providers::MockCookingAdviceProvider, AiCookingAdvisor.default_provider
      end
    end
  end

  private

  def with_rails_env(name)
    original_env = Rails.env
    Rails.define_singleton_method(:env) { ActiveSupport::StringInquirer.new(name) }

    yield
  ensure
    Rails.define_singleton_method(:env) { original_env }
  end

  def with_env(values)
    previous_values = values.to_h { |key, _value| [ key, ENV[key] ] }
    values.each do |key, value|
      value.nil? ? ENV.delete(key) : ENV[key] = value
    end

    yield
  ensure
    previous_values.each do |key, value|
      value.nil? ? ENV.delete(key) : ENV[key] = value
    end
  end
end
