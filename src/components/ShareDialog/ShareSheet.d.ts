import {type DialogControlProps} from '#/components/Dialog'
import {type ShareAction, type ShareAppTile} from './ShareRow'
import {type ShareSubject} from './types'

type ShareSheetProps = {
  subject: ShareSubject
  /** Extra actions after "Copy link", e.g. a post's Save toggle. */
  actions?: ShareAction[]
  /**
   * Brand tiles among the installed apps, e.g. a post's Instagram Story.
   * Hidden with the apps for logged-in-only subjects.
   */
  appTiles?: ShareAppTile[]
  /**
   * Runs when it's shared to an app, copied or sent to the system share
   * sheet. Not run for chats.
   */
  onShare?: () => void
  /** Runs before a chat opens with `subject.chatEmbed` attached. */
  onBeforeSendToChat?: () => void
  /** Shown at the bottom, e.g. developer options. */
  children?: React.ReactNode
}

export declare function ShareSheet(
  props: {control: DialogControlProps} & ShareSheetProps,
): React.ReactNode
export declare function ShareSheetOuter(props: ShareSheetProps): React.ReactNode
export declare const make: typeof ShareSheet
