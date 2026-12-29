import {type DialogControlProps} from '#/components/Dialog'
export function LinkWarningDialog(): React.JSX.Element
export function CustomLinkWarningDialog(props: {
  control: DialogControlProps
  link?: {href: string; displayText: string; share?: boolean}
}): React.JSX.Element
