export * from '@bsky.app/alf/dist/tokens'
export const color: {
  readonly temp_purple: typeof import('@bsky.app/alf/dist/tokens').labelerColor.purple
  readonly temp_purple_dark: typeof import('@bsky.app/alf/dist/tokens').labelerColor.purple_dark
}
export const gradients: {
  readonly primary: {
    readonly values: readonly [
      readonly [0, '#054CFF'],
      readonly [0.4, '#1085FE'],
      readonly [0.6, '#1085FE'],
      readonly [1, '#59B9FF'],
    ]
    readonly hover_value: '#1085FE'
  }
  readonly sky: {
    readonly values: readonly [readonly [0, '#0A7AFF'], readonly [1, '#59B9FF']]
    readonly hover_value: '#0A7AFF'
  }
  readonly midnight: {
    readonly values: readonly [readonly [0, '#022C5E'], readonly [1, '#4079BC']]
    readonly hover_value: '#022C5E'
  }
  readonly sunrise: {
    readonly values: readonly [
      readonly [0, '#4E90AE'],
      readonly [0.4, '#AEA3AB'],
      readonly [0.8, '#E6A98F'],
      readonly [1, '#F3A84C'],
    ]
    readonly hover_value: '#AEA3AB'
  }
  readonly sunset: {
    readonly values: readonly [
      readonly [0, '#6772AF'],
      readonly [0.6, '#B88BB6'],
      readonly [1, '#FFA6AC'],
    ]
    readonly hover_value: '#B88BB6'
  }
  readonly summer: {
    readonly values: readonly [
      readonly [0, '#FF6A56'],
      readonly [0.3, '#FF9156'],
      readonly [1, '#FFDD87'],
    ]
    readonly hover_value: '#FF9156'
  }
  readonly nordic: {
    readonly values: readonly [readonly [0, '#083367'], readonly [1, '#9EE8C1']]
    readonly hover_value: '#3A7085'
  }
  readonly bonfire: {
    readonly values: readonly [
      readonly [0, '#203E4E'],
      readonly [0.4, '#755B62'],
      readonly [0.8, '#CD7765'],
      readonly [1, '#EF956E'],
    ]
    readonly hover_value: '#755B62'
  }
}
