import {type ReactNode} from 'react'
import {ScrollView} from 'react-native'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {Lightbox as Native} from './Lightbox'
import {type Lightbox} from './lightboxState'
import {type ImageSource} from './types'

const Web = jest.requireActual<typeof import('./Lightbox')>(
  './Lightbox.web.res.js',
).Lightbox

let mockActive: Lightbox | null
let mockReduceMotion = false
const mockClose = jest.fn(() => true)
const mockChange = jest.fn<void, [number]>()
const mockSave = jest.fn<Promise<void>, [string]>()
const mockShare = jest.fn<Promise<void>, [{uri: string}]>()
const mockDownload = jest.fn<Promise<void>, [{uri: string}]>()
const mockToast = jest.fn()
const mockGuard = jest.fn()
type PagerProps = {
  lightbox: Lightbox | null
  onRequestClose: () => void
  onPressSave: (uri: string) => void
  onPressShare: (uri: string) => void
}
const mockPager = jest.fn<void, [PagerProps]>()
const mockMenu = new Map<string, () => unknown>()

jest.mock('./lightboxState', () => ({
  useLightbox: () => ({activeLightbox: mockActive}),
  useLightboxControls: () => ({closeLightbox: mockClose}),
}))
jest.mock('#/lib/media/saveImage', () => ({
  useSaveImageToMediaLibrary: () => mockSave,
}))
jest.mock('#/lib/media/manip', () => ({
  shareImageModal: (input: {uri: string}) => mockShare(input),
  saveImageToMediaLibrary: (input: {uri: string}) => mockDownload(input),
}))
jest.mock('./pager/ImagePager', () => {
  const ImagePager = (props: PagerProps) => {
    mockPager(props)
    return null
  }
  return {__esModule: true, default: ImagePager, make: ImagePager}
})
jest.mock('#/alf', () => ({
  ThemeProvider: ({children}: {children: ReactNode}) => children,
  useTheme: () => ({palette: {white: '#fff'}}),
  useBreakpoints: () => ({gtPhone: true}),
  atoms: {
    absolute: {position: 'absolute'},
    fixed: {position: 'fixed'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
    fade_in: {animationName: 'fade'},
    zoom_fade_in: {animationName: 'zoom'},
    text_md: {fontSize: 14},
    sr_only: {position: 'absolute'},
  },
  flatten: (styles: object[]) =>
    jest
      .requireActual<typeof import('react-native')>('react-native')
      .StyleSheet.flatten(styles),
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({reduceMotionEnabled: mockReduceMotion}),
}))
jest.mock('@lingui/react', () => ({
  useLingui: () => ({_: ({message}: {message: string}) => message}),
  Trans: ({message}: {message: string}) => message,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Dialog', () => ({Backdrop: () => null}))
jest.mock('#/components/Loader', () => ({
  Loader: () => {
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(T, null, 'loading')
  },
}))
jest.mock('@radix-ui/react-focus-guards', () => ({
  useFocusGuards: () => mockGuard(),
}))
jest.mock('@radix-ui/react-focus-scope', () => ({
  FocusScope: ({children}: {children: ReactNode}) => children,
}))
jest.mock('react-remove-scroll-bar', () => ({RemoveScrollBar: () => null}))
jest.mock('expo-image', () => ({
  Image: (props: object) => {
    const {View: V} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(V, {testID: 'image', ...props})
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({label, onPress}: {label: string; onPress: () => void}) => {
    const {Pressable: P} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(P, {accessibilityLabel: label, onPress})
  },
}))
jest.mock('./chrome/CircleChromeButton', () => {
  const {Pressable: P} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Button = ({label, onPress}: {label: string; onPress: () => void}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(P, {accessibilityLabel: label, onPress})
  return {CircleChromeButton: Button, make: Button}
})
jest.mock('./chrome/PagerDots', () => {
  const Dots = ({count, activeIndex}: {count: number; activeIndex: number}) => {
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(T, null, activeIndex + 1, '/', count)
  }
  return {PagerDots: Dots, make: Dots}
})
jest.mock('#/components/Menu', () => ({
  Root: ({children}: {children: ReactNode}) => children,
  Trigger: ({children}: {children: (arg: {props: object}) => ReactNode}) =>
    children({props: {onPress: () => {}}}),
  Outer: ({children}: {children: ReactNode}) => children,
  Group: ({children}: {children: ReactNode}) => children,
  Item: ({
    children,
    label,
    onPress,
  }: {
    children: ReactNode
    label: string
    onPress: () => unknown
  }) => {
    mockMenu.set(label, onPress)
    const {View: V} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(V, null, children)
  },
  ItemText: ({children}: {children: ReactNode}) => {
    const {Text: T} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(T, null, children)
  },
  ItemIcon: () => null,
}))

const images: ImageSource[] = ['first', 'second'].map(uri => ({
  uri,
  thumbUri: uri,
  dimensions: null,
  thumbDimensions: null,
  thumbRect: null,
  alt: uri + ' alt',
  type: 'image',
}))
const historyState = {lightbox: true}
const mockHistory = {
  state: historyState as {lightbox?: boolean} | null,
  pushState: jest.fn(),
  back: jest.fn(),
}
const listeners = new Map<string, (event: unknown) => void>()
const add = jest.fn((name: string, callback: (event: unknown) => void) =>
  listeners.set(name, callback),
)
const remove = jest.fn((name: string, callback: (event: unknown) => void) => {
  if (listeners.get(name) === callback) listeners.delete(name)
})

const originals = new Map<string, PropertyDescriptor | undefined>()
function globalValue(name: string, value: unknown) {
  if (!originals.has(name))
    originals.set(name, Object.getOwnPropertyDescriptor(globalThis, name))
  Object.defineProperty(globalThis, name, {
    configurable: true,
    writable: true,
    value,
  })
}

beforeEach(() => {
  jest.clearAllMocks()
  mockMenu.clear()
  listeners.clear()
  mockActive = {id: 'one', index: 0, images, onIndexChange: mockChange}
  mockReduceMotion = false
  mockHistory.state = historyState
  mockSave.mockResolvedValue(undefined)
  mockShare.mockResolvedValue(undefined)
  mockDownload.mockResolvedValue(undefined)
  globalValue('history', mockHistory)
  // RN's window alias may be globalThis. Do not replace it; only its methods.
  globalValue('addEventListener', add)
  globalValue('removeEventListener', remove)
  globalValue('navigator', undefined)
})
afterEach(() => {
  for (const [name, descriptor] of originals) {
    if (descriptor) Object.defineProperty(globalThis, name, descriptor)
    else Reflect.deleteProperty(globalThis, name)
  }
  originals.clear()
})

test('native forwards the exact lightbox and fire-and-forget controls', () => {
  const {rerender} = render(<Native />)
  const props = mockPager.mock.lastCall![0]
  expect(props.lightbox).toBe(mockActive)
  expect(props.onRequestClose()).toBeUndefined()
  expect(props.onPressSave('save')).toBeUndefined()
  expect(props.onPressShare('share')).toBeUndefined()
  expect(mockClose).toHaveBeenCalledTimes(1)
  expect(mockSave).toHaveBeenCalledWith('save')
  expect(mockShare).toHaveBeenCalledWith({uri: 'share'})
  rerender(<Native />)
  expect(mockPager.mock.lastCall?.[0].onRequestClose).toBe(props.onRequestClose)
})

test('inactive web root does not install history or focus guards', () => {
  mockActive = null
  const {toJSON} = render(<Web />)
  expect(toJSON()).toBeNull()
  expect(mockGuard).not.toHaveBeenCalled()
  expect(mockHistory.pushState).not.toHaveBeenCalled()
})

test('web navigation, image loading, alt expansion and close preserve event order', () => {
  const {unmount} = render(<Web />)
  expect(mockHistory.pushState).toHaveBeenCalledWith({lightbox: true}, '')
  expect(mockGuard).toHaveBeenCalled()
  expect(screen.getByTestId('image').props.source).toEqual({uri: 'first'})
  expect(screen.getByText('loading')).toBeTruthy()
  fireEvent(screen.getByTestId('image'), 'load')
  expect(screen.queryByText('loading')).toBeNull()
  expect(screen.getByText('first alt').props.numberOfLines).toBe(3)
  fireEvent.press(screen.getByLabelText('Expand alt text'))
  expect(screen.getByText('first alt').props.numberOfLines).toBe(0)
  expect(screen.UNSAFE_getByType(ScrollView).props.scrollEnabled).toBe(true)
  act(() => listeners.get('keydown')?.({key: 'ArrowLeft'}))
  expect(mockChange).not.toHaveBeenCalled()
  act(() => listeners.get('keydown')?.({key: 'ArrowRight'}))
  expect(mockChange).toHaveBeenLastCalledWith(1)
  expect(screen.getByTestId('image').props.source).toEqual({uri: 'second'})
  act(() => listeners.get('keydown')?.({key: 'ArrowRight'}))
  expect(mockChange).toHaveBeenCalledTimes(1)
  fireEvent.press(screen.getByLabelText('Previous image'))
  expect(mockChange.mock.calls).toEqual([[1], [0]])
  const preventDefault = jest.fn()
  act(() => listeners.get('keydown')?.({key: 'Escape', preventDefault}))
  expect(preventDefault).toHaveBeenCalledTimes(1)
  expect(mockClose).toHaveBeenCalledTimes(1)
  unmount()
  expect(listeners.size).toBe(0)
  expect(mockHistory.back).toHaveBeenCalledTimes(1)
})

test.each(['popstate', 'external navigation'])(
  'leaves history untouched after %s',
  mode => {
    const {unmount} = render(<Web />)
    if (mode === 'popstate') {
      act(() => listeners.get('popstate')?.({}))
      expect(mockClose).toHaveBeenCalledTimes(1)
    } else mockHistory.state = {}
    unmount()
    expect(mockHistory.back).not.toHaveBeenCalled()
  },
)

test('share prefers native navigator receiver and swallows raw failure', async () => {
  render(<Web />)
  const reason = {raw: true}
  const share = jest.fn(function (this: unknown, input: {url: string}) {
    expect(this).toBe(nav)
    expect(input).toEqual({url: 'first'})
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate foreign raw rejection
    return Promise.reject(reason)
  })
  let reads = 0
  const nav = {
    get share() {
      reads++
      return share
    },
    clipboard: {writeText: jest.fn()},
  }
  globalValue('navigator', nav)
  await act(async () => {
    await mockMenu.get('Share image')?.()
  })
  expect(reads).toBe(2)
  expect(share).toHaveBeenCalledTimes(1)
  expect(nav.clipboard.writeText).not.toHaveBeenCalled()
  expect(mockToast).not.toHaveBeenCalled()
})

test('clipboard fallback preserves raw getter errors and toast outcomes', async () => {
  render(<Web />)
  const reason = {raw: true}
  const clipboard = {
    writeText: jest.fn(function (this: unknown, uri: string) {
      expect(this).toBe(clipboard)
      expect(uri).toBe('first')
      return Promise.resolve()
    }),
  }
  globalValue('navigator', {share: undefined, clipboard})
  await act(async () => {
    await mockMenu.get('Share image')?.()
  })
  expect(mockToast).toHaveBeenCalledWith('Link copied to clipboard')
  clipboard.writeText.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error -- deliberate foreign raw exception
    throw reason
  })
  await act(async () => {
    await mockMenu.get('Share image')?.()
  })
  expect(mockToast).toHaveBeenLastCalledWith('Failed to copy link', {
    type: 'error',
  })
  globalValue('navigator', {
    get share() {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate foreign raw exception
      throw reason
    },
  })
  await expect(mockMenu.get('Share image')?.()).rejects.toBe(reason)
  expect(mockToast).toHaveBeenCalledTimes(2)
  globalValue('navigator', undefined)
  await expect(mockMenu.get('Share image')?.()).resolves.toBeUndefined()
})

test('download requests current image and reports only rejection', async () => {
  render(<Web />)
  act(() => listeners.get('keydown')?.({key: 'ArrowRight'}))
  expect(mockMenu.get('Download image')?.()).toBeUndefined()
  await act(async () => {
    await Promise.resolve()
  })
  expect(mockDownload).toHaveBeenCalledWith({uri: 'second'})
  expect(mockToast).not.toHaveBeenCalled()
  mockDownload.mockRejectedValueOnce('raw')
  await act(async () => {
    mockMenu.get('Download image')?.()
    await Promise.resolve()
  })
  expect(mockToast).toHaveBeenCalledWith('Failed to save image', {
    type: 'error',
  })
})

test('share settles on the original native async turn', async () => {
  render(<Web />)
  const trace: string[] = []
  const reasons = [undefined, 'raw']
  for (const reason of reasons) {
    trace.length = 0
    globalValue('navigator', {
      share: () => {
        trace.push('start')
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- deliberate foreign raw rejection
        return reason === undefined ? Promise.resolve() : Promise.reject(reason)
      },
    })
    const pending = mockMenu.get('Share image')?.() as Promise<void>
    void pending.then(() => trace.push('settled'))
    trace.push('sync')
    queueMicrotask(() => trace.push('one'))
    await Promise.resolve()
    trace.push('after one')
    await pending
    expect(trace).toEqual(['start', 'sync', 'one', 'after one', 'settled'])
  }
})
