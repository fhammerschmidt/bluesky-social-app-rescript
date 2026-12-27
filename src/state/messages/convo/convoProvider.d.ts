import type {ActiveConvoStates} from './convoActive'
import type {ConvoState} from './ConvoStateTypes'
export * from './convoActive'
export declare function useConvo(): ConvoState
export declare function useConvoActive(): ActiveConvoStates
export declare function ConvoProvider(props: {
  convoId: string
  children: React.ReactNode
}): React.ReactNode
