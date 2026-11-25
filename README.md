# BookOverflow demo (Sinatra, RSpec, VCR)

A Sinatra application served by Puma. `GET /BookOverflow/suggestion?email=...` asks ClassicBooks over HTTP for a book,
publishes the suggestion for the reader to a Kafka topic as an Avro message, and responds with the book.

The service tests use [VCR](https://github.com/vcr/vcr) for the ClassicBooks call. The cassette in
`spec/fixtures/vcr_cassettes` is replayed, and nothing reaches the network. The Kafka broker and the Schema Registry run
in Docker, and the tests start them.

## Run the tests

Docker must be running.

```bash
bundle install
bundle exec rspec
```
