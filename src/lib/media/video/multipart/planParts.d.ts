// Temporary TypeScript boundary until the remaining callers move to ReScript.
import {type PartPlan} from './types'

export function planParts(totalSize: number, partSize: number): PartPlan[]
export function getMissingParts(
  parts: PartPlan[],
  receivedPartNumbers: number[],
): PartPlan[]
