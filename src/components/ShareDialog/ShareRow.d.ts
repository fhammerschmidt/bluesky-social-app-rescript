import {type Props as SVGIconProps} from '#/components/icons/common'
import {type SharePlatformId} from './catalog'
import {type BrandAppearance} from './SharePlatformIcon'
import {type ShareSubject} from './types'

/** A brand tile in the apps row. See `appTiles` on `ShareRow`. */
export type ShareAppTile = Omit<ShareAction, 'icon' | 'active' | 'stayOpen'> & {
  appearance: BrandAppearance
  /**
   * Shows the tile before this platform, or where it would be if it isn't
   * installed. At the start of the row if unset.
   */
  before?: SharePlatformId
}

/**
 * A non-platform item in the row, e.g. "Copy link", drawn as a neutral tile.
 */
export type ShareAction = {
  id: string
  label: string
  /** Read by screen readers instead of `label`, e.g. to describe a toggle. */
  accessibilityLabel?: string
  icon: React.ComponentType<SVGIconProps>
  /** Tints the tile and icon blue, for a toggle that's on. */
  active?: boolean
  /** Keeps the sheet open, so a toggle can show its new state. */
  stayOpen?: boolean
  /** Runs after the sheet has closed, unless `stayOpen`. */
  onPress: () => void
}

export declare function ShareRow(props: {
  /** Which platforms to show, in order. Usually the installed ones. */
  platformIds: readonly SharePlatformId[]
  /**
   * Brand tiles in the apps row that open something of ours rather than a
   * share link, like the Instagram story screen. Placed by their `before`.
   */
  appTiles?: ShareAppTile[]
  /** Actions shown in the second row, under the platforms. */
  actions?: ShareAction[]
  /** What's shared: filled in when an app opens, and logged. */
  subject: ShareSubject
  /** Runs when an app is picked, after it's logged. */
  onShare: () => void
  /**
   * Shows a hint in the sheet, e.g. "Link copied – paste it in Discord". A
   * toast would be hidden behind the sheet.
   */
  onPasteHint: (message: string) => void
}): React.ReactNode
export declare const make: typeof ShareRow
