import Component from "@glimmer/component";
import Control from "./carptalk-vote-control";

export default class CarptalkOpeningVote extends Component {
  static shouldRender({ post }) {
    return post.post_number === 1 && Boolean(post.carptalk_vote_state);
  }

  <template>
    <Control @record={{@post}} @topicId={{@post.topic_id}} ...attributes />
  </template>
}
