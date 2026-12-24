import {type InviteThemeKey} from '../themes'
export function ThemePicker(props: {
  value: InviteThemeKey
  onChange: (next: InviteThemeKey) => void
}): React.ReactNode
