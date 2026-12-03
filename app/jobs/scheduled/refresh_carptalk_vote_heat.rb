# frozen_string_literal: true

module Jobs
  class RefreshCarptalkVoteHeat < ::Jobs::Scheduled
    every 5.minutes

    def execute(_args)
      return unless SiteSetting.carptalk_votes_enabled
      DB.exec(<<~SQL)
        WITH weighted AS (
          SELECT topic_id, SUM(value * POWER(0.5::double precision,
            GREATEST(0, EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - updated_at)))::double precision / 86400
          )) AS heat
          FROM carptalk_votes
          WHERE updated_at >= CURRENT_TIMESTAMP - INTERVAL '30 days'
          GROUP BY topic_id
        ), refreshed AS (
          INSERT INTO carptalk_vote_heat (topic_id, heat)
          SELECT topic_id, heat FROM weighted
          ON CONFLICT (topic_id) DO UPDATE SET heat = EXCLUDED.heat
        )
        DELETE FROM carptalk_vote_heat h
        WHERE NOT EXISTS (SELECT 1 FROM weighted w WHERE w.topic_id = h.topic_id)
      SQL
    end
  end
end
