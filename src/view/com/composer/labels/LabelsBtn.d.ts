// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type SelfLabel} from '#/lib/moderation'
export function LabelsBtn(props: {
  labels: SelfLabel[]
  lockedLabels?: SelfLabel[]
  onChange: (v: SelfLabel[]) => void
}): React.JSX.Element
