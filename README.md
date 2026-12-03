# CarpTalk Votes 0.2.0
Replace the contents of the existing discourse-carptalk-votes plugin repo with this release, including removal of the old refresh_carptalk_vote_heat.rb job. Re-enable native Discourse Likes, then rebuild the existing Discourse container. Keep the existing footer theme component and custom styling.

The pill uses native opening-post Likes. Up adds a Like; down removes the member’s Like under Discourse’s normal undo rules. Own posts cannot be liked. A refused request restores the previous display. Notification preferences and rate limits are native. Most voted sorts by opening-post Likes; Hot uses Discourse’s native calculation. Legacy vote rows are ignored, with no conversion or notification replay.

Check with two accounts on staging: like another member’s topic from the feed, refresh, open its preview and full topic, then remove the Like. Confirm a normal reply still has its native Like button if enabled in the site’s post menu.
