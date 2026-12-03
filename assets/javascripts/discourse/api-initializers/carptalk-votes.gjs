import { apiInitializer } from "discourse/lib/api";
import { i18n } from "discourse-i18n";
import OpeningVote from "../components/carptalk-opening-vote";

import { registerDestructor } from "@ember/destroyable";
import { installCardVoteEvents } from "../lib/card-vote-events";

export default apiInitializer((api) => {
  if (!api.container.lookup("service:site-settings").carptalk_votes_enabled) {
    return;
  }
  registerDestructor(api.container.lookup("service:router"), installCardVoteEvents());
  api.registerValueTransformer("post-menu-buttons", ({ value, context }) => {
    value.add("carptalk-vote", OpeningVote, { before: "reply" });
    context.collapsedButtons.show("carptalk-vote");
  });
  api.addNavigationBarItem({
    name: "carptalk-most-voted",
    displayName: i18n("carptalk_votes.most"),
    href: "/latest?order=carptalk_votes",
    customFilter: (category, args) => !category && !args.tag,
    forceActive: (_category, _args, router) => router.currentURL.includes("order=carptalk_votes"),
  });
});
