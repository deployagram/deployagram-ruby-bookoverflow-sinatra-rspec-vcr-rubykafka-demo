require "rspec"
require "vcr"
require "webmock"
require_relative "support/book_overflow_support"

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

  config.before(:suite) { BookOverflowSupport.start }
  config.after(:suite) { BookOverflowSupport.stop }
end
