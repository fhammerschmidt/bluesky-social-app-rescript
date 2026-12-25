import {type GapFillOutcome} from './queries/postFeed'
export type GapRowStatus = 'idle' | 'filling' | 'failed'
export function gapRowStatusAfterFill(outcome: GapFillOutcome): GapRowStatus
