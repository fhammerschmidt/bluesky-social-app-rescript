import {type PropsWithChildren, type RefCallback} from 'react'
import {Text as MockText} from 'react-native'
import {act, renderAsync} from '@testing-library/react-native'

import {type AutocompleteItem} from '#/components/Autocomplete/types'

const {SearchAutocompleteInput: Web} = jest.requireActual<
  typeof import('../../SearchAutocompleteInput')
>('../../SearchAutocompleteInput.res.js')
const {SearchAutocompleteInput: Native} = jest.requireActual<
  typeof import('../../SearchAutocompleteInput')
>('../../SearchAutocompleteInput.native.res.js')
type InputProps = {
  ref?: React.Ref<unknown>
  value?: string
  onFocus?: (event: unknown) => void
  onBlur?: (event: unknown) => void
  onChangeText?: (text: string) => void
  [key: string]: unknown
}
const mockInput = jest.fn((_props: InputProps) => {})
const mockAnchor = jest.fn()
const mockInputAnchor = jest.fn()
const mockUpdatePosition = jest.fn()
const mockNavigate = jest.fn()
const mockUseSearch = jest.fn((_query: string) => {})
const mockUseSift = jest.fn((_options: unknown) => {})
const mockView = jest.fn((_props: Record<string, unknown>) => {})
const mockBlur = jest.fn()
const mockTarget = {blur: mockBlur}
const mockSift = {
  refs: {setAnchor: mockAnchor},
  targetProps: {
    ref: mockInputAnchor,
    role: 'combobox',
    'aria-controls': 'result-list',
    extra: 'forwarded',
  },
  updatePosition: mockUpdatePosition,
}
const mockItems: AutocompleteItem[] = [
  {type: 'search', key: 'search', value: 'cats'},
  {
    type: 'profile',
    key: 'one',
    value: 'first.test',
    profile: {did: 'did:plc:a', handle: 'first.test'},
  },
  {
    type: 'topic',
    key: 'topic',
    value: 'cats',
    postCount: 1,
    trending: false,
    startsSection: true,
    endsSection: true,
  },
  {
    type: 'profile',
    key: 'two',
    value: 'second.test',
    profile: {did: 'did:plc:b', handle: 'second.test'},
  },
]
type Drop = {
  sift: unknown
  data: AutocompleteItem[]
  onSelect: (item: AutocompleteItem) => void
  onDismiss: () => void
  fullWidth: boolean
}
const mockDropdown = jest.fn((_props: Drop) => {})

jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const descriptors = Object.getOwnPropertyDescriptors(actual)
  Object.defineProperty(descriptors, 'View', {
    value: {
      configurable: true,
      enumerable: true,
      value: (props: PropsWithChildren<Record<string, unknown>>) => {
        mockView(props)
        return props.children
      },
    },
  })
  return Object.defineProperties({}, descriptors)
})
jest.mock('#/alf', () => ({atoms: {p_sm: {padding: 8}}}))
jest.mock('@bsky.app/sift', () => ({
  useSift: (options: unknown) => {
    mockUseSift(options)
    return mockSift
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => ({navigate: mockNavigate}),
}))
jest.mock('#/components/Autocomplete/TopicAutocomplete', () => ({
  useSearchAutocomplete: (query: string) => {
    mockUseSearch(query)
    return mockItems
  },
}))
jest.mock('#/components/Autocomplete', () => {
  const Autocomplete = (props: Drop) => {
    'use no memo'
    mockDropdown(props)
    return <MockText>autocomplete results</MockText>
  }
  return {Autocomplete, make: Autocomplete}
})
jest.mock('#/components/forms/SearchInput', () => {
  const SearchInput = (props: InputProps) => {
    mockInput(props)
    return null
  }
  return {SearchInput, make: SearchInput}
})

function lastInput() {
  return mockInput.mock.lastCall![0]
}
function lastDropdown() {
  return mockDropdown.mock.lastCall![0]
}
beforeEach(() => jest.clearAllMocks())

describe('search autocomplete platform input', () => {
  it('native reads and omits only web-only props, preserving original ref and callbacks', async () => {
    const ref = jest.fn()
    const onFocus = jest.fn(),
      onBlur = jest.fn(),
      onChangeText = jest.fn(),
      onSelectProfile = jest.fn(),
      onSelectSearch = jest.fn()
    await renderAsync(
      <Native
        fixedParams
        onSelectProfile={onSelectProfile}
        onSelectSearch={onSelectSearch}
        label="Search"
        value="cats"
        ref={ref}
        onFocus={onFocus}
        onBlur={onBlur}
        onChangeText={onChangeText}
        testID="input"
      />,
    )
    expect(lastInput()).toMatchObject({
      label: 'Search',
      value: 'cats',
      ref,
      onFocus,
      onBlur,
      onChangeText,
      testID: 'input',
    })
    expect(lastInput()).not.toHaveProperty('fixedParams')
    expect(lastInput()).not.toHaveProperty('onSelectProfile')
    expect(lastInput()).not.toHaveProperty('onSelectSearch')
    expect(mockUseSearch).not.toHaveBeenCalled()
    expect(mockUseSift).not.toHaveBeenCalled()
    const reads: string[] = []
    const props = Object.defineProperties(
      {},
      {
        fixedParams: {
          enumerable: true,
          get() {
            reads.push('fixed')
            return true
          },
        },
        onSelectProfile: {
          enumerable: true,
          get() {
            reads.push('profile')
            return onSelectProfile
          },
        },
        onSelectSearch: {
          enumerable: true,
          get() {
            reads.push('search')
            return onSelectSearch
          },
        },
        value: {
          enumerable: true,
          get() {
            reads.push('value')
            return 'cats'
          },
        },
      },
    )
    function NativeProbe() {
      return Native(props)
    }
    await renderAsync(<NativeProbe />)
    expect(reads).toEqual(['fixed', 'profile', 'search', 'value'])
    expect(lastInput().value).toBe('cats')
  })
  it('web tracks focus/dismissal, suppresses fixed queries, forwards refs/props and cleans merged refs', async () => {
    const cleanup = jest.fn()
    const ref = jest.fn(() => cleanup)
    const onFocus = jest.fn(),
      onBlur = jest.fn(),
      onChangeText = jest.fn(),
      onSelectProfile = jest.fn(),
      onSelectSearch = jest.fn()
    const screen = await renderAsync(
      <Web
        label="Search"
        value="cats"
        ref={ref}
        onFocus={onFocus}
        onBlur={onBlur}
        onChangeText={onChangeText}
        onSelectProfile={onSelectProfile}
        onSelectSearch={onSelectSearch}
        testID="input"
      />,
    )
    expect(mockUseSearch).toHaveBeenLastCalledWith('')
    expect(mockUseSift).toHaveBeenLastCalledWith({
      offset: 8,
      placement: 'bottom',
    })
    expect(lastInput()).toMatchObject({
      label: 'Search',
      value: 'cats',
      role: 'combobox',
      'aria-controls': 'result-list',
      extra: 'forwarded',
      testID: 'input',
    })
    const host = mockView.mock.lastCall![0]
    expect(host.collapsable).toBe(false)
    expect(host.ref).toBe(mockAnchor)
    ;(host.onLayout as () => void)()
    expect(mockUpdatePosition).toHaveBeenCalledTimes(1)
    expect(screen.queryByText('autocomplete results')).toBeNull()
    const focusEvent = {nativeEvent: {target: 1}}
    act(() => lastInput().onFocus?.(focusEvent))
    expect(onFocus).toHaveBeenCalledWith(focusEvent)
    expect(mockUseSearch).toHaveBeenLastCalledWith('cats')
    expect(lastDropdown()).toMatchObject({
      sift: mockSift,
      data: mockItems,
      fullWidth: true,
    })
    act(() => lastDropdown().onDismiss())
    expect(mockUseSearch).toHaveBeenLastCalledWith('')
    expect(screen.queryByText('autocomplete results')).toBeNull()
    act(() => lastInput().onChangeText?.('cats!'))
    expect(onChangeText).toHaveBeenLastCalledWith('cats!')
    expect(screen.getByText('autocomplete results')).toBeTruthy()
    const refCallback = lastInput().ref as RefCallback<unknown>
    const release = refCallback(mockTarget)
    expect(ref).toHaveBeenCalledWith(mockTarget)
    expect(mockInputAnchor).toHaveBeenCalledWith(mockTarget)
    lastDropdown().onSelect(mockItems[3])
    expect(onSelectProfile).toHaveBeenCalledWith(
      mockItems[3].type === 'profile' ? mockItems[3].profile : null,
      1,
    )
    expect(mockBlur).toHaveBeenCalledTimes(1)
    lastDropdown().onSelect(mockItems[0])
    expect(onSelectSearch).toHaveBeenCalledWith('cats')
    lastDropdown().onSelect(mockItems[2])
    expect(mockNavigate).toHaveBeenCalledWith('TopicFeed', {value: 'cats'})
    expect(mockBlur).toHaveBeenCalledTimes(3)
    if (typeof release === 'function') release()
    expect(cleanup).toHaveBeenCalledTimes(1)
    expect(mockInputAnchor).toHaveBeenLastCalledWith(null)
    act(() => lastInput().onBlur?.(focusEvent))
    expect(onBlur).toHaveBeenCalledWith(focusEvent)
    expect(mockUseSearch).toHaveBeenLastCalledWith('')
    await screen.rerenderAsync(
      <Web value="cats" fixedParams onChangeText={onChangeText} />,
    )
    act(() => lastInput().onFocus?.(focusEvent))
    expect(mockUseSearch).toHaveBeenLastCalledWith('')
    expect(screen.queryByText('autocomplete results')).toBeNull()
  })
})
