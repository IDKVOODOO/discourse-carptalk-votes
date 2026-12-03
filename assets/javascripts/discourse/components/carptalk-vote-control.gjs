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
  @service appEvents;
  @tracked busy = false;

  constructor() {
    super(...arguments);
    this.appEvents.on("carptalk-votes:changed", this, "receive");
  }

  willDestroy() {
    this.appEvents.off("carptalk-votes:changed", this, "receive");
    super.willDestroy(...arguments);
  }

  receive(id, state) {
    if (String(this.args.topicId) === String(id)) {
      set(this.args.record, "carptalk_vote_state", state);
    }
  }

  get state() {
    return this.args.record.carptalk_vote_state;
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
    try {
      const result = await ajax(`/carptalk-votes/${id}`, {
        type: "PUT",
        data: { value: this.state.vote === direction ? 0 : direction },
      });
      this.appEvents.trigger("carptalk-votes:changed", id, result);
    } catch (error) {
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
