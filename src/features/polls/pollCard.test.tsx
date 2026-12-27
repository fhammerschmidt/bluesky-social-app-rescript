import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {PollCard} from './PollCard'
import {
  compositeColor,
  getPollThemeColors,
  getPollThemeShades,
} from './pollThemes'
import {type PollView} from './types'

type GroupProps = {
  label: string
  disabled: boolean
  values: string[]
  onChange: (values: string[]) => void
}
type ItemProps = {
  name: string
  label: string
  hitSlop: unknown
  children: (state: {focused: boolean}) => ReactNode
}
const mockGroup = jest.fn((_props: GroupProps) => {})
const mockItems = jest.fn((_props: Omit<ItemProps, 'children'>) => {})
const mockText = jest.fn((_props: Record<string, unknown>) => {})
const mockAnimation = jest.fn((_props: Record<string, unknown>) => {})
const mockPrompt = jest.fn((_props: {onConfirm: () => void}) => {})
const mockOpen = jest.fn()
const mockTick = jest.fn((_enabled: boolean) => 0)
let mockFocused = '',
  mockReduced = false
const mockTheme = {
  name: 'light',
  palette: {
    contrast_800: '#888888',
    white: '#ffffff',
    primary_25: '#eeefff',
    primary_500: '#0000ff',
  },
  atoms: {
    text: {color: '#111111'},
    text_contrast_medium: {color: '#444444'},
    bg: {backgroundColor: '#ffffff'},
    bg_contrast_50: {backgroundColor: '#eeeeee'},
    border_contrast_low: {borderColor: '#dddddd'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_target, key) =>
        key === 'gap_sm' ? {gap: 8} : {atom: String(key)},
    },
  ),
  useTheme: () => mockTheme,
}))
jest.mock('#/state/ShellState', () => ({
  useTickEveryMinute: (enabled: boolean) => mockTick(enabled),
}))
jest.mock('#/components/forms/Toggle', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const Context = React.createContext<GroupProps | null>(null)
  return {
    Group: ({children, ...props}: PropsWithChildren<GroupProps>) => {
      mockGroup(props)
      return (
        <Context.Provider value={props}>
          <MockView>{children}</MockView>
        </Context.Provider>
      )
    },
    Item: ({children, ...props}: ItemProps) => {
      mockItems(props)
      const group = React.useContext(Context)
      return (
        <MockPressable
          accessibilityLabel={props.label}
          accessibilityHint=""
          disabled={group?.disabled}
          onPress={() => group?.onChange([props.name])}>
          {children({focused: mockFocused === props.name})}
        </MockPressable>
      )
    },
  }
})
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => {
    mockText(props)
    return <MockText>{children}</MockText>
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: ({children, ...props}: PropsWithChildren) => {
      mockAnimation(props)
      return <MockView>{children}</MockView>
    },
  },
  useReducedMotion: () => mockReduced,
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => ({open: mockOpen}),
  Basic: (props: {onConfirm: () => void}) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    testID,
    label,
    onPress,
  }: PropsWithChildren<{
    testID?: string
    label: string
    onPress: () => void
  }>) => (
    <MockPressable
      testID={testID}
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
const initialTime = Date.UTC(2026, 0, 1, 13, 44, 0)
let mockNow = initialTime
function poll(overrides: Partial<PollView> = {}): PollView {
  return {
    uri: 'at://did:plc:example/app.bsky.feed.poll/test',
    options: [
      {index: 0, text: 'Cats', voteCount: 3},
      {index: 1, text: 'Dogs', voteCount: 1},
    ],
    totalVotes: 4,
    endsAt: new Date(initialTime + 2 * 60 * 60 * 1000).toISOString(),
    viewer: {isCreator: false},
    ...overrides,
  }
}
function translated(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function fills() {
  return mockAnimation.mock.calls.map(([p]) => p.style)
}
beforeEach(() => {
  jest.clearAllMocks()
  mockFocused = ''
  mockReduced = false
  mockNow = initialTime
  mockTheme.name = 'light'
  mockTheme.atoms.bg.backgroundColor = '#ffffff'
  jest.spyOn(Date, 'now').mockImplementation(() => mockNow)
  i18n.load({en, de})
  i18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())
describe.each([['rescript', PollCard]])('%s poll card', (_name, Card) => {
  test('active vote, pending guard, results and immediate vote-only animation respecting reduced motion', async () => {
    const onVote = jest.fn((_option: number) => {})
    const current = poll()
    const tree = await renderAsync(
      translated(<Card poll={current} onVote={onVote} />),
    )
    expect(mockTick).toHaveBeenLastCalledWith(true)
    expect(mockGroup.mock.lastCall?.[0]).toMatchObject({
      label: 'Poll options',
      disabled: false,
      values: [],
    })
    expect(mockItems.mock.calls.map(([p]) => p.label)).toEqual([
      'Vote for Cats',
      'Vote for Dogs',
    ])
    expect(mockAnimation).not.toHaveBeenCalled()
    await fireEventAsync.press(tree.getByLabelText('Vote for Cats'))
    expect(onVote.mock.calls).toEqual([[0]])
    await tree.rerenderAsync(
      translated(<Card poll={current} onVote={onVote} isVotePending />),
    )
    expect(mockGroup.mock.lastCall?.[0].disabled).toBe(true)
    await fireEventAsync.press(tree.getByLabelText('Vote for Dogs'))
    expect(onVote).toHaveBeenCalledTimes(1)
    const voted = poll({viewer: {isCreator: false, votedOption: 0}})
    mockAnimation.mockClear()
    mockItems.mockClear()
    await tree.rerenderAsync(translated(<Card poll={voted} onVote={onVote} />))
    expect(mockGroup.mock.lastCall?.[0]).toMatchObject({
      disabled: true,
      values: ['0'],
    })
    expect(mockItems.mock.calls.map(([p]) => p.label)).toEqual([
      'Cats, 75%, 3 votes',
      'Dogs, 25%, 1 vote',
    ])
    expect(fills()).toEqual([
      [
        {atom: 'absolute'},
        {atom: 'overflow_hidden'},
        {top: 0, bottom: 0, left: 0, width: '75%', backgroundColor: '#888888'},
        {
          animationName: {from: {width: '0%'}},
          animationDuration: '600ms',
          animationTimingFunction: 'ease-out',
        },
      ],
      [
        {atom: 'absolute'},
        {atom: 'overflow_hidden'},
        {top: 0, bottom: 0, left: 0, width: '25%', backgroundColor: '#eeeeee'},
        {
          animationName: {from: {width: '0%'}},
          animationDuration: '600ms',
          animationTimingFunction: 'ease-out',
        },
      ],
    ])
    mockReduced = true
    mockAnimation.mockClear()
    await tree.rerenderAsync(
      translated(
        <Card poll={{...voted, options: [...voted.options]}} onVote={onVote} />,
      ),
    )
    expect(fills()).toHaveLength(2)
    for (const style of fills())
      expect(style).toEqual(expect.arrayContaining([false]))
    await tree.unmountAsync()
  })
  test('creator-only prompt, closed/ended state and no vote animation on initial results', async () => {
    const onClosePoll = jest.fn()
    const creator = poll({viewer: {isCreator: true}})
    const tree = await renderAsync(
      translated(<Card poll={creator} onClosePoll={onClosePoll} />),
    )
    expect(mockGroup.mock.lastCall?.[0].disabled).toBe(true)
    for (const style of fills())
      expect(style).toEqual(expect.arrayContaining([false]))
    await fireEventAsync.press(tree.getByTestId('closePollBtn'))
    expect(mockOpen).toHaveBeenCalledTimes(1)
    expect(onClosePoll).not.toHaveBeenCalled()
    act(() => mockPrompt.mock.lastCall?.[0]?.onConfirm())
    expect(onClosePoll).toHaveBeenCalledTimes(1)
    await tree.rerenderAsync(translated(<Card poll={creator} />))
    expect(tree.queryByTestId('closePollBtn')).toBeNull()
    await tree.rerenderAsync(
      translated(
        <Card
          poll={{...creator, closedAt: new Date(initialTime).toISOString()}}
          onClosePoll={onClosePoll}
        />,
      ),
    )
    expect(mockTick).toHaveBeenLastCalledWith(false)
    expect(tree.queryByTestId('closePollBtn')).toBeNull()
    expect(tree.getByText(/Final results/)).toBeTruthy()
    await tree.unmountAsync()
  })
  test('countdown minute thresholds and expired state, including invalid-date fallback', async () => {
    const current = poll()
    const tree = await renderAsync(translated(<Card poll={current} />))
    expect(tree.getByText(/2 hours left/)).toBeTruthy()
    mockNow = initialTime + 60 * 60 * 1000
    await tree.rerenderAsync(translated(<Card poll={{...current}} />))
    expect(tree.getByText(/1 hour left/)).toBeTruthy()
    mockNow += 1
    await tree.rerenderAsync(translated(<Card poll={{...current}} />))
    expect(tree.getByText(/Less than an hour left/)).toBeTruthy()
    await tree.rerenderAsync(
      translated(
        <Card
          poll={{
            ...current,
            endsAt: new Date(mockNow + 3 * 24 * 60 * 60 * 1000).toISOString(),
          }}
        />,
      ),
    )
    expect(tree.getByText(/3 days left/)).toBeTruthy()
    mockNow = Date.parse(current.endsAt)
    await tree.rerenderAsync(translated(<Card poll={{...current}} />))
    expect(mockTick).toHaveBeenLastCalledWith(false)
    expect(tree.getByText(/Final results/)).toBeTruthy()
    await tree.rerenderAsync(
      translated(<Card poll={{...current, endsAt: 'invalid'}} />),
    )
    expect(mockTick).toHaveBeenLastCalledWith(true)
    expect(tree.getByText(/Less than an hour left/)).toBeTruthy()
    await tree.unmountAsync()
  })
  test('theme fill colors, clipped full row width and RTL text, singular/plural accessibility', async () => {
    mockTheme.name = 'dark'
    mockTheme.atoms.bg.backgroundColor = '#121212'
    const current = poll({
      theme: 'red',
      options: [
        {index: 0, text: 'שלום', voteCount: 3},
        {index: 1, text: 'Dogs', voteCount: 1},
      ],
      viewer: {isCreator: false, votedOption: 0},
    })
    const tree = await renderAsync(translated(<Card poll={current} />))
    const color = getPollThemeColors('red')
    if (!color) throw new Error('missing red theme')
    const shades = getPollThemeShades(color, false)
    expect(fills()).toEqual([
      [
        {atom: 'absolute'},
        {atom: 'overflow_hidden'},
        {
          top: 0,
          bottom: 0,
          left: 0,
          width: '75%',
          backgroundColor: shades.fill,
        },
        false,
      ],
      [
        {atom: 'absolute'},
        {atom: 'overflow_hidden'},
        {
          top: 0,
          bottom: 0,
          left: 0,
          width: '25%',
          backgroundColor: compositeColor(color.strong, 0.16, '#121212'),
        },
        false,
      ],
    ])
    const row = tree
      .UNSAFE_getAllByType(MockView)
      .find(
        node =>
          typeof (node.props as Record<string, unknown>).onLayout ===
          'function',
      )
    if (!row) throw new Error('missing result row')
    await fireEventAsync(row, 'layout', {
      nativeEvent: {layout: {width: 100, height: 50, x: 0, y: 0}},
    })
    expect(
      tree
        .UNSAFE_getAllByType(MockView)
        .some(
          node =>
            (node.props as {style?: {width?: number}}).style?.width === 98,
        ),
    ).toBe(true)
    expect(
      mockText.mock.calls.some(
        ([p]) =>
          Array.isArray(p.style) &&
          p.style.some(
            (style: unknown) =>
              style &&
              typeof style === 'object' &&
              'atom' in style &&
              style.atom === 'text_right',
          ),
      ),
    ).toBe(true)
    expect(tree.getByLabelText('Dogs, 25%, 1 vote')).toBeTruthy()
    act(() => i18n.activate('de'))
    const localized = poll({
      theme: 'unknown',
      totalVotes: 1,
      options: [
        {index: 0, text: 'Cats', voteCount: 1},
        {index: 1, text: 'Dogs', voteCount: 0},
      ],
      viewer: {isCreator: true},
    })
    await tree.rerenderAsync(translated(<Card poll={localized} />))
    expect(mockItems.mock.lastCall?.[0].label).not.toBe('Dogs, 0%, 0 votes')
    // The pinned German catalog has no poll-count translation yet; locale number formatting is active.
    expect(tree.getByText(/1 vote/)).toBeTruthy()
    expect(
      fills().some(
        style =>
          Array.isArray(style) &&
          style.some(
            (value: unknown) =>
              value &&
              typeof value === 'object' &&
              'backgroundColor' in value &&
              value.backgroundColor === '#eeeeee',
          ),
      ),
    ).toBe(true)
    await tree.unmountAsync()
  })
})
