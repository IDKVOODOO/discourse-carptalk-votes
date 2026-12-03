# frozen_string_literal: true
# name: discourse-carptalk-votes
# about: Native opening-post Likes on Redditish cards and nested topics.
# version: 0.2.1
# authors: CarpTalk

enabled_site_setting :carptalk_votes_enabled
register_asset "stylesheets/carptalk-votes.scss"

after_initialize do
  require_relative "lib/carptalk_votes/voting"

  TopicList.on_preload do |topics, list|
    next unless SiteSetting.carptalk_votes_enabled
    states = CarptalkVotes.states(topics.map(&:id), list.current_user)
    topics.each { |topic| topic.instance_variable_set(:@carptalk_vote_state, states[topic.id]) }
  end

  add_to_serializer(:topic_list_item, :carptalk_vote_state,
                    include_condition: -> { object.visible && !object.private_message? }) do
    object.instance_variable_get(:@carptalk_vote_state) ||
      CarptalkVotes.states([object.id], scope.user)[object.id]
  end

  add_to_serializer(:post, :carptalk_vote_state,
                    include_condition: -> { object.post_number == 1 && object.topic&.visible && !object.topic.private_message? }) do
    CarptalkVotes.states([object.topic_id], scope.user)[object.topic_id]
  end

  register_modifier(:topic_query_create_list_topics) do |topics, options, query|
    if options[:filter].to_s == "latest" && query.options[:order] == "carptalk_votes"
      topics.joins("LEFT JOIN posts cv_op ON cv_op.topic_id = topics.id AND cv_op.post_number = 1 AND cv_op.deleted_at IS NULL")
        .reorder(Arel.sql("COALESCE(cv_op.like_count, 0) DESC, topics.id DESC"))
    else
      topics
    end
  end
end
