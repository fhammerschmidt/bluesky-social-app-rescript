import {type ReactElement} from 'react'

import {type Props as SVGIconProps} from '#/components/icons/common'
import {type IconWithSvgMeta} from '#/components/icons/TEMPLATE'
import {type SupportProvider} from '../profileLinkProviders'
export function linkIcon(provider: SupportProvider | undefined): IconWithSvgMeta
export function ProviderLogo(
  props: SVGIconProps & {provider: SupportProvider | undefined},
): ReactElement
