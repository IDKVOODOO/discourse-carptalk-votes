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

  get down() {
    return this.state?.vote === -1;
  }

  get disabled() {
    return this.busy || !this.currentUser;
  }

  @action
  async choose(direction, event) {
    event.stopPropagation();
    if (this.disabled) {
      return;
    }
    this.busy = true;
    const id = this.args.topicId;
    const previous = this.state;
    const value = previous.vote === direction ? 0 : direction;
    try {
      this.publish(id, { score: previous.score + value - previous.vote, vote: value });
      const result = await ajax(`/carptalk-votes/${id}`, {
        type: "PUT",
        data: { value },
      });
      this.publish(id, result);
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
        <button type="button" disabled={{this.disabled}} aria-label={{i18n "carptalk_votes.up"}}
          aria-pressed={{if this.up "true" "false"}} {{on "click" (fn this.choose 1)}} {{on "carptalk-vote-activate" (fn this.choose 1)}}>↑</button>
        <span aria-live="polite">{{this.state.score}}</span>
        <button type="button" disabled={{this.disabled}} aria-label={{i18n "carptalk_votes.down"}}
          aria-pressed={{if this.down "true" "false"}} {{on "click" (fn this.choose -1)}} {{on "carptalk-vote-activate" (fn this.choose -1)}}>↓</button>
      </span>
    {{/if}}
  </template>
}
