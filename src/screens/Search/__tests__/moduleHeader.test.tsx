import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText, View} from 'react-native'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import * as Header from '../components/ModuleHeader'

let mockWeb = false
let mockInteraction = {focused: false, hovered: false, pressed: false}
const mockMetric = jest.fn<void, [string, Record<string, unknown>]>()
const mockEvents: string[] = []
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockText = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockButtonIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockSave = jest.fn((_props: Record<string, unknown>) => {})
const mockScale = () => null
const mockFeedLink = jest.fn(
  (did: string, rkey: string) => '/feed/' + did + '/' + rkey,
)
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'black'},
    border_contrast_low: {borderColor: 'grey'},
    bg_contrast_25: {backgroundColor: 'gray'},
    text_contrast_medium: {color: 'silver'},
    text: {color: 'white'},
  },
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  native: (value: unknown) => (mockWeb ? undefined : value),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (event: string, payload: Record<string, unknown>) => {
      mockMetric(event, payload)
      mockEvents.push(event)
    },
  }),
}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  get PressableScale() {
    return mockScale
  },
}))
jest.mock('#/lib/routes/links', () => ({
  makeCustomFeedLink: (did: string, rkey: string) => mockFeedLink(did, rkey),
}))
jest.mock('#/components/icons/common', () => ({
  sizes: {
    '2xs': 8,
    xs: 12,
    sm: 16,
    md: 20,
    lg: 24,
    xl: 28,
    '2xl': 32,
    '3xl': 48,
    '4xl': 64,
  },
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlass_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<string, unknown> & {
      children: (state: typeof mockInteraction) => React.ReactNode
    },
  ) => {
    mockLink(props)
    return props.children(mockInteraction)
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/FeedCard', () => ({
  SaveButton: (props: Record<string, unknown>) => {
    mockSave(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockText(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<
      Record<string, unknown> & {onPress?: () => void; label: string}
    >,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonIcon: (props: Record<string, unknown>) => {
    mockButtonIcon(props)
    return null
  },
}))
const feed = {
  uri: 'at://did:plc:a/app.bsky.feed.generator/test',
  displayName: 'Feed',
  avatar: 'https://example.test/avatar',
} as unknown as app.bsky.feed.defs.GeneratorView
const atom = (name: string) => ({atom: name})
const last = (fn: jest.Mock<void, [Record<string, unknown>]>) =>
  fn.mock.calls.at(-1)?.[0]
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  mockInteraction = {focused: false, hovered: false, pressed: false}
  mockEvents.length = 0
})

test('container styles preserve absent, false, and enabled border entries', async () => {
  const shell = await renderAsync(
    <Header.Container>
      <MockText>title</MockText>
    </Header.Container>,
  )
  const base = [
    atom('flex_row'),
    atom('align_center'),
    atom('px_lg'),
    atom('pt_2xl'),
    atom('pb_md'),
    atom('gap_xs'),
    mockTheme.atoms.bg,
  ]
  expect(shell.UNSAFE_getByType(View).props.style).toStrictEqual([
    ...base,
    undefined,
    undefined,
  ])
  await shell.rerenderAsync(
    <Header.Container bottomBorder={false} style={{opacity: 0.5}}>
      <MockText>title</MockText>
    </Header.Container>,
  )
  expect(shell.UNSAFE_getByType(View).props.style).toStrictEqual([
    ...base,
    false,
    {opacity: 0.5},
  ])
  await shell.rerenderAsync(
    <Header.Container bottomBorder>
      <MockText>title</MockText>
    </Header.Container>,
  )
  expect(shell.UNSAFE_getByType(View).props.style).toStrictEqual([
    ...base,
    [atom('border_b'), mockTheme.atoms.border_contrast_low],
    undefined,
  ])
})

test('actual AtUri feed route, hover style, avatar and pin receive the original feed', async () => {
  const shell = await renderAsync(
    <Header.FeedLink feed={feed}>
      <MockText>feed</MockText>
    </Header.FeedLink>,
  )
  expect(mockFeedLink).toHaveBeenLastCalledWith('did:plc:a', 'test')
  expect(last(mockLink)).toMatchObject({
    to: '/feed/did:plc:a/test',
    label: 'Feed',
    style: [atom('flex_1')],
  })
  expect((shell.UNSAFE_getByType(View).props.style as unknown[]).at(-1)).toBe(
    false,
  )
  mockInteraction = {focused: true, hovered: false, pressed: false}
  await shell.rerenderAsync(
    <Header.FeedLink feed={feed}>
      <Header.FeedAvatar feed={feed} />
      <Header.PinButton feed={feed} />
    </Header.FeedLink>,
  )
  expect(last(mockAvatar)).toStrictEqual({
    type: 'algo',
    size: 38,
    avatar: feed.avatar,
  })
  expect(last(mockSave)).toStrictEqual({
    pin: true,
    view: feed,
    size: 'large',
    color: 'secondary',
    variant: 'ghost',
    shape: 'square',
    text: false,
  })
  expect(last(mockSave)?.view).toBe(feed)
  expect(
    (shell.UNSAFE_getAllByType(View)[0].props.style as unknown[]).at(-1),
  ).toBe(mockTheme.atoms.bg_contrast_25)
})

test('icon sizing and open typography prop spreading preserve caller override', async () => {
  const Icon = (props: Record<string, unknown>) => {
    mockIcon(props)
    return null
  }
  const shell = await renderAsync(<Header.Icon icon={Icon} />)
  expect(last(mockIcon)).toStrictEqual({width: 24, fill: 'white'})
  await shell.rerenderAsync(<Header.Icon icon={Icon} size="2xl" />)
  expect(last(mockIcon)).toStrictEqual({width: 32, fill: 'white'})
  await shell.rerenderAsync(
    <Header.TitleText
      emoji={false}
      style={{fontSize: 42}}
      testID="title"
      numberOfLines={2}>
      title
    </Header.TitleText>,
  )
  expect(last(mockText)).toMatchObject({
    emoji: false,
    testID: 'title',
    numberOfLines: 2,
    children: 'title',
    style: [
      atom('font_semi_bold'),
      atom('flex_1'),
      atom('text_lg'),
      {fontSize: 42},
    ],
  })
  await shell.rerenderAsync(
    <Header.SubtitleText style={{fontSize: 10}} testID="subtitle">
      subtitle
    </Header.SubtitleText>,
  )
  expect(last(mockText)).toMatchObject({
    testID: 'subtitle',
    children: 'subtitle',
    style: [
      mockTheme.atoms.text_contrast_medium,
      atom('leading_tight'),
      atom('flex_1'),
      atom('text_sm'),
      {fontSize: 10},
    ],
  })
})

test('metric precedes optional search action; native pressable and ellipsis identity preserved', async () => {
  const action = () => mockEvents.push('action')
  const shell = await renderAsync(
    <Header.SearchButton
      label="Search"
      metricsTag="suggestedAccounts"
      onPress={action}
    />,
  )
  expect(last(mockButton)?.PressableComponent).toBe(mockScale)
  expect(last(mockButtonIcon)?.size).toBe('lg')
  await fireEventAsync.press(shell.getByRole('button', {name: 'Search'}))
  expect(mockEvents).toEqual(['explore:module:searchButtonPress', 'action'])
  expect(mockMetric).toHaveBeenLastCalledWith(
    'explore:module:searchButtonPress',
    {module: 'suggestedAccounts'},
  )
  mockWeb = true
  await shell.unmountAsync()
  const options = await renderAsync(
    <Header.EllipsisButton label="Options" onPress={action} />,
  )
  expect(last(mockButton)?.PressableComponent).toBeUndefined()
  expect(last(mockButton)?.onPress).toBe(action)
  expect(last(mockButtonIcon)?.size).toBe('md')
  await fireEventAsync.press(options.getByRole('button', {name: 'Options'}))
  expect(mockEvents).toEqual([
    'explore:module:searchButtonPress',
    'action',
    'action',
  ])
})
