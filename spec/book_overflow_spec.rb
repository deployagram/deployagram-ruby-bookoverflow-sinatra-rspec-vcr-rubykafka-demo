RSpec.describe "BookOverflowTest" do
  let(:email) { "reader@deployagram.com" }
  let(:book) { { "name" => "Pride and Prejudice", "edition" => "Penguin Classics", "format" => "Paperback", "authors" => ["Jane Austen"] } }

  it "returnsASuggestionAndPublishesItToKafka" do
    offset = BookOverflowSupport.next_offset

    response = VCR.use_cassette(BookOverflowSupport::CASSETTE) { get_suggestion(email: email) }

    then_the_response_is_the_book(response)
    then_the_suggestion_is_on_the_topic(offset)
  end

  it "rejectsARequestWithoutAnEmail" do
    offset = BookOverflowSupport.next_offset

    response = VCR.use_cassette(BookOverflowSupport::CASSETTE) { get_suggestion }

    then_the_response_is_bad_request(response)
    then_nothing_is_published_from(offset)
  end

  def then_the_response_is_the_book(response)
    expect(response.code).to eq("200")
    expect(JSON.parse(response.body)).to eq(book)
  end

  def then_the_suggestion_is_on_the_topic(from_offset)
    message = BookOverflowSupport.read_suggestion_for(email, from_offset: from_offset)
    expect(message).not_to be_nil, "No suggestion for #{email} arrived on the topic"
    expect(message["suggestion"]["name"]).to eq(book["name"])
    expect(message["suggestion"]["authors"]).to eq(book["authors"])
  end

  def then_the_response_is_bad_request(response)
    expect(response.code).to eq("400")
    expect(JSON.parse(response.body)["message"]).to eq("The email parameter is required")
  end

  def then_nothing_is_published_from(offset)
    expect(BookOverflowSupport.offsets_written_since(offset)).to be_empty
  end
end
