import {type ImageSourcePropType} from 'react-native'

import {type Props as SVGIconProps} from '#/components/icons/common'
import {type SharePlatformId} from './catalog'

export type BrandAppearance =
  | {
      /**
       * The logo, drawn in white. The full-color logos in `./icons` (Gmail,
       * Mail, Snapchat) draw their own colors.
       */
      icon: React.ComponentType<SVGIconProps>
      /** Brand color, used to fill the circle behind the logo. */
      color: string
      /**
       * Top and bottom colors of a vertical gradient drawn over `color`, for
       * brands whose icon fades (Mail).
       */
      gradient?: [top: string, bottom: string]
      /** Adds a hairline so a black or white tile doesn't blend into the sheet. */
      outline?: boolean
      /** Logo width as a fraction of `LOGO_REFERENCE_SIZE`. See below. */
      scale: number
      /**
       * The logo's optical center in its 24x24 viewBox, moved to the middle of
       * the circle. See below.
       */
      center: [x: number, y: number]
    }
  | {
      /**
       * A full-color logo clipped to the circle, for marks that can't be a
       * white glyph (Instagram's gradient, Germ's).
       */
      image: ImageSourcePropType
    }

export declare function useSharePlatformLabel(id: SharePlatformId): string
export declare function SharePlatformIcon(props: {
  id: SharePlatformId
  size: number
  pressed?: boolean
}): React.ReactNode
export declare const INSTAGRAM_APPEARANCE: BrandAppearance
export declare function BrandIcon(props: {
  appearance: BrandAppearance
  gradientId: string
  size: number
  pressed?: boolean
}): React.ReactNode
export declare const make: typeof SharePlatformIcon
