type Gutter = 'compact' | 'base' | 'wide' | 0
type Gutters = {
  paddingTop: number
  paddingRight: number
  paddingBottom: number
  paddingLeft: number
}
export function useGutters(gutter: [Gutter]): Gutters
export function useGutters(gutter: [Gutter, Gutter]): Gutters
export function useGutters(gutter: [Gutter, Gutter, Gutter, Gutter]): Gutters
