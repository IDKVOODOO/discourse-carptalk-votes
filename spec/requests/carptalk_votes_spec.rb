# frozen_string_literal: true

RSpec.describe "CarpTalk native Likes" do
  fab!(:member, :user)
  fab!(:opening_post, :post)

  it "reads a native Like and clears it when Discourse removes it" do
    SiteSetting.carptalk_votes_enabled = true
    sign_in(member)
    params = { id: opening_post.id, post_action_type_id: PostActionType.types[:like] }
    post "/post_actions.json", params: params
    expect(response.status).to eq(200)
    state = -> { CarptalkVotes.states([opening_post.topic_id], member).fetch(opening_post.topic_id) }
    expect(state.call).to include(score: 1, vote: 1)
    delete "/post_actions/#{opening_post.id}.json", params: params
    expect(response.status).to eq(200)
    expect(state.call).to include(score: 0, vote: 0)
  end
end
