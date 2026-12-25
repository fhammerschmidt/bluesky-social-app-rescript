import {type DialogControlProps} from '#/components/Dialog'
export function BetaFeaturesFeedbackDialog(props: {
  control: DialogControlProps
  description?: string
  betaFeatures: {key: string; name: string}[]
}): React.ReactElement
export const make: typeof BetaFeaturesFeedbackDialog
