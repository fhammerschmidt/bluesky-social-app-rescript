import {
  type ComponentProps,
  createElement as mockCreateElement,
  type ReactElement,
} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {HomeHeader} from './HomeHeader'

type Props = ComponentProps<typeof HomeHeader>
type TabProps = {
  onPressSelected: () => void
  selectedPage: number
  onSelect: (index: number) => void
  testID?: string
  items: string[]
  dragProgress: unknown
  dragState: unknown
  transparent: boolean
}
let mockSession = true
let mockTab: TabProps
let mockAnchor: unknown
const mockTrace: unknown[][] = []
const mockNavigation = {
  navigate(this: unknown, screen: string) {
    mockTrace.push(['navigate', this === mockNavigation, screen])
    return 'ignored navigation result'
  },
}
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/constants', () => ({
  TIMELINE_SAVED_FEED: {value: 'following'},
  DISCOVER_FEED_URI: 'discover',
}))
jest.mock('#/view/com/home/HomeHeaderLayout', () => {
  const component = ({
    children,
    tabBarAnchor,
  }: {
    children: ReactElement
    tabBarAnchor: unknown
  }) => {
    mockAnchor = tabBarAnchor
    return mockCreateElement(MockView, {}, children)
  }
  return {HomeHeaderLayout: component, make: component}
})
jest.mock('#/view/com/pager/TabBar', () => ({
  TabBar: (props: TabProps) => {
    mockTab = props
    return mockCreateElement(MockView, {testID: props.testID})
  },
}))
const i18n = setupI18n({
  locale: 'en',
  messages: {
    en: {},
    de: {CF9uW8: 'Gefolgt', '2IK+0d': 'Entdecken', '2PjPgv': 'Feeds DE'},
  },
})
const following = {displayName: 'fallback', uri: 'following'}
const discover = {displayName: 'fallback', uri: 'discover'}
const custom = {displayName: 'Custom', uri: 'custom'}
const dragProgress = {value: 0}
const dragState = {value: 'idle'}
const onPressSelected = () => mockTrace.push(['press'])
const onSelect = (index: number) => {
  mockTrace.push(['select', index])
  return 'ignored callback result'
}
const anchor = mockCreateElement(MockView, {testID: 'anchor'})
const props = (feeds: Props['feeds'], select: Props['onSelect'] = onSelect) =>
  ({
    feeds,
    onSelect: select,
    onPressSelected,
    selectedPage: 1,
    testID: 'tabs',
    dragProgress,
    dragState,
    tabBarAnchor: anchor,
  }) as unknown as Props
beforeEach(() => {
  mockTrace.length = 0
  mockSession = true
  i18n.activate('en')
})

describe('Home header', () => {
  const Component = HomeHeader
  const cases = [false, true].flatMap(session =>
    [[], [following], [following, discover], [custom], [following, custom]].map(
      feeds => ({session, feeds}),
    ),
  )
  test.each(cases)(
    'keeps tab labels and terminal action $session $feeds',
    ({session, feeds}) => {
      mockSession = session
      const p = props(feeds)
      const r = render(
        mockCreateElement(
          I18nProvider,
          {i18n},
          mockCreateElement(Component, p),
        ),
      )
      expect(r.getByTestId('tabs')).toBeTruthy()
      const hasCustom = session && feeds.some(f => f.uri !== 'following')
      const expected = feeds.map(f =>
        f.uri === 'following'
          ? 'Following'
          : f.uri === 'discover'
            ? 'Discover'
            : f.displayName,
      )
      if (!hasCustom) expected.push('Feeds ✨')
      expect(mockTab.items).toEqual(expected)
      expect(mockTab.selectedPage).toBe(1)
      expect(mockTab.onPressSelected).toBe(onPressSelected)
      expect(mockTab.dragProgress).toBe(dragProgress)
      expect(mockTab.dragState).toBe(dragState)
      expect(mockTab.transparent).toBe(true)
      expect(mockAnchor).toBe(anchor)
      const last = expected.length - 1
      expect(mockTab.onSelect(last)).toBeUndefined()
      expect(mockTrace).toEqual([
        hasCustom ? ['select', last] : ['navigate', true, 'Feeds'],
      ])
      expect(mockTab.onSelect(-1)).toBeUndefined()
      expect(mockTrace.at(-1)).toEqual(['select', -1])
    },
  )
  test('uses the injected locale and preserves callback identity when only names change', () => {
    const p = props([following, custom])
    const element = (value: Props) =>
      mockCreateElement(
        I18nProvider,
        {i18n},
        mockCreateElement(Component, value),
      )
    const r = render(element(p))
    const firstSelect = mockTab.onSelect
    const firstItems = mockTab.items
    r.rerender(element(p))
    expect(mockTab.onSelect).toBe(firstSelect)
    expect(mockTab.items).toBe(firstItems)
    const changed = props([following, {...custom, displayName: 'New name'}])
    r.rerender(element(changed))
    expect(mockTab.onSelect).toBe(firstSelect)
    expect(mockTab.items).toEqual(['Following', 'New name'])
    act(() => i18n.activate('de'))
    expect(mockTab.items).toEqual(['Gefolgt', 'New name'])
    expect(mockTab.onSelect).toBe(firstSelect)
    mockSession = false
    r.rerender(element(changed))
    expect(mockTab.items).toEqual(['Gefolgt', 'New name', 'Feeds DE'])
    expect(mockTab.onSelect).not.toBe(firstSelect)
  })
  test('allows an absent selection callback without losing the explore action', () => {
    const p = {...props([following]), onSelect: undefined}
    render(
      mockCreateElement(I18nProvider, {i18n}, mockCreateElement(Component, p)),
    )
    expect(mockTab.onSelect(0)).toBeUndefined()
    expect(mockTrace).toEqual([])
    expect(mockTab.onSelect(1)).toBeUndefined()
    expect(mockTrace).toEqual([['navigate', true, 'Feeds']])
  })
  test('preserves raw absent platform props and nullable selection identity', () => {
    const first = {
      ...props([following]),
      onSelect: undefined,
      dragProgress: undefined,
      dragState: undefined,
      tabBarAnchor: null,
      testID: undefined,
    } as unknown as Props
    const element = (value: Props) =>
      mockCreateElement(
        I18nProvider,
        {i18n},
        mockCreateElement(Component, value),
      )
    const result = render(element(first))
    expect(Object.hasOwn(mockTab, 'dragProgress')).toBe(true)
    expect(Object.hasOwn(mockTab, 'dragState')).toBe(true)
    expect(Object.hasOwn(mockTab, 'testID')).toBe(true)
    expect(mockTab.dragProgress).toBeUndefined()
    expect(mockTab.dragState).toBeUndefined()
    expect(mockAnchor).toBeNull()
    const selected = mockTab.onSelect
    result.rerender(element({...first, onSelect: null} as unknown as Props))
    expect(mockTab.onSelect).not.toBe(selected)
    expect(mockTab.onSelect(0)).toBeUndefined()
    expect(mockTrace).toEqual([])
  })
})
