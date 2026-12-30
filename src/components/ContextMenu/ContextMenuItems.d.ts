import {type ItemIconProps, type ItemTextProps} from './types'

export function ItemText(props: ItemTextProps): React.ReactNode
export function ItemIcon(props: ItemIconProps): React.ReactNode
export function ItemRadio(props: {selected: boolean}): React.ReactNode
export function LabelText(props: {children: React.ReactNode}): React.ReactNode
export function Divider(): React.ReactNode
