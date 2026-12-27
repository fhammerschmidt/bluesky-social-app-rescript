import {type chat} from '#/lexicons'
import {type Convo} from './agent'
export declare function ingest(
  service: Convo,
  events: chat.bsky.convo.getLog.$OutputBody['logs'],
): void
