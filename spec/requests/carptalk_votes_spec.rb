# frozen_string_literal: true

RSpec.describe "CarpTalk topic votes" do
  fab!(:member, :user)
  fab!(:topic)

  before { SiteSetting.carptalk_votes_enabled = true }

  def vote(value)
    put "/carptalk-votes/#{topic.id}.json", params: { value: value }
  end

  it "sets, retries, switches and clears one vote without bumping the topic" do
    sign_in(member)
    bumped = topic.bumped_at
    [1, 1, -1, 0, 0].each do |direction|
      vote(direction)
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("vote" => direction, "score" => direction)
    end
    expect(topic.reload.bumped_at).to eq(bumped)
    expect(CarptalkVotes::Vote.where(topic_id: topic.id)).to be_empty
  end

  it "requires a signed-in voter" do
    vote(1)
    expect(response.status).to be_in([403, 401])
  end

  it "rejects an invalid direction" do
    sign_in(member)
    vote(2)
    expect(response.status).to eq(400)
  end

  it "does not accept votes on private messages" do
    pm = Fabricate(:private_message_topic, user: member)
    sign_in(member)
    put "/carptalk-votes/#{pm.id}.json", params: { value: 1 }
    expect(response.status).to be_in([403, 404])
  end
end
