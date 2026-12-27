export type TrendingTopicsWidgetProps = {
  emptyMessage?: string
  shortTitle?: string
  title?: string
  topics?: {
    description?: string
    destination: string
    displayName: string
  }[]
}

declare const widget: {updateSnapshot(props: TrendingTopicsWidgetProps): void}
export default widget
