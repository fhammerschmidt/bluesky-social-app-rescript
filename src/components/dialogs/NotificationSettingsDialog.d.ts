import {type NotificationSettingsPreferenceName} from '#/state/queries/notifications/notificationSettingsQuery'
import type * as Dialog from '#/components/Dialog'
import {type Props as SVGIconProps} from '#/components/icons/common'
type NotificationSettingsDialogProps = {
  control: Dialog.DialogControlProps
  name: NotificationSettingsPreferenceName
  syncOthers?: NotificationSettingsPreferenceName[]
  icon: React.ComponentType<SVGIconProps>
  titleText: React.ReactNode
  subtitleText: React.ReactNode
  allowDisableInApp?: boolean
}
export function NotificationSettingsDialog(
  props: NotificationSettingsDialogProps,
): React.ReactNode
