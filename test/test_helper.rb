ENV["RAILS_ENV"] ||= "test"
ENV["ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY"] ||= "0123456789abcdef0123456789abcdef"
ENV["ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY"] ||= "fedcba9876543210fedcba9876543210"
ENV["ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT"] ||= "1234567890abcdef1234567890abcdef"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
