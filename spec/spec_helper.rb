require "dotenv"
require "rspec"
require "vcr"
require "webmock"
require "deployagram/kafka"
require "deployagram/rspec"
require "deployagram/vcr"
require_relative "support/book_overflow_support"

Dotenv.load(File.expand_path("../.env", __dir__))

# VCR replays the recorded ClassicBooks responses. It hooks into WebMock to see the calls, and it never reaches the
# network. The Kafka broker and the Schema Registry are on localhost, so VCR ignores them.
VCR.configure do |config|
  config.cassette_library_dir = File.expand_path("fixtures/vcr_cassettes", __dir__)
  config.hook_into :webmock
  config.ignore_localhost = true
  config.default_cassette_options = { record: :none }
end

RSpec.configure do |config|
  config.include BookOverflowSupport

  # Deployagram first, so its suite environment exists when the Kafka stack and the recorders are started below.
  Deployagram::RSpec.install(config, proxy: false, logger_environment: Deployagram::Kafka::COLLECTOR_ENVIRONMENT)

  config.before(:suite) { BookOverflowSupport.start }
  config.after(:suite) { BookOverflowSupport.stop }
end
