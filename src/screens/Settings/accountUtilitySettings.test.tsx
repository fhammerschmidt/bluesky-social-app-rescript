import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useRef as mockUseRef,
} from 'react'
import {
  Platform,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {formatDateTime} from '#/lib/strings/time'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {AboutSettingsScreen} from './AboutSettings'
import {AppPasswordsScreen} from './AppPasswords'

type Password = {name: string; createdAt: string; privileged?: boolean}
type DialogControl = {id: string; open: () => void; close: () => void}
type ConfirmProps = {
  control: DialogControl
  title: string
  description: string
  onConfirm: () => Promise<void>
  confirmButtonCta: string
  confirmButtonColor: string
}
type ButtonProps = {
  children?:
    | React.ReactNode
    | ((state: {hovered: boolean; pressed: boolean}) => React.ReactNode)
  label: string
  onPress: () => void
  onLongPress?: () => void
  disabled?: boolean
  accessibilityHint?: string
}
type MutationOptions = {
  mutationFn: () => Promise<number>
  onSuccess: (value: number) => void
}
type AnimatedProps = PropsWithChildren<{
  entering: unknown
  exiting: unknown
  layout: unknown
  style: unknown
}>
const mockEpochContext = createContext(0)
let epoch = 0
let mockPasswords: Password[] | undefined
let mockError: unknown
let mockNative: 'ios' | 'android' | 'web'
let mockDev = false,
  mockDemo = false,
  mockPending = false
let mockDeviceId: string | null | undefined
let mockDisk = 100
const mockDelete = jest.fn<Promise<void>, [{name: string}]>()
const mockToast = jest.fn((_message: string) => {})
const mockPrompt = jest.fn((_props: ConfirmProps) => {})
const mockAdd = jest.fn(
  (_props: {control: DialogControl; passwords: string[]}) => {},
)
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockLink = jest.fn((_props: {to: string; label: string}) => {})
const mockDialogControls: DialogControl[] = []
const mockPromptControls: DialogControl[] = []
const mockReport = jest.fn((_props: {control: DialogControl}) => {})
const mockAnimate = jest.fn((_props: AnimatedProps) => {})
const mockFadeIn = {kind: 'in'},
  mockFadeOut = {kind: 'out'},
  mockDelay = jest.fn((_ms: number) => ({kind: 'layout'})),
  mockLinear = {delay: mockDelay}
const mockMutationOptions = jest.fn((_opts: MutationOptions) => {})
const mockClear = jest.fn()
const mockSetDev = jest.fn((_value: boolean) => {})
const mockSetDemo = jest.fn((_value: boolean) => {})
const mockClipboard = jest.fn((_text: string) => Promise.resolve(true))
const mockDiskRead = jest.fn(() => mockDisk)
const mockPurgeImages = jest.fn(),
  mockPurgeVideos = jest.fn()
const mockClearDiskCache = jest.fn<Promise<boolean>, []>()
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) =>
      key === 'pl_xl'
        ? {paddingLeft: 24}
        : key === 'gap_sm'
          ? {gap: 8}
          : {atom: String(key)},
  },
)
const mockTheme = {
  palette: {
    contrast_500: 'gray',
    contrast_300: 'silver',
    negative_500: 'red',
    yellow: 'yellow',
  },
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    text_contrast_high: {color: 'navy'},
    border_contrast_low: {borderColor: 'edge'},
    bg_contrast_25: {backgroundColor: 'bg'},
  },
}
function mockControl(controls: DialogControl[]) {
  const ref = mockUseRef<DialogControl | undefined>(undefined)
  if (!ref.current) {
    ref.current = {
      id: String(controls.length),
      open: jest.fn(),
      close: jest.fn(),
    }
    controls.push(ref.current)
  }
  return ref.current
}

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/state/queries/appPasswordQueries', () => ({
  useAppPasswordsQuery: () => {
    mockUseContext(mockEpochContext)
    return {data: mockPasswords, error: mockError}
  },
  useAppPasswordDeleteMutation: () => ({mutateAsync: mockDelete}),
}))
jest.mock('#/lib/strings/errors', () => ({cleanError: () => 'clean error'}))
jest.mock('expo-localization', () => ({
  getCalendars: () => [{uses24hourClock: true}],
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockClipboard(value),
}))
jest.mock('expo-file-system', () => ({
  Paths: {
    get availableDiskSpace() {
      return mockDiskRead()
    },
  },
}))
jest.mock('expo-image', () => ({
  Image: {clearDiskCache: () => mockClearDiskCache()},
}))
jest.mock('#/state/ComposerImageState', () => ({
  purgeTemporaryImageFiles: () => mockPurgeImages(),
}))
jest.mock('#/lib/media/video/videoCleanup', () => ({
  purgeCompressedVideos: () => mockPurgeVideos(),
}))
jest.mock('#/analytics/identifiers', () => ({getDeviceId: () => mockDeviceId}))
jest.mock('#/env', () => ({
  APP_VERSION: 'test-version',
  APP_METADATA: 'test-metadata',
  BUNDLE_DATE: 12345678,
  get IS_NATIVE() {
    return mockNative !== 'web'
  },
  get IS_ANDROID() {
    return mockNative === 'android'
  },
  get IS_IOS() {
    return mockNative === 'ios'
  },
}))
jest.mock('#/storage/hooks/devMode', () => ({
  useDevMode: () => {
    mockUseContext(mockEpochContext)
    return [mockDev, mockSetDev]
  },
}))
jest.mock('#/storage/hooks/demoMode', () => ({
  useDemoMode: () => {
    mockUseContext(mockEpochContext)
    return [mockDemo, mockSetDemo]
  },
}))
jest.mock('@tanstack/react-query', () => ({
  useMutation: (options: MutationOptions) => {
    mockUseContext(mockEpochContext)
    mockMutationOptions(options)
    return {mutate: mockClear, isPending: mockPending}
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string) => mockToast(message),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl(mockDialogControls),
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl(mockPromptControls),
  Basic: (props: ConfirmProps) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/screens/Settings/components/AddAppPasswordDialog', () => {
  const AddAppPasswordDialog = (props: {
    control: DialogControl
    passwords: string[]
  }) => {
    mockAdd(props)
    return null
  }
  return {AddAppPasswordDialog, make: AddAppPasswordDialog}
})
jest.mock('#/components/SendErrorReportDialog', () => {
  const mockComponentAlias = (props: {control: DialogControl}) => {
    mockReport(props)
    return null
  }
  return {SendErrorReportDialog: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/screens/Settings/components/OTAInfo', () => ({
  OTAInfo: () => <MockView testID="ota" />,
}))
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = ({message}: {message: string}) => (
    <MockText>{message}</MockText>
  )
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const mockComponentAlias = ({
    title,
    message,
    details,
  }: {
    title: string
    message: string
    details: string
  }) => (
    <MockText>
      {title}
      {message}
      {details}
    </MockText>
  )
  return {ErrorScreen: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: AnimatedProps) => {
      mockAnimate(props)
      return <MockView>{props.children}</MockView>
    },
  },
  get FadeIn() {
    return mockFadeIn
  },
  get FadeOut() {
    return mockFadeOut
  },
  get LinearTransition() {
    return mockLinear
  },
  LayoutAnimationConfig: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children, testID}: PropsWithChildren<{testID?: string}>) => (
    <MockView testID={testID}>{children}</MockView>
  ),
  Header: {
    Outer: ({children}: PropsWithChildren) => <>{children}</>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <>{children}</>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
  Content: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint={props.accessibilityHint ?? ''}
        onPress={props.onPress}
        onLongPress={props.onLongPress}
        disabled={props.disabled}>
        {typeof props.children === 'function'
          ? props.children({hovered: false, pressed: false})
          : props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: {
    to: string
    label: string
    children: (state: {hovered: boolean; pressed: boolean}) => React.ReactNode
  }) => {
    mockLink(props)
    return (
      <MockView>{props.children({hovered: false, pressed: false})}</MockView>
    )
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockView testID="loader" />,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconGrowth', () => ({
  Growth_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => <MockView testID="warning" />,
}))
jest.mock('#/components/icons/SvgIconAtom', () => ({
  Atom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBroomSparkle', () => ({
  BroomSparkle_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBubble', () => ({
  Bubbles_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCodeLines', () => ({
  CodeLines_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconGlobe', () => ({
  Globe_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconNewspaper', () => ({
  Newspaper_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWrench', () => ({
  Wrench_Stroke2_Corner2_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockEpochContext.Provider value={epoch}>
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  </mockEpochContext.Provider>
)
const passwordProps = {} as ComponentProps<typeof AppPasswordsScreen>
const aboutProps = {} as ComponentProps<typeof AboutSettingsScreen>
beforeEach(() => {
  jest.clearAllMocks()
  epoch = 0
  mockPasswords = undefined
  mockError = undefined
  mockNative = 'android'
  mockDev = false
  mockDemo = false
  mockPending = false
  mockDeviceId = 'synthetic-device'
  mockDisk = 100
  mockDialogControls.length = 0
  mockPromptControls.length = 0
  mockDelete.mockResolvedValue(undefined)
  mockClearDiskCache.mockResolvedValue(true)
  i18n.activate('en')
})

test('app passwords loading/empty/error and actual dates, privileged warning, animation and delete confirmation with raw rejection', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <AppPasswordsScreen {...passwordProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('AppPasswordsScreen')).toBeTruthy()
  expect(screen.getByTestId('loader')).toBeTruthy()
  await fireEventAsync.press(screen.getByLabelText('Add App Password'))
  expect(mockDialogControls[0].open).toHaveBeenCalledTimes(1)
  expect(mockAdd).toHaveBeenLastCalledWith({
    control: mockDialogControls[0],
    passwords: [],
  })
  mockPasswords = []
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AppPasswordsScreen {...passwordProps} />
    </Wrapper>,
  )
  expect(screen.getByText('No app passwords yet')).toBeTruthy()
  expect(screen.queryByTestId('loader')).toBeNull()
  mockPasswords = [
    {name: 'read only', createdAt: '2025-01-02T03:04:05.000Z'},
    {
      name: 'privileged',
      createdAt: '2025-02-03T04:05:06.000Z',
      privileged: true,
    },
  ]
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AppPasswordsScreen {...passwordProps} />
    </Wrapper>,
  )
  expect(mockAdd).toHaveBeenLastCalledWith({
    control: mockDialogControls[0],
    passwords: ['read only', 'privileged'],
  })
  expect(screen.getByText('Allows access to direct messages')).toBeTruthy()
  expect(screen.getAllByTestId('warning')).toHaveLength(1)
  expect(
    screen.getByText(
      'Created ' +
        formatDateTime(i18n, mockPasswords[0].createdAt, {
          year: 'numeric',
          month: 'numeric',
          day: 'numeric',
          hour: '2-digit',
          minute: '2-digit',
        }),
    ),
  ).toBeTruthy()
  expect(
    mockAnimate.mock.calls
      .slice(-2)
      .every(([p]) => p.entering === mockFadeIn && p.exiting === mockFadeOut),
  ).toBe(true)
  expect(mockDelay.mock.calls).toEqual([[150], [150]])
  expect(mockDelay.mock.contexts[0]).toBe(mockLinear)
  const prompt = mockPrompt.mock.calls.findLast(([p]) =>
    p.description.includes('privileged'),
  )?.[0]
  expect(prompt).toMatchObject({
    title: 'Delete app password?',
    description:
      'Are you sure you want to delete the app password "privileged"?',
    confirmButtonCta: 'Delete',
    confirmButtonColor: 'negative',
  })
  await fireEventAsync.press(screen.getAllByLabelText('Delete app password')[1])
  expect(prompt?.control.open).toHaveBeenCalledTimes(1)
  expect(mockDelete).not.toHaveBeenCalled()
  const rejection = {reason: 'raw'}
  mockDelete.mockRejectedValueOnce(rejection)
  if (!prompt) throw Error('Missing prompt')
  await expect(prompt.onConfirm()).rejects.toBe(rejection)
  expect(mockToast).not.toHaveBeenCalled()
  await prompt.onConfirm()
  expect(mockDelete).toHaveBeenLastCalledWith({name: 'privileged'})
  expect(mockToast).toHaveBeenLastCalledWith('App password deleted')
  mockError = {}
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AppPasswordsScreen {...passwordProps} />
    </Wrapper>,
  )
  expect(screen.queryByLabelText('Add App Password')).toBeNull()
  expect(
    screen.getByText(/There was an issue fetching your app passwords/),
  ).toBeTruthy()
  expect(mockAdd.mock.calls.at(-1)?.[0].passwords).toEqual([
    'read only',
    'privileged',
  ])
})

test('About links, report prompt, exact clipboard string and developer/demo controls, no real device data', async () => {
  mockNative = 'ios'
  const screen = await renderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  expect(mockLink.mock.calls.map(([p]) => p.to)).toEqual([
    'https://bsky.social/about/support/tos',
    'https://bsky.social/about/support/privacy-policy',
    expect.any(String),
    '/sys/log',
  ])
  await fireEventAsync.press(screen.getByLabelText('Send error report'))
  expect(mockPromptControls[0].open).toHaveBeenCalledTimes(1)
  expect(mockReport.mock.calls.at(-1)?.[0].control).toBe(mockPromptControls[0])
  const version = screen.getByLabelText('Version test-version')
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.label === 'Version test-version',
    )?.[0].accessibilityHint,
  ).toBe('Copies build version to clipboard')
  await fireEventAsync.press(version)
  expect(mockClipboard).toHaveBeenLastCalledWith(
    `Build version: test-version; Bundle info: test-metadata; Bundle date: 12345678; Platform: ${Platform.OS}; Platform version: ${Platform.Version}; Device ID: synthetic-device`,
  )
  expect(mockToast).toHaveBeenLastCalledWith(
    'Copied build version to clipboard',
  )
  mockDeviceId = null
  await fireEventAsync.press(version)
  expect(mockClipboard.mock.calls.at(-1)?.[0]).toMatch(/Device ID: N\/A$/)
  expect(screen.queryByTestId('ota')).toBeNull()
  await fireEventAsync(version, 'longPress')
  expect(mockSetDev).toHaveBeenLastCalledWith(true)
  expect(mockToast).toHaveBeenLastCalledWith('Developer mode enabled')
  mockDev = true
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('ota')).toBeTruthy()
  await fireEventAsync.press(screen.getByLabelText('Enable demo mode'))
  expect(mockSetDemo).toHaveBeenLastCalledWith(true)
  expect(mockToast).toHaveBeenLastCalledWith('Demo mode enabled')
  mockDemo = true
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  await fireEventAsync.press(screen.getByLabelText('Disable demo mode'))
  expect(mockSetDemo).toHaveBeenLastCalledWith(false)
  mockPending = true
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.label === 'Disable demo mode',
    )?.[0].disabled,
  ).toBe(true)
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.label === 'Clear image cache',
    )?.[0].disabled,
  ).toBe(true)
})

test('cache reclamation awaits image cache and reads disk in original order; Android localized size and web guard', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  await fireEventAsync.press(screen.getByLabelText('Clear image cache'))
  expect(mockClear).toHaveBeenCalledTimes(1)
  const opts = mockMutationOptions.mock.calls.at(-1)?.[0]
  if (!opts) throw Error('Missing mutation')
  expect(mockDiskRead).not.toHaveBeenCalled()
  let finish: (value: boolean) => void = () => {}
  mockClearDiskCache.mockImplementationOnce(
    () =>
      new Promise(resolve => {
        finish = resolve
      }),
  )
  const clearing = opts.mutationFn()
  expect(mockDiskRead).toHaveBeenCalledTimes(1)
  expect(mockPurgeImages).toHaveBeenCalledTimes(1)
  expect(mockPurgeVideos).toHaveBeenCalledTimes(1)
  expect(mockClearDiskCache).toHaveBeenCalledTimes(1)
  expect(mockDiskRead.mock.invocationCallOrder[0]).toBeLessThan(
    mockPurgeImages.mock.invocationCallOrder[0],
  )
  expect(mockPurgeImages.mock.invocationCallOrder[0]).toBeLessThan(
    mockPurgeVideos.mock.invocationCallOrder[0],
  )
  expect(mockPurgeVideos.mock.invocationCallOrder[0]).toBeLessThan(
    mockClearDiskCache.mock.invocationCallOrder[0],
  )
  mockDisk = 100 + 2 * 1024 * 1024
  finish(true)
  const freed = await clearing
  expect(freed).toBe(2 * 1024 * 1024)
  expect(mockDiskRead).toHaveBeenCalledTimes(2)
  opts.onSuccess(freed)
  expect(mockToast).toHaveBeenLastCalledWith(
    'Image cache cleared, freed ' +
      i18n.number(2, {notation: 'compact', style: 'unit', unit: 'megabyte'}),
  )
  await screen.unmountAsync()
  mockNative = 'web'
  mockDev = true
  const web = await renderAsync(
    <Wrapper>
      <AboutSettingsScreen {...aboutProps} />
    </Wrapper>,
  )
  expect(web.queryByLabelText('Clear image cache')).toBeNull()
  expect(web.queryByLabelText('Enable demo mode')).toBeNull()
  expect(web.getByTestId('ota')).toBeTruthy()
  mockMutationOptions.mock.calls.at(-1)?.[0].onSuccess(freed)
  expect(mockToast).toHaveBeenLastCalledWith('Image cache cleared')
  act(() => {
    i18n.activate('de')
  })
  expect(web.queryByText('About')).toBeNull()
})
