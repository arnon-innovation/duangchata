ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "support/fake_line_http"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # No test may reach the real LINE API.
    setup { @line = FakeLineHttp.install }
    teardown { FakeLineHttp.uninstall }

    def with_env(values)
      original = values.keys.index_with { |key| ENV[key] }
      values.each { |key, value| ENV[key] = value }
      yield
    ensure
      original.each { |key, value| ENV[key] = value }
    end

    def in_production
      original = Rails.env
      Rails.env = "production"
      yield
    ensure
      Rails.env = original
    end
  end
end

class ActionDispatch::IntegrationTest
  def sign_in(member)
    post session_path, params: { email: member.email, password: "password" }
    assert_response :redirect
  end
end
