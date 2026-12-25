import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {formatDateTime} from '#/lib/strings/time'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {textInputWebEmitter} from '#/view/com/composer/text-input/textInputWebEmitter'
import {PollEditor} from './PollEditor'
import {
  hour,
  type PollDraft,
  type PollOptionDraft,
  pollOptionMaxGraphemes,
} from './pollState'

type EditorProps = React.ComponentProps<typeof PollEditor>
type InputProps = {
  testID: string
  label: string
  placeholder: string
  value: string
  style: unknown
  autoFocus: boolean
  onChangeText: (text: string) => void
  onFocus: () => void
  onBlur: () => void
  onKeyPress?: (event: {
    nativeEvent: {
      key: string
      ctrlKey?: boolean
      metaKey?: boolean
      isComposing?: boolean
      keyCode?: number
    }
  }) => void
}
type SortableProps = {
  data: PollOptionDraft[]
  keyExtractor: (option: PollOptionDraft) => string
  itemHeight: number
  onReorder: (options: PollOptionDraft[]) => void
  renderItem: (option: PollOptionDraft, drag: ReactNode) => ReactNode
}
const mockInputs = jest.fn((_props: InputProps) => {})
const mockSuffix = jest.fn((_props: unknown) => {})
const mockSortable = jest.fn((_props: SortableProps) => {})
const mockButtons = jest.fn((_props: Record<string, unknown>) => {})
const mockPrompt = jest.fn((_props: {onConfirm: () => void}) => {})
const mockColor = jest.fn((_props: unknown) => {})
const mockDuration = jest.fn((_props: unknown) => {})
const mockRemoveOpen = jest.fn()
const mockDurationOpen = jest.fn()
const mockAnnounce = jest.fn((_message: string) => {})
let mockScreenReader = false,
  mockWeb = false,
  mockEndPassed = false
const mockTheme = {
  name: 'light',
  atoms: {
    bg: {backgroundColor: '#ffffff'},
    bg_contrast_50: {backgroundColor: '#f2f2f2'},
    text: {color: '#111111'},
    text_contrast_medium: {color: '#444444'},
    text_contrast_low: {color: '#808080'},
    border_contrast_low: {borderColor: '#dddddd'},
  },
}
const mockAtoms = new Proxy(
  {},
  {get: (_target, key) => (key === 'gap_xs' ? {gap: 4} : {atom: String(key)})},
)
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({screenReaderEnabled: mockScreenReader}),
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => ({open: mockRemoveOpen}),
  Basic: (props: {onConfirm: () => void}) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => ({open: mockDurationOpen}),
}))
jest.mock('#/features/polls/useHasPollEndPassed', () => ({
  useHasPollEndPassed: () => mockEndPassed,
}))
jest.mock('react-native', () =>
  Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(jest.requireActual('react-native')),
      AccessibilityInfo: {
        value: {
          announceForAccessibility: (message: string) => mockAnnounce(message),
        },
        enumerable: true,
      },
    },
  ),
)
jest.mock('#/components/DraggableList', () => {
  const make = (props: SortableProps) => {
    mockSortable(props)
    return (
      <MockView>
        {props.data.map(option => (
          <MockView key={props.keyExtractor(option)}>
            {props.renderItem(option, <MockText>drag</MockText>)}
          </MockView>
        ))}
      </MockView>
    )
  }
  return {make, SortableList: make}
})
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Input: (props: InputProps) => {
    mockInputs(props)
    return (
      <MockView testID={props.testID}>
        <MockText>{props.value}</MockText>
      </MockView>
    )
  },
  SuffixText: ({children, ...props}: PropsWithChildren) => {
    mockSuffix({children, ...props})
    return <MockText>{children}</MockText>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    testID,
    label,
    onPress,
    disabled,
    ...props
  }: PropsWithChildren<{
    testID?: string
    label: string
    onPress: () => void
    disabled?: boolean
  }>) => {
    mockButtons({testID, label, onPress, disabled, ...props})
    return (
      <MockPressable
        testID={testID}
        accessibilityLabel={label}
        accessibilityHint=""
        disabled={disabled}
        onPress={onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronBottom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid2x3_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusSmall_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/features/polls/PollColorBar', () => {
  const Color = (props: unknown) => {
    mockColor(props)
    return null
  }
  return {PollColorBar: Color, make: Color}
})
jest.mock('#/features/polls/PollDurationDialog', () => {
  const real = jest.requireActual<typeof import('./PollDurationDialog')>(
    '#/features/polls/PollDurationDialog',
  )
  const Picker = (props: unknown) => {
    mockDuration(props)
    return null
  }
  return {...real, PollDurationDialog: Picker, make: Picker}
})
function translated(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function draft(
  options: PollOptionDraft[],
  theme: PollDraft['theme'] = 'default',
): PollDraft {
  return {options, end: {duration: hour}, theme}
}
function callbacks(): Omit<EditorProps, 'poll' | 'hasQuestion'> {
  return {
    onErrorShown: jest.fn(),
    onAddOption: jest.fn(),
    onRemoveOption: jest.fn(),
    onChangeOption: jest.fn(),
    onReorderOptions: jest.fn(),
    onChangeEnd: jest.fn(),
    onChangeTheme: jest.fn(),
    onRemove: jest.fn(),
    onFocus: jest.fn(),
  }
}
function input(position: number) {
  const match = mockInputs.mock.calls.findLast(
    ([p]) => p.testID === `pollOptionInput-${position}`,
  )?.[0]
  if (!match) throw new Error('missing input')
  return match
}
function button(testID: string) {
  return mockButtons.mock.calls.findLast(([p]) => p.testID === testID)?.[0]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockScreenReader = false
  mockWeb = false
  mockEndPassed = false
  mockTheme.name = 'light'
  i18n.load({en, de})
  i18n.activate('en')
})
describe.each([['rescript', PollEditor]])('%s poll editor', (_name, Editor) => {
  test('focus is consumed once, added option receives focus, reordering and screen-reader remounts preserve identity', async () => {
    let poll = draft([
      {id: 'a', text: 'Cats'},
      {id: 'b', text: 'Dogs'},
    ])
    const cb = callbacks()
    const tree = await renderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(input(1).autoFocus).toBe(true)
    expect(input(2).autoFocus).toBe(false)
    expect(mockSortable.mock.lastCall?.[0].itemHeight).toBe(56)
    act(() => input(1).onFocus())
    expect(cb.onFocus).toHaveBeenCalledTimes(1)
    expect(input(1).autoFocus).toBe(false)
    expect(button('addPollOptionBtn')).toMatchObject({disabled: false})
    await fireEventAsync.press(tree.getByTestId('addPollOptionBtn'))
    expect(cb.onAddOption).toHaveBeenCalledTimes(1)
    poll = draft([...poll.options, {id: 'c', text: ''}])
    await tree.rerenderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(input(3).autoFocus).toBe(true)
    expect(button('addPollOptionBtn')).toMatchObject({disabled: true})
    act(() => input(3).onFocus())
    expect(input(3).autoFocus).toBe(false)
    const list = mockSortable.mock.lastCall?.[0]
    act(() =>
      list?.onReorder([poll.options[2], poll.options[0], poll.options[1]]),
    )
    expect(cb.onReorderOptions).toHaveBeenLastCalledWith(['c', 'a', 'b'])
    mockScreenReader = true
    mockSortable.mockClear()
    await tree.rerenderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(mockSortable).not.toHaveBeenCalled()
    expect(input(1).autoFocus).toBe(false)
    expect(input(3).autoFocus).toBe(false)
    await fireEventAsync(
      tree.getByTestId('pollOptionReorder-2'),
      'accessibilityAction',
      {nativeEvent: {actionName: 'moveUp'}},
    )
    expect(cb.onReorderOptions).toHaveBeenLastCalledWith(['b', 'a', 'c'])
    expect(mockAnnounce).toHaveBeenLastCalledWith('Moved to position 1')
    const before = mockAnnounce.mock.calls.length
    await fireEventAsync(
      tree.getByTestId('pollOptionReorder-1'),
      'accessibilityAction',
      {nativeEvent: {actionName: 'moveUp'}},
    )
    expect(mockAnnounce).toHaveBeenCalledTimes(before)
    await fireEventAsync.press(tree.getByTestId('removePollOptionBtn-2'))
    expect(cb.onRemoveOption).toHaveBeenLastCalledWith('b')
    await tree.unmountAsync()
  })
  test('sortable slot follows maximum measured height and forgets a removed tall row', async () => {
    let poll = draft([
      {id: 'a', text: 'Cats'},
      {id: 'b', text: 'Dogs'},
    ])
    const cb = callbacks()
    const tree = await renderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    const rows = tree
      .UNSAFE_getAllByType(MockView)
      .filter(
        node =>
          typeof (node.props as Record<string, unknown>).onLayout ===
          'function',
      )
    expect(rows).toHaveLength(2)
    await fireEventAsync(rows[0], 'layout', {
      nativeEvent: {layout: {height: 61.2, width: 300, x: 0, y: 0}},
    })
    expect(mockSortable.mock.lastCall?.[0].itemHeight).toBe(62)
    const second = tree
      .UNSAFE_getAllByType(MockView)
      .filter(
        node =>
          typeof (node.props as Record<string, unknown>).onLayout ===
          'function',
      )[1]
    await fireEventAsync(second, 'layout', {
      nativeEvent: {layout: {height: 72.4, width: 300, x: 0, y: 0}},
    })
    expect(mockSortable.mock.lastCall?.[0].itemHeight).toBe(73)
    poll = draft([poll.options[0], {id: 'c', text: 'Birds'}])
    await tree.rerenderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(mockSortable.mock.lastCall?.[0].itemHeight).toBe(62)
    await tree.unmountAsync()
  })
  test('grapheme truncation, IME publish shortcut and validation of only reached options', async () => {
    mockWeb = true
    const poll = draft([
      {id: 'a', text: ''},
      {id: 'b', text: 'Dogs'},
    ])
    const cb = callbacks()
    const publish = jest.fn()
    textInputWebEmitter.on('publish', publish)
    const tree = await renderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(tree.getByText('Every poll option needs text.')).toBeTruthy()
    act(() => input(1).onFocus())
    expect(tree.queryByText('Every poll option needs text.')).toBeNull()
    act(() => input(1).onBlur())
    expect(tree.getByText('Every poll option needs text.')).toBeTruthy()
    const emoji = '👩🏽‍💻'
    act(() => input(1).onChangeText(emoji.repeat(pollOptionMaxGraphemes + 1)))
    expect(cb.onChangeOption).toHaveBeenLastCalledWith(
      'a',
      emoji.repeat(pollOptionMaxGraphemes),
    )
    const key = input(1).onKeyPress
    key?.({nativeEvent: {key: 'Enter', metaKey: true, isComposing: true}})
    key?.({nativeEvent: {key: 'Enter', ctrlKey: true, keyCode: 229}})
    key?.({nativeEvent: {key: 'Enter'}})
    expect(publish).not.toHaveBeenCalled()
    key?.({nativeEvent: {key: 'Enter', ctrlKey: true}})
    key?.({nativeEvent: {key: 'Enter', metaKey: true}})
    expect(publish).toHaveBeenCalledTimes(2)
    expect(mockSuffix.mock.lastCall?.[0]).toMatchObject({
      children: pollOptionMaxGraphemes - 4,
    })
    textInputWebEmitter.off('publish', publish)
    await tree.unmountAsync()
  })
  test('question/end warnings, repeat reveal and remove confirmation vs blank direct removal', async () => {
    let poll = draft([
      {id: 'a', text: 'Cats'},
      {id: 'b', text: 'Dogs'},
    ])
    const onErrorShown = jest.fn((_node: unknown) => {})
    const cb = {...callbacks(), onErrorShown}
    const node = {kind: 'error-view'}
    const tree = await renderAsync(
      translated(
        <Editor poll={poll} hasQuestion={false} questionErrorKey={2} {...cb} />,
      ),
      {createNodeMock: () => node},
    )
    expect(tree.queryByText('Add a question to your poll.')).toBeNull()
    await tree.rerenderAsync(
      translated(
        <Editor poll={poll} hasQuestion={false} questionErrorKey={3} {...cb} />,
      ),
    )
    expect(tree.getByText('Add a question to your poll.')).toBeTruthy()
    expect(mockAnnounce).toHaveBeenLastCalledWith(
      'Add a question to your poll.',
    )
    expect(onErrorShown.mock.calls.length).toBeGreaterThan(0)
    const errorView = onErrorShown.mock.lastCall?.[0]
    expect(errorView != null).toBe(true)
    const before = mockAnnounce.mock.calls.length
    await tree.rerenderAsync(
      translated(
        <Editor poll={poll} hasQuestion={false} questionErrorKey={4} {...cb} />,
      ),
    )
    expect(mockAnnounce.mock.calls.length).toBeGreaterThan(before)
    expect(onErrorShown.mock.lastCall?.[0] === errorView).toBe(true)
    mockEndPassed = true
    await tree.rerenderAsync(
      translated(
        <Editor poll={poll} hasQuestion={false} questionErrorKey={4} {...cb} />,
      ),
    )
    expect(
      tree.getByText('This poll’s end time has passed. Choose a new one.'),
    ).toBeTruthy()
    await fireEventAsync.press(tree.getByTestId('removePollBtn'))
    expect(mockRemoveOpen).toHaveBeenCalledTimes(1)
    expect(cb.onRemove).not.toHaveBeenCalled()
    act(() => mockPrompt.mock.lastCall?.[0]?.onConfirm())
    expect(cb.onRemove).toHaveBeenCalledTimes(1)
    poll = draft([
      {id: 'a', text: ''},
      {id: 'b', text: ''},
    ])
    await tree.rerenderAsync(
      translated(
        <Editor poll={poll} hasQuestion={false} questionErrorKey={4} {...cb} />,
      ),
    )
    await fireEventAsync.press(tree.getByTestId('removePollBtn'))
    expect(cb.onRemove).toHaveBeenCalledTimes(2)
    expect(mockRemoveOpen).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
  })
  test('rich duration label localizes and theme button/field state follows current poll', async () => {
    const cb = callbacks()
    const poll = draft(
      [
        {id: 'a', text: 'Cats'},
        {id: 'b', text: 'Dogs'},
      ],
      'red',
    )
    const tree = await renderAsync(
      translated(<Editor poll={poll} hasQuestion {...cb} />),
    )
    expect(button('pollDurationBtn')).toMatchObject({
      label: 'Poll ends in 1 hour',
    })
    expect(tree.getByText('1 hour')).toBeTruthy()
    expect(input(1).style).toMatchObject({color: expect.any(String)})
    expect(button('addPollOptionBtn')).toMatchObject({
      style: {backgroundColor: expect.any(String)},
      hoverStyle: {backgroundColor: expect.any(String)},
    })
    expect(mockColor.mock.lastCall?.[0]).toEqual({
      value: 'red',
      onChange: cb.onChangeTheme,
    })
    expect(mockDuration.mock.lastCall?.[0]).toMatchObject({
      end: poll.end,
      onChangeEnd: cb.onChangeEnd,
    })
    await fireEventAsync.press(tree.getByTestId('pollDurationBtn'))
    expect(mockDurationOpen).toHaveBeenCalledTimes(1)
    act(() => i18n.activate('de'))
    expect(button('pollDurationBtn')).not.toMatchObject({
      label: 'Poll ends in 1 hour',
    })
    // The rich child is memoized on the original end reference.
    expect(tree.getByText('1 hour')).toBeTruthy()
    await tree.rerenderAsync(
      translated(
        <Editor poll={{...poll, end: {duration: hour}}} hasQuestion {...cb} />,
      ),
    )
    expect(tree.getByText('1 Stunde')).toBeTruthy()
    const endsAt = new Date(2026, 0, 1, 14, 30).toISOString()
    const dateText = formatDateTime(i18n, endsAt, {
      dateStyle: 'medium',
      timeStyle: 'short',
    })
    await tree.rerenderAsync(
      translated(
        <Editor poll={{...poll, end: {endsAt}}} hasQuestion {...cb} />,
      ),
    )
    expect(tree.getByText(dateText)).toBeTruthy()
    const label = button('pollDurationBtn')?.label
    expect(typeof label === 'string' && label.includes(dateText)).toBe(true)
    await tree.unmountAsync()
  })
})
