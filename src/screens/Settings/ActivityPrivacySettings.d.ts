import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
import {type app} from '#/lexicons'
export function ActivityPrivacySettingsScreen(
  props: NativeStackScreenProps<
    CommonNavigatorParams,
    'ActivityPrivacySettings'
  >,
): React.ReactNode
export function Inner(props: {
  notificationDeclaration: {
    uri?: string
    cid?: string
    value: app.bsky.notification.declaration.Main
  }
}): React.ReactNode
