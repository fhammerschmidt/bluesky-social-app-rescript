export type TooltipColor = 'default' | 'primary' | 'outlined'
export function SheetCompatProvider(props: {
  children: React.ReactNode
}): React.ReactNode
export function Provider(props: {children: React.ReactNode}): React.ReactNode
export function Outer(props: {
  children: React.ReactNode
  position?: 'top' | 'bottom'
  color?: TooltipColor
  maxWidth?: number
  modal?: boolean
  visible: boolean
  onVisibleChange: (visible: boolean) => void
}): React.ReactNode
export function Target(props: {children: React.ReactNode}): React.ReactNode
export function Content(props: {
  children: React.ReactNode
  label: string
}): React.ReactNode
export function BubbleText(props: {
  children: React.ReactNode
  label: string
}): React.ReactNode
