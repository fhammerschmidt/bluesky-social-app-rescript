import {type tokens, type ViewStyleProp} from '#/alf'
export function GradientFill(
  props: ViewStyleProp & {
    gradient:
      | typeof tokens.gradients.primary
      | typeof tokens.gradients.sky
      | typeof tokens.gradients.midnight
      | typeof tokens.gradients.sunrise
      | typeof tokens.gradients.sunset
      | typeof tokens.gradients.bonfire
      | typeof tokens.gradients.summer
      | typeof tokens.gradients.nordic
  },
): React.ReactElement
export const make: typeof GradientFill
