# frozen_string_literal: true

module CarptalkVotes
  class Vote < ActiveRecord::Base
    self.table_name = "carptalk_votes"
  end

  def self.states(ids, user)
    votes = Vote.where(topic_id: ids)
    scores = votes.group(:topic_id).sum(:value)
    own = user ? votes.where(user_id: user.id).pluck(:topic_id, :value).to_h : {}
    ids.index_with { |id| { score: scores.fetch(id, 0), vote: own.fetch(id, 0) } }
  end

  class VotesController < ::ApplicationController
    requires_plugin "discourse-carptalk-votes"
    requires_login

    def update
      value = params[:value].to_s
      raise Discourse::InvalidParameters unless %w[-1 0 1].include?(value)
      topic = Topic.find(params[:id])
      guardian.ensure_can_see!(topic)
      raise Discourse::InvalidAccess if topic.private_message? || !topic.visible || !current_user.human?
      RateLimiter.new(current_user, "carptalk-vote", 60, 1.minute).performed!

      result = topic.with_lock do
        choice = Vote.find_or_initialize_by(topic_id: topic.id, user_id: current_user.id)
        if value == "0"
          choice.destroy! if choice.persisted?
        elsif choice.value != value.to_i
          choice.update!(value: value.to_i)
        end
        CarptalkVotes.states([topic.id], current_user).fetch(topic.id)
      end
      render json: result
    end
  end
end
