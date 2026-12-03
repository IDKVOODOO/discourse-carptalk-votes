# CarpTalk Votes 0.1.1

A Discourse server plugin for self-hosted CarpTalk. One signed-in member can cast one vote on a visible topic they can access. The opening post and Redditish feed card display the same net score. Clicking the selected arrow clears the vote. Guests can read scores. Existing topics start at zero and accept votes immediately.

## Install on staging

1. Extract the archive. Put the **contents** of the discourse-carptalk-votes folder at the root of a Git repository accessible to the Discourse server. The repository root must contain plugin.rb.
2. In the Docker install's containers/app.yml, add the following command alongside the other plugin clone commands under hooks → after_code. Substitute your actual repository clone URL for YOUR_REPOSITORY_URL.
   ```yaml
   - git clone YOUR_REPOSITORY_URL discourse-carptalk-votes
   ```
3. From /var/discourse, run `./launcher rebuild app` (use the container name from your installation). The rebuild runs the migration. Find `carptalk votes enabled` under Admin settings. Disable that setting to turn off the plugin while keeping vote data.
4. Open an existing Venues topic and its Redditish feed card. Vote from one and check the other. Try switching and clearing the vote, and verify from a second member account. On the main discovery navigation, select **Most voted**, or open `/latest?order=carptalk_votes`. Check **Hot** after the scheduled job has run.
5. With an installed Discourse development/test environment, run `bundle exec rspec plugins/discourse-carptalk-votes/spec/requests`.

## Ranking

**Most voted** sorts by the live sum of member votes across eligible topics. Ties use newest topic ID first. Voting never updates the topic's bump timestamp. The ordinary Latest and Top orders continue to use Discourse's rules.

**Hot** uses the standard Hot list, including its topic eligibility, permissions and pinning. Every five minutes a job aggregates active votes from the last 30 days. Each vote starts at +1 or −1 and its weight halves every 24 hours. The Hot list adds 0.10 times that aggregate to Discourse's native Hot score before pagination. Undo removes the vote's contribution on the next refresh. A repeated identical request preserves the original vote time. The native hottest-topic flair/cache and third-party feeds have separate consumers and do not use this list-order adjustment.

The feed control targets the upstream Redditish topic-list-after-title outlet and its bottom bar. The opening-post control uses the Discourse post menu. A completely replaced card template or preview that omits these extension points needs its own integration. The plugin is independent of Discourse Post Voting. It allows self-votes and does not vote on individual replies.

## Verification scope

The package was checked against upstream Discourse and Redditish source. Ruby and frontend syntax and the ranking SQL were checked outside Discourse. The request specs and interactive installation require a Discourse runtime.
