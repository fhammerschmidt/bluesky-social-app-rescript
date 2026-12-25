import {createElement, isValidElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type SavedFeedItem} from '#/state/queries/feedQueries'
import {IconCircle} from '#/components/IconCircle'
import * as Port from '../feedsListRows'
type Props = Record<string, unknown>
const mockTrace: unknown[][] = []
const mockGestureTrace: string[] = []
let mockWeb = false
let mockHovered: boolean | null | undefined = false
let mockPressed: boolean | null | undefined = false
const extra = Symbol('SDK additional field')
const mockAtom = (key: PropertyKey) => ({[String(key)]: true})
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => mockAtom(key)}),
  useTheme: () => ({
    palette: {white: '#fff', primary_500: '#06f', primary_50: '#def'},
    atoms: {
      border_contrast_low: {borderColor: '#ddd'},
      bg_contrast_25: {backgroundColor: '#eee'},
      text: {color: '#222'},
      text_contrast_high: {color: '#444'},
      text_contrast_low: {color: '#888'},
    },
  }),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/lib/constants', () => ({
  TIMELINE_SAVED_FEED: {value: 'following'},
  DISCOVER_FEED_URI: 'at://did:plc:a/app.bsky.feed.generator/discover',
}))
jest.mock('#/view/com/util/text/Text', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/FeedCard', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Header = (p: Props) => {
    mockTrace.push(['header', p])
    return R.createElement(View, {}, p.children as ReactNode)
  }
  const Avatar = (p: Props) => {
    mockTrace.push(['avatar', p])
    return null
  }
  const TitleAndByline = (p: Props) => {
    mockTrace.push(['byline', p])
    return R.createElement(Text, {}, p.title as string)
  }
  const AvatarPlaceholder = (p: Props) => {
    mockTrace.push(['avatarPlaceholder', p])
    return null
  }
  const TitleAndBylinePlaceholder = (p: Props) => {
    mockTrace.push(['titlePlaceholder', p])
    return null
  }
  const Link = (p: Props) => {
    mockTrace.push(['feed link', p])
    return R.createElement(
      View,
      {},
      (p.children as (p: Props) => ReactNode)({
        get hovered() {
          mockGestureTrace.push('hovered')
          return mockHovered
        },
        get pressed() {
          mockGestureTrace.push('pressed')
          return mockPressed
        },
      }),
    )
  }
  return {
    Header,
    CardHeader$make: Header,
    Avatar,
    CardAvatar$make: Avatar,
    TitleAndByline,
    Byline$make: TitleAndByline,
    AvatarPlaceholder,
    TitleAndBylinePlaceholder,
    Link,
  }
})
jest.mock('#/components/ListCard', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Feed = jest.requireMock<typeof import('#/components/FeedCard')>(
    '#/components/FeedCard',
  )
  const TitleAndByline = (p: Props) => {
    mockTrace.push(['list byline', p])
    return R.createElement(Text, {}, p.title as string)
  }
  return {
    Header: Feed.Header,
    Avatar: Feed.Avatar,
    TitleAndByline,
    Byline$make: TitleAndByline,
    Link: (p: Props) => {
      mockTrace.push(['list link', p])
      return R.createElement(
        View,
        {},
        (p.children as (p: Props) => ReactNode)({
          get hovered() {
            mockGestureTrace.push('hovered')
            return mockHovered
          },
          get pressed() {
            mockGestureTrace.push('pressed')
            return mockPressed
          },
        }),
      )
    },
  }
})
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: (p: Props) => {
    mockTrace.push(['chevron', p])
    return null
  },
}))
jest.mock('#/components/icons/SvgIconFilterTimeline', () => ({
  FilterTimeline_Stroke2_Corner0_Rounded: (p: Props) => {
    mockTrace.push(['timelineIcon', p])
    return null
  },
}))
jest.mock('#/components/icons/SvgIconListMagnifyingGlass', () => ({
  ListMagnifyingGlass_Stroke2_Corner0_Rounded: (p: Props) => {
    mockTrace.push(['searchIcon', p])
    return null
  },
}))
jest.mock('#/components/icons/SvgIconListSparkle', () => ({
  ListSparkle_Stroke2_Corner0_Rounded: (p: Props) => {
    mockTrace.push(['listIcon', p])
    return null
  },
}))
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (isValidElement(v))
    return {
      type: typeof v.type === 'string' ? v.type : 'component',
      props: normalize(v.props),
    }
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(k => [k, normalize(Reflect.get(v, k))]),
    )
  return v
}
const mockIcon = (p: Props) => {
  mockTrace.push(['circleIcon', p])
  return null
}
function circle(
  Component: typeof IconCircle,
  size: Parameters<typeof IconCircle>[0]['size'],
  style: Parameters<typeof IconCircle>[0]['style'],
  iconStyle: Parameters<typeof IconCircle>[0]['iconStyle'],
) {
  mockTrace.length = 0
  const screen = render(
    createElement(Component, {
      icon: mockIcon as Parameters<typeof IconCircle>[0]['icon'],
      size,
      style,
      iconStyle,
    }),
  )
  const result = {tree: normalize(screen.toJSON()), trace: normalize(mockTrace)}
  screen.unmount()
  return result
}
function row(
  C: typeof Port.FeedOrFollowing,
  kind: 'timeline' | 'feed' | 'list',
  locale: 'en' | 'de',
  hovered: boolean | null | undefined,
  pressed: boolean | null | undefined,
  discover: boolean,
) {
  mockTrace.length = 0
  mockGestureTrace.length = 0
  mockHovered = hovered
  mockPressed = pressed
  const getterTrace: string[] = []
  const config = {id: 'row', type: kind, pinned: true, value: 'following'}
  const view = {
    get uri() {
      getterTrace.push('uri')
      return discover
        ? 'at://did:plc:a/app.bsky.feed.generator/discover'
        : 'at://did:plc:a/app.bsky.feed.generator/custom'
    },
    get displayName() {
      getterTrace.push('displayName')
      return 'Custom'
    },
    get name() {
      getterTrace.push('name')
      return 'My List'
    },
    get avatar() {
      getterTrace.push('avatar')
      return 'https://example.invalid/avatar'
    },
  }
  const raw = {
    get type() {
      getterTrace.push('type')
      return kind
    },
    get config() {
      getterTrace.push('config')
      return config
    },
    get view() {
      getterTrace.push('view')
      return kind === 'timeline' ? undefined : view
    },
    get testID() {
      getterTrace.push('override testID')
      return 'overridden'
    },
    get [extra]() {
      getterTrace.push('symbol')
      return 42
    },
  } as unknown as SavedFeedItem
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(C, {savedFeed: raw})),
  )
  const before = getterTrace.slice()
  const link = mockTrace.find(
    x => x[0] === 'feed link' || x[0] === 'list link',
  )?.[1] as Props | undefined
  const result = {
    tree: normalize(screen.toJSON()),
    trace: normalize(mockTrace),
    getters: before,
    gesture: mockGestureTrace.slice(),
    configIdentity: link?.config === config,
    viewIdentity: link?.view === view,
    symbol: link ? Reflect.get(link, extra) : undefined,
  }
  screen.unmount()
  return result
}
function header(C: () => ReactNode, locale: 'en' | 'de', web: boolean) {
  mockTrace.length = 0
  mockWeb = web
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(createElement(I18nProvider, {i18n}, createElement(C)))
  const result = {tree: normalize(screen.toJSON()), trace: normalize(mockTrace)}
  screen.unmount()
  return result
}
it('preserves IconCircle size defaults and raw style arrays passed to the actual icon', () => {
  const normal = circle(IconCircle, undefined, undefined, undefined)
  expect(normal.tree).toMatchObject({
    props: {
      style: [
        {justify_center: true},
        {align_center: true},
        {rounded_full: true},
        {width: 64, height: 64, backgroundColor: '#def'},
        undefined,
      ],
    },
  })
  expect(normal.trace).toEqual([
    ['circleIcon', {size: 'xl', style: [{color: '#06f'}, undefined]}],
  ])
  const large = circle(IconCircle, 'lg', {margin: 4}, {opacity: 0.4})
  expect(large.tree).toMatchObject({
    props: {
      style: [
        {justify_center: true},
        {align_center: true},
        {rounded_full: true},
        {width: 52, height: 52, backgroundColor: '#def'},
        {margin: 4},
      ],
    },
  })
  expect(large.trace).toEqual([
    ['circleIcon', {size: 'lg', style: [{color: '#06f'}, {opacity: 0.4}]}],
  ])
})
it('uses the localized following/discover names without rebuilding SDK views', () => {
  const timeline = row(
    Port.FeedOrFollowing,
    'timeline',
    'de',
    false,
    false,
    false,
  )
  expect(timeline.getters).toEqual(['type'])
  expect(JSON.stringify(timeline.tree)).toContain('Folge ich')
  const discover = row(
    Port.FeedOrFollowing,
    'feed',
    'de',
    true,
    undefined,
    true,
  )
  expect(JSON.stringify(discover.tree)).toContain('Entdecken')
  expect(discover.configIdentity).toBe(true)
  expect(discover.viewIdentity).toBe(true)
  expect(discover.symbol).toBe(42)
  expect(discover.getters).toEqual([
    'type',
    'type',
    'view',
    'displayName',
    'type',
    'config',
    'view',
    'override testID',
    'symbol',
    'view',
    'avatar',
    'view',
    'uri',
    'uri',
  ])
  expect(discover.gesture).toEqual(['hovered', 'pressed'])
  expect(discover.trace).toContainEqual([
    'feed link',
    expect.objectContaining({testID: 'overridden'}),
  ])
})
it('preserves list render-prop getter order, SDK identities and independent hover/press style', () => {
  const list = row(Port.FeedOrFollowing, 'list', 'en', false, true, false)
  expect(list.getters).toEqual([
    'type',
    'type',
    'view',
    'name',
    'type',
    'config',
    'view',
    'override testID',
    'symbol',
    'view',
    'avatar',
    'view',
    'name',
  ])
  expect(list.gesture).toEqual(['hovered', 'pressed'])
  expect(list.configIdentity && list.viewIdentity).toBe(true)
  expect(list.symbol).toBe(42)
  expect(JSON.stringify(list.tree)).toContain('backgroundColor')
  const inactive = row(Port.FeedOrFollowing, 'list', 'en', false, false, false)
  expect(JSON.stringify(inactive.tree)).not.toContain('backgroundColor')
  expect(inactive.tree).toMatchObject({
    children: [{props: {style: [expect.any(Array), false]}}],
  })
  const absent = row(
    Port.FeedOrFollowing,
    'list',
    'en',
    false,
    undefined,
    false,
  )
  expect(absent.tree).toMatchObject({
    children: [{props: {style: [expect.any(Array), undefined]}}],
  })
})
it('renders original placeholder and platform-specific localized section headers', () => {
  expect(header(Port.SavedFeedPlaceholder, 'en', false).trace).toContainEqual([
    'avatarPlaceholder',
    {size: 28},
  ])
  const native = header(Port.FeedsSavedHeader, 'en', false)
  expect(native.tree).toMatchObject({
    props: {
      style: [
        {flexDirection: 'row-reverse'},
        expect.any(Object),
        expect.any(Object),
        expect.any(Object),
        expect.any(Object),
      ],
    },
  })
  expect(JSON.stringify(native.tree)).toContain('My Feeds')
  const web = header(Port.FeedsAboutHeader, 'en', true)
  expect(web.tree).toMatchObject({
    props: {
      style: [
        {flex_row: true},
        expect.any(Object),
        expect.any(Object),
        expect.any(Object),
        expect.any(Object),
      ],
    },
  })
  expect(JSON.stringify(web.tree)).toContain('Discover New Feeds')
  const german = header(Port.FeedsSavedHeader, 'de', true)
  expect(JSON.stringify(german.tree)).not.toContain('My Feeds')
})
