# BookOverflow demo (Sinatra, RSpec, VCR, ruby-kafka)

A Sinatra application served by Puma. `GET /BookOverflow/suggestion?email=...` asks ClassicBooks over HTTP for a book,
publishes the suggestion for the reader to a Kafka topic as an Avro message, and responds with the book.

The service tests use [VCR](https://github.com/vcr/vcr) for the ClassicBooks call. VCR replays a recorded cassette, in
`spec/fixtures/vcr_cassettes`, and never reaches the network. The Deployagram VCR recorder reports each call to the
Collector, whether it was replayed or made for real.

The Kafka broker and the Schema Registry run in Docker, and the tests start them. The cassette was written by hand from
the ClassicBooks contract. Re-record it against ClassicBooks before relying on it for a contract check.

## Run the tests

Docker must be running.

```bash
bundle install
bundle exec rspec
```

## License Files

You will need to obtain a license to be able to use Deployagram. This can be done through the deployagram.com site.
