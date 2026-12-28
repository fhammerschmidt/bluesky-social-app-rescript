type HideBottomBarBorderSetter = () => () => void
export function useHideBottomBarBorderSetter(): HideBottomBarBorderSetter
export function useHideBottomBarBorderForScreen(): void
export function useHideBottomBarBorder(): boolean
export function Provider(props: {children: React.ReactNode}): React.ReactElement
export const make: typeof Provider
