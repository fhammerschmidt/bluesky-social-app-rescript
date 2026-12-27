import {type Convo} from './agent'
export declare function addReaction(
  service: Convo,
  messageId: string,
  emoji: string,
): Promise<void>
export declare function removeReaction(
  service: Convo,
  messageId: string,
  emoji: string,
): Promise<void>
