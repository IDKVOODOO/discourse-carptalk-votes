import PostLikedUsersMenu from "discourse/components/post/menu/liked-users-menu";
import { guidFor } from "@ember/object/internals";
import { isTesting } from "discourse/lib/environment";
import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action, set } from "@ember/object";
import { service } from "@ember/service";
import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import { i18n } from "discourse-i18n";

export default class CarptalkVoteControl extends Component {
  @service currentUser;
  @service menu;

  get countId() {
    return `carptalk-like-count-${guidFor(this)}`;
  }

  get countExpanded() {
    return this.menu.getByIdentifier("post-liked-users-menu")?.id === this.countId;
  }

  @action
  showLikers(event) {
    event.stopPropagation();
    if (!this.state?.score || !this.state.post_id) {
      return;
    }
    this.menu.show(event.currentTarget, {
      identifier: "post-liked-users-menu",
      component: PostLikedUsersMenu,
      modalForMobile: true,
      closeOnScroll: !isTesting(),
      arrow: true,
      placement: "bottom",
      offset: 15,
      data: { post: { id: this.state.post_id, likeCount: this.state.score } },
    });
  }

  @tracked display;
  @tracked busy = false;

  constructor() {
    super(...arguments);
    window.addEventListener("carptalk-votes:changed", this.receive);
  }

  willDestroy() {
    window.removeEventListener("carptalk-votes:changed", this.receive);
    super.willDestroy(...arguments);
  }

  @action
  receive({ detail: { id, state } }) {
    if (String(this.args.topicId) === String(id)) {
      this.display = { id, state };
      set(this.args.record, "carptalk_vote_state", state);
    }
  }

  get state() {
    return this.display && String(this.display.id) === String(this.args.topicId)
      ? this.display.state
      : this.args.record.carptalk_vote_state;
  }

  publish(id, state) {
    window.dispatchEvent(new CustomEvent("carptalk-votes:changed", { detail: { id, state } }));
  }

  get up() {
    return this.state?.vote === 1;
  }

  get disableUp() {
    return this.busy || !this.currentUser || this.state?.own_post || this.up;
  }

  get disableDown() {
    return this.busy || !this.currentUser || !this.up;
  }

  @action
  async choose(direction, event) {
    event.stopPropagation();
    if (direction === 1 ? this.disableUp : this.disableDown) {
      return;
    }
    this.busy = true;
    const id = this.args.topicId;
    const previous = this.state;
    const value = direction === 1 ? 1 : 0;
    try {
      this.publish(id, { ...previous, score: previous.score + value - previous.vote, vote: value });
      const result = await ajax(value ? "/post_actions" : `/post_actions/${previous.post_id}`, {
        type: value ? "POST" : "DELETE",
        data: { id: previous.post_id, post_action_type_id: 2 },
      });
      const post = result?.post ?? result;
      this.publish(id, post?.carptalk_vote_state ?? {
        ...previous, score: post?.like_count ?? previous.score + value - previous.vote, vote: value,
      });
    } catch (error) {
      this.publish(id, previous);
      popupAjaxError(error);
    } finally {
      if (!this.isDestroying && !this.isDestroyed) {
        this.busy = false;
      }
    }
  }

  <template>
    {{#if this.state}}
      <span class="carptalk-votes" ...attributes>
        <button type="button" disabled={{this.disableUp}} aria-label={{i18n "carptalk_votes.up"}}
          aria-pressed={{if this.up "true" "false"}} {{on "click" (fn this.choose 1)}} {{on "carptalk-vote-activate" (fn this.choose 1)}}>↑</button>
        <span aria-live="polite">
          {{#if this.state.score}}
            <button type="button" class="carptalk-like-count" id={{this.countId}}
              aria-label={{i18n "post.sr_post_like_count_button" count=this.state.score}}
              aria-haspopup="dialog" aria-expanded={{if this.countExpanded "true" "false"}}
              {{on "click" this.showLikers}} {{on "carptalk-vote-activate" this.showLikers}}
            >{{this.state.score}}</button>
          {{else}}
            0
          {{/if}}
        </span>
        <button type="button" disabled={{this.disableDown}} aria-label={{i18n "carptalk_votes.down"}}
           {{on "click" (fn this.choose -1)}} {{on "carptalk-vote-activate" (fn this.choose -1)}}>↓</button>
      </span>
    {{/if}}
  </template>
}
