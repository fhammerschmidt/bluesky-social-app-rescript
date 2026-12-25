import {type TextStyleProp, type ViewStyleProp} from '#/alf'
import {type Props} from '#/components/icons/common'
import {type Growth_Stroke2_Corner0_Rounded as Growth} from '#/components/icons/SvgIconGrowth'
export function IconCircle(
  props: ViewStyleProp & {
    icon: typeof Growth
    size?: Props['size']
    iconStyle?: TextStyleProp['style']
  },
): React.ReactNode
