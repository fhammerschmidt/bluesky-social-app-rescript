import {
  type PropsWithChildren,
  type Ref,
  useImperativeHandle as mockUseImperativeHandle,
} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type SearchFilters} from '#/screens/Search/searchParams'
import {AdvancedSearchDialog} from '../../AdvancedSearchDialog'
import {type AdvancedFilter} from '../advancedSearchUtils'

let mockWeb = true
const mockMetric = jest.fn()
const mockOpen = jest.fn()
const mockClose = jest.fn((_cb?: () => void) => {})
const mockControl = {open: mockOpen, close: mockClose}
const mockScrollToEnd = jest.fn()
const mockScrollIntoView = jest.fn()
const mockNode = {scrollIntoView: mockScrollIntoView}
const mockScrollNode = {scrollToEnd: mockScrollToEnd}
const mockRaf = jest.fn((_callback: FrameRequestCallback) => 0)
type InputProps = {
  label: string
  value: string
  placeholder?: string
  onChangeText: (text: string) => void
  onSubmitEditing?: () => void
}
const mockInput = jest.fn((_p: InputProps) => {})
type DateProps = {
  label: string
  value: string
  active: boolean
  minimumDate?: string
  maximumDate?: string
  onConfirm: (value: string) => void
  onClear: () => void
}
const mockDate = jest.fn((_p: DateProps) => {})
type FilterProps = {
  filter: AdvancedFilter
  onChange: (patch: Partial<AdvancedFilter>) => void
  onRemove: () => void
  onSubmitEditing?: () => void
}
const mockFilter = jest.fn((_p: FilterProps) => {})
const mockLanguage = jest.fn(
  (_p: {value: string; onChange: (value: string) => void}) => {},
)
const mockMedia = jest.fn(
  (_p: {
    value: string
    onChange: (value: 'all' | 'media' | 'video') => void
  }) => {},
)
const mockReplies = jest.fn(
  (_p: {
    value: string
    onChange: (value: 'all' | 'none' | 'only') => void
  }) => {},
)
const mockFrom = jest.fn(
  (_p: {
    value: string
    onChange: (value: 'anyone' | 'following' | 'me') => void
  }) => {},
)

jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const descriptors = Object.getOwnPropertyDescriptors(actual)
  Object.defineProperty(descriptors, 'View', {
    value: {
      configurable: true,
      enumerable: true,
      value: ({
        children,
        ref,
      }: PropsWithChildren<{ref?: Ref<typeof mockNode>}>) => {
        mockUseImperativeHandle(ref, () => mockNode)
        return children
      },
    },
  })
  return Object.defineProperties({}, descriptors)
})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  native: (value: unknown) => (mockWeb ? undefined : value),
  useTheme: () => ({atoms: {text_contrast_medium: {}}}),
  useBreakpoints: () => ({gtTablet: true}),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: ({children}: PropsWithChildren) => children,
  Handle: () => null,
  ScrollableInner: ({
    ref,
    header,
    children,
  }: PropsWithChildren<{
    ref: Ref<typeof mockScrollNode>
    header: React.ReactNode
  }>) => {
    mockUseImperativeHandle(ref, () => mockScrollNode)
    return (
      <>
        {header}
        {children}
      </>
    )
  },
  Header: ({
    renderLeft,
    renderRight,
    children,
  }: PropsWithChildren<{
    renderLeft: () => React.ReactNode
    renderRight: () => React.ReactNode
  }>) => (
    <>
      {renderLeft()}
      {children}
      {renderRight()}
    </>
  ),
  HeaderText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText testID="limit-message">{children}</MockText>
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    disabled,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    disabled?: boolean
  }>) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      disabled={disabled}
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSettingsSlider', () => ({
  SettingsSliderVertical_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('../ClearableInput', () => ({
  ClearableInput: (props: InputProps) => {
    mockInput(props)
    return null
  },
}))
jest.mock('../ClearableDateField', () => ({
  DEFAULT_DATE: '2026-12-23',
  ClearableDateField: (props: DateProps) => {
    mockDate(props)
    return null
  },
}))
jest.mock('../FilterBlock', () => ({
  FilterBlock: (props: FilterProps) => {
    mockFilter(props)
    return <MockText testID="filter-row">{props.filter.value}</MockText>
  },
}))
jest.mock('../MediaDropdown', () => ({
  MediaDropdown: (props: {
    value: string
    onChange: (value: 'all' | 'media' | 'video') => void
  }) => {
    mockMedia(props)
    return null
  },
}))
jest.mock('../RepliesDropdown', () => ({
  RepliesDropdown: (props: {
    value: string
    onChange: (value: 'all' | 'none' | 'only') => void
  }) => {
    mockReplies(props)
    return null
  },
}))
jest.mock('../FromDropdown', () => ({
  FromDropdown: (props: {
    value: string
    onChange: (value: 'anyone' | 'following' | 'me') => void
  }) => {
    mockFrom(props)
    return null
  },
}))
jest.mock('../../SearchLanguageDropdown', () => ({
  SearchLanguageDropdown: (props: {
    value: string
    onChange: (value: string) => void
  }) => {
    mockLanguage(props)
    return null
  },
}))

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}
function input(label: string) {
  return mockInput.mock.calls.filter(([p]) => p.label === label).at(-1)![0]
}
function date(label: string) {
  return mockDate.mock.calls.filter(([p]) => p.label === label).at(-1)![0]
}
function filter() {
  return mockFilter.mock.lastCall![0]
}
let restoreRaf: jest.SpyInstance
beforeEach(() => {
  jest.clearAllMocks()
  restoreRaf = jest
    .spyOn(globalThis, 'requestAnimationFrame')
    .mockImplementation(mockRaf)
})
afterEach(() => restoreRaf.mockRestore())

describe('advanced search dialog', () => {
  for (const web of [true, false]) {
    it(
      'edits and submits only after close; scrolls on the correct host (web=' +
        web +
        ')',
      async () => {
        mockWeb = web
        const onSubmit = jest.fn((_q: string, _filters: SearchFilters) => {})
        const screen = await renderAsync(
          <AdvancedSearchDialog
            disabled={false}
            q="cats"
            filters={{}}
            onSubmit={onSubmit}
          />,
          {wrapper: provider('en')},
        )
        fireEvent.press(
          screen.getByRole('button', {name: 'Open advanced search options'}),
        )
        expect(mockMetric).toHaveBeenLastCalledWith('search:advanced:press', {
          filterCount: 0,
        })
        expect(mockOpen).toHaveBeenCalledTimes(1)
        expect(input('Search query').value).toBe('cats')
        act(() => input('Search query').onChangeText('dogs'))
        act(() => input('This exact phrase').onChangeText('blue sky'))
        act(() => input('None of these words').onChangeText('spam'))
        act(() => mockLanguage.mock.lastCall![0].onChange('en'))
        act(() => mockMedia.mock.lastCall![0].onChange('video'))
        act(() => mockReplies.mock.lastCall![0].onChange('none'))
        act(() => mockFrom.mock.lastCall![0].onChange('following'))
        expect(date('Since').active).toBe(false)
        act(() => date('Since').onConfirm('2024-01-02'))
        expect(date('Until').minimumDate).toBe('2024-01-02')
        act(() => date('Until').onConfirm('2024-03-04'))
        expect(date('Since').maximumDate).toBe('2024-03-04')
        act(() => date('Since').onClear())
        expect(date('Since').active).toBe(false)
        expect(date('Until').minimumDate).toBeUndefined()
        fireEvent.press(
          screen.getByRole('button', {name: 'Add another search filter'}),
        )
        expect(mockMetric).toHaveBeenLastCalledWith('search:addFilter:press', {
          filterCount: 1,
        })
        expect(mockRaf).toHaveBeenCalledTimes(1)
        mockRaf.mock.lastCall![0](0)
        if (web) {
          expect(mockScrollIntoView).toHaveBeenCalledWith({
            behavior: 'smooth',
            block: 'end',
          })
          expect(mockScrollIntoView.mock.contexts[0]).toBe(mockNode)
          expect(mockScrollToEnd).not.toHaveBeenCalled()
        } else {
          expect(mockScrollToEnd).toHaveBeenCalledWith({animated: true})
          expect(mockScrollToEnd.mock.contexts[0]).toBe(mockScrollNode)
          expect(mockScrollIntoView).not.toHaveBeenCalled()
        }
        act(() => filter().onChange({field: 'domains', value: ''}))
        act(() => filter().onChange({value: 'example.test'}))
        act(() => filter().onChange({mode: 'exclude'}))
        expect(filter().filter).toMatchObject({
          field: 'domains',
          mode: 'exclude',
          value: 'example.test',
        })
        fireEvent.press(screen.getByRole('button', {name: 'Search'}))
        expect(onSubmit).not.toHaveBeenCalled()
        mockClose.mock.lastCall![0]?.()
        expect(onSubmit).toHaveBeenCalledWith('dogs "blue sky" -spam', {
          lang: 'en',
          video: 'true',
          replies: 'none',
          following: 'true',
          until: '2024-03-04',
          excludeDomain: 'example.test',
        })
        await screen.rerenderAsync(
          <AdvancedSearchDialog
            disabled={false}
            q="cats"
            filters={{}}
            onSubmit={onSubmit}
          />,
        )
        expect(input('Search query').value).toBe('dogs')
        await screen.rerenderAsync(
          <AdvancedSearchDialog
            disabled={false}
            q="new"
            filters={{}}
            onSubmit={onSubmit}
          />,
        )
        expect(input('Search query').value).toBe('new')
        expect(screen.queryAllByTestId('filter-row')).toHaveLength(0)
      },
    )
  }
  it('limits rows at twenty and uses original translated plural, enables add after removal', async () => {
    mockWeb = false
    const onSubmit = jest.fn()
    const screen = await renderAsync(
      <AdvancedSearchDialog
        disabled={false}
        q=""
        filters={{}}
        onSubmit={onSubmit}
      />,
      {wrapper: provider('en')},
    )
    for (let i = 0; i < 20; i++)
      fireEvent.press(
        screen.getByRole('button', {name: 'Add another search filter'}),
      )
    expect(screen.getAllByTestId('filter-row')).toHaveLength(20)
    expect(
      screen.getByText(
        'You’ve reached the maximum of 20 filters. Add more values to an existing filter instead of creating new ones.',
      ),
    ).toBeTruthy()
    expect(
      screen.getByRole('button', {name: 'Add another search filter'}),
    ).toBeDisabled()
    expect(mockRaf).toHaveBeenCalledTimes(20)
    act(() => filter().onRemove())
    expect(screen.getAllByTestId('filter-row')).toHaveLength(19)
    expect(screen.queryByTestId('limit-message')).toBeNull()
    expect(
      screen.getByRole('button', {name: 'Add another search filter'}),
    ).not.toBeDisabled()
    fireEvent.press(screen.getByRole('button', {name: 'Cancel'}))
    expect(mockClose).toHaveBeenCalledWith()
    expect(onSubmit).not.toHaveBeenCalled()
  })
  it('uses the original German plural and catalogue identifier', async () => {
    mockWeb = false
    const screen = await renderAsync(
      <AdvancedSearchDialog
        disabled={false}
        q=""
        filters={{}}
        onSubmit={() => {}}
      />,
      {wrapper: provider('de')},
    )
    for (let i = 0; i < 20; i++)
      fireEvent.press(
        screen.getByRole('button', {name: 'Weiteren Suchfilter hinzufügen'}),
      )
    expect(
      screen.getByText(
        'Du hast die maximale Anzahl von 20 Filtern erreicht. Füge einem bestehenden Filter weitere Werte hinzu, anstatt neue Filter zu erstellen.',
      ),
    ).toBeTruthy()
  })
})
