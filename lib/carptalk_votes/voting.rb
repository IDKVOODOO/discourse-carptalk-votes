# frozen_string_literal: true

module CarptalkVotes
  def self.states(ids, user)
    posts = Post.where(topic_id: ids, post_number: 1).pluck(:topic_id, :id, :user_id, :like_count)
    liked = if user
      PostAction.where(user_id: user.id, post_id: posts.map { |row| row[1] },
                       post_action_type_id: PostActionType.types[:like]).pluck(:post_id).to_set
    else
      Set.new
    end
    posts.to_h do |topic_id, post_id, author_id, count|
      [topic_id, { post_id: post_id, score: count.to_i, vote: liked.include?(post_id) ? 1 : 0,
                   own_post: user.present? && user.id == author_id }]
    end
  end
end
