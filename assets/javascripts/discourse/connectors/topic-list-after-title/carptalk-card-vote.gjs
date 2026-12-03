import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { modifier } from "ember-modifier";
import Control from "../../components/carptalk-vote-control";

export default class CarptalkCardVote extends Component {
  @tracked bar;

  locateBar = modifier((element) => {
    const frame = requestAnimationFrame(() => {
      this.bar = element.closest(".custom-topic-layout")?.querySelector(".custom-topic-layout_bottom-bar");
    });
    return () => cancelAnimationFrame(frame);
  });

  <template>
    {{#if @outletArgs.topic.carptalk_vote_state}}
      <span hidden {{this.locateBar}}></span>
      {{#if this.bar}}
        {{#in-element this.bar insertBefore=null}}
          <Control @record={{@outletArgs.topic}} @topicId={{@outletArgs.topic.id}} />
        {{/in-element}}
      {{/if}}
    {{/if}}
  </template>
}
