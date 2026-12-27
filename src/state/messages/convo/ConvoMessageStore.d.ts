import {type Convo} from './agent'
import {type ConvoItem} from './ConvoStateTypes'
export declare function getItems(service: Convo): ConvoItem[]
export declare function isConvoItemMessage(
  item: ConvoItem,
): item is Extract<
  ConvoItem,
  {type: 'message' | 'deleted-message' | 'pending-message'}
>
