# frozen_string_literal: true
# name: discourse-carptalk-votes
# about: Topic votes on Redditish cards and opening posts, with Hot and Most voted ordering.
# version: 0.1.0
# authors: CarpTalk

enabled_site_setting :carptalk_votes_enabled
register_asset "stylesheets/carptalk-votes.scss"

after_initialize do
  require_relative "lib/carptalk_votes/voting"

  require_relative "app/jobs/scheduled/refresh_carptalk_vote_heat"

  Discourse::Application.routes.append do
    put "/carptalk-votes/:id" => "carptalk_votes/votes#update", constraints: { id: /\d+/ }
  end

  TopicList.on_preload do |topics, list|
    next unless SiteSetting.carptalk_votes_enabled
    states = CarptalkVotes.states(topics.map(&:id), list.current_user)
    topics.each { |topic| topic.instance_variable_set(:@carptalk_vote_state, states[topic.id]) }
  end

  add_to_serializer(:topic_list_item, :carptalk_vote_state,
                    include_condition: -> { object.visible && !object.private_message? }) do
    object.instance_variable_get(:@carptalk_vote_state) ||
      CarptalkVotes.states([object.id], scope.user).fetch(object.id)
  end

  add_to_serializer(:post, :carptalk_vote_state,
                    include_condition: -> { object.post_number == 1 && object.topic&.visible && !object.topic.private_message? }) do
    CarptalkVotes.states([object.topic_id], scope.user).fetch(object.topic_id)
  end

  register_modifier(:topic_query_create_list_topics) do |topics, options, query|
    if options[:filter].to_s == "hot"
      topics.joins("LEFT JOIN carptalk_vote_heat cvh ON cvh.topic_id = topics.id")
        .reorder(Arel.sql("(topic_hot_scores.score + 0.10 * COALESCE(cvh.heat, 0)) DESC, topics.id DESC"))
    elsif options[:filter].to_s == "latest" && query.options[:order] == "carptalk_votes"
      totals = CarptalkVotes::Vote.select("topic_id, SUM(value) AS score").group(:topic_id)
      topics.joins("LEFT JOIN (#{totals.to_sql}) cv ON cv.topic_id = topics.id")
        .reorder(Arel.sql("COALESCE(cv.score, 0) DESC, topics.id DESC"))
    else
      topics
    end
  end
end
