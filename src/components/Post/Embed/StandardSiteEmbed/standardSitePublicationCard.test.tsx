import {type ComponentType, type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {PublicationCard, PublicationFooter} from './StandardSitePublicationCard'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
let mockWeb = true
const colors = {custom: true, accent: '#123456', accentForeground: '#abcdef'}
const view: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/article',
  title: 'Article',
  description: 'Description',
  source: {
    uri: 'https://example.test/publication',
    title: '😀 Publication',
    icon: 'https://example.test/icon.png',
  },
}
jest.mock('#/alf', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext(true)
  return {
    atoms: new Proxy(
      {},
      {
        get: (_target, key) =>
          key === 'rounded_sm'
            ? {borderRadius: 4}
            : key === 'rounded_lg'
              ? {borderRadius: 12}
              : {[String(key)]: true},
      },
    ),
    useBreakpoints: () => ({gtPhone: useContext(Context)}),
    WidthProvider: Context.Provider,
    useTheme: () => ({
      atoms: {
        bg: {backgroundColor: 'normal'},
        bg_contrast_25: {backgroundColor: 'active'},
        border_contrast_low: {borderColor: 'low'},
        border_contrast_high: {borderColor: 'high'},
        text: {color: 'text'},
        text_contrast_medium: {color: 'medium'},
      },
    }),
    web: (props: unknown) => (mockWeb ? props : undefined),
  }
})
const {WidthProvider} = jest.requireMock<{
  WidthProvider: ComponentType<{value: boolean; children: ReactNode}>
}>('#/alf')
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(Host, {testID: kind}, props.children)
  }
}
jest.mock('#/components/Link', () => ({Link: mockComponent('link')}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: mockComponent('avatar'),
}))
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: mockComponent('inset'),
}))
jest.mock('#/components/icons/community/SvgIconCommunityStandardSite', () => ({
  StandardSite: mockComponent('standard'),
}))
jest.mock('./StandardSiteMetaRow', () => {
  const StandardSiteMetaRow = mockComponent('meta')
  return {StandardSiteMetaRow, make: StandardSiteMetaRow}
})
jest.mock('./StandardSiteSubscribeButton', () => {
  const SubscribeButton = mockComponent('subscribe')
  return {SubscribeButton, make: SubscribeButton}
})
jest.mock('#/components/Typography', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Text: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Text: (props: Captured) => {
      mockCapture('text', props)
      return createElement(Host, {}, props.children)
    },
  }
})
function provider(children: ReactNode, wide = true, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return (
    <I18nProvider i18n={i18n}>
      <WidthProvider value={wide}>{children}</WidthProvider>
    </I18nProvider>
  )
}
function captured(kind: string) {
  const entry = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(entry).toBeDefined()
  return entry![1]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = true
})
test('wide publication card forwards exact primary ref and focus, subscribe only takes tab and focus', () => {
  const ref = jest.fn()
  const onFocus = jest.fn(function (this: unknown, _event: unknown) {
    return this
  })
  const onPress = jest.fn()
  const onLongPress = jest.fn()
  const onEmbedInteractionCallback = jest.fn()
  const style = {marginTop: 8}
  const linkProps = {ref, tabIndex: 0 as const, onFocus}
  const v = render(
    provider(
      <PublicationCard
        view={view}
        themeColors={colors}
        preview
        style={style}
        linkProps={linkProps}
        onPress={onPress}
        onLongPress={onLongPress}
        onEmbedInteractionCallback={onEmbedInteractionCallback}
      />,
    ),
  )
  const link = captured('link')
  expect(link).toMatchObject({
    to: view.source?.uri,
    shouldProxy: true,
    label: 'View 😀 Publication',
    ref,
    tabIndex: 0,
    onPress,
    onLongPress,
    style: [{absolute: true}, {inset_0: true}],
  })
  const subscribe = captured('subscribe')
  expect(subscribe).toMatchObject({
    view,
    preview: true,
    style: [false],
    linkProps: {tabIndex: 0, onFocus},
    onEmbedInteractionCallback,
  })
  expect(subscribe.view).toBe(view)
  expect(Object.hasOwn(subscribe.linkProps as object, 'ref')).toBe(false)
  expect(captured('avatar')).toStrictEqual({
    avatar: view.source?.icon,
    noBorder: true,
    type: 'labeler',
    size: 40,
    extraAviStyle: {borderRadius: 4},
  })
  expect(captured('meta')).toStrictEqual({
    view,
    preview: true,
    type: 'publication',
  })
  const event = {nativeEvent: {target: 10}}
  act(() => {
    ;(link.onFocus as (event: unknown) => void)(event)
  })
  expect(onFocus).toHaveBeenCalledWith(event)
  expect(onFocus.mock.contexts[0]).toBe(linkProps)
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              Array.isArray(s) &&
              s.some(
                (x: unknown) =>
                  !!x &&
                  typeof x === 'object' &&
                  'borderColor' in x &&
                  x.borderColor === 'high',
              ),
          ),
      ),
  ).toBe(true)
  act(captured('link').onBlur as () => void)
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              Array.isArray(s) &&
              s.some(
                (x: unknown) =>
                  !!x &&
                  typeof x === 'object' &&
                  'borderColor' in x &&
                  x.borderColor === 'low',
              ),
          ),
      ),
  ).toBe(true)
})
test('narrow publication keeps original hideSubscribe behavior and unicode fallback icon', () => {
  const withoutIcon = {...view, source: {...view.source!, icon: undefined}}
  const v = render(
    provider(
      <PublicationCard view={withoutIcon} themeColors={colors} hideSubscribe />,
      true,
    ),
  )
  expect(screen.queryByTestId('subscribe')).toBeNull()
  expect(screen.getByText('😀')).toBeTruthy()
  expect(screen.queryByTestId('avatar')).toBeNull()
  v.rerender(
    provider(
      <PublicationCard view={withoutIcon} themeColors={colors} hideSubscribe />,
      false,
    ),
  )
  expect(captured('subscribe').style).toStrictEqual([
    [{w_full: true}, {justify_center: true}],
  ])
})
test('native card omits mouse props, and preserves empty title/description and translated publication label', () => {
  mockWeb = false
  const sparse = {
    ...view,
    description: '',
    source: {...view.source!, title: ''},
  }
  render(
    provider(
      <PublicationCard view={sparse} themeColors={colors} />,
      true,
      'de',
    ),
  )
  const link = captured('link')
  expect(link.label).toBe('Seite besuchen')
  expect(Object.hasOwn(link, 'onMouseEnter')).toBe(false)
  expect(Object.hasOwn(link, 'onMouseLeave')).toBe(false)
  expect(captured('subscribe').linkProps).toBeUndefined()
})
test('footer style corner geometry, link interactions and native avatar icon', () => {
  mockWeb = false
  const onPress = jest.fn()
  const onLongPress = jest.fn()
  const v = render(
    provider(
      <PublicationFooter
        view={view}
        themeColors={colors}
        preview
        interactedOuter
        onPress={onPress}
        onLongPress={onLongPress}
      />,
      false,
    ),
  )
  const link = captured('link')
  expect(link).toMatchObject({
    label: 'View 😀 Publication',
    to: view.source?.uri,
    onPress,
    onLongPress,
    style: [{absolute: true}, {inset_0: true}, undefined],
  })
  expect(Object.hasOwn(link, 'onMouseEnter')).toBe(false)
  expect(captured('avatar').size).toBe(32)
  expect(captured('subscribe').style).toStrictEqual([
    {z_10: true},
    [{w_full: true}, {justify_center: true}],
  ])
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              s &&
              typeof s === 'object' &&
              'borderBottomLeftRadius' in s &&
              s.borderBottomLeftRadius === 12,
          ),
      ),
  ).toBe(true)
  act(link.onFocus as () => void)
  expect(captured('text').children).toBe(view.source?.title)
  expect(captured('text').style).toContainEqual({underline: true})
})
test('missing source mounts neither publication card nor footer', () => {
  render(
    provider(
      <>
        <PublicationCard
          view={{...view, source: undefined}}
          themeColors={colors}
        />
        <PublicationFooter
          view={{...view, source: undefined}}
          themeColors={colors}
        />
      </>,
    ),
  )
  expect(screen.queryByTestId('link')).toBeNull()
  expect(screen.queryByTestId('subscribe')).toBeNull()
})
