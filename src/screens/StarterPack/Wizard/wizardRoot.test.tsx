import {type ComponentProps, type PropsWithChildren} from 'react'
import {Keyboard} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {
  type WizardAction,
  type WizardState,
} from '#/screens/StarterPack/Wizard/StarterPackWizardState'
import {type app} from '#/lexicons'
import {Wizard} from './StarterPackWizard'

const self = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'self.test',
  displayName: 'Self',
} satisfies app.bsky.actor.defs.ProfileViewDetailed
const target = {
  did: 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz',
  handle: 'target.test',
  displayName: 'Target',
} satisfies app.bsky.actor.defs.ProfileViewDetailed
const sample = {
  did: 'did:plc:abcdefghijklmnopqrstuvwa',
  handle: 'sample.test',
  displayName: 'Sample',
} satisfies app.bsky.actor.defs.ProfileViewDetailed
const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const pack: app.bsky.graph.defs.StarterPackView = {
  cid,
  indexedAt,
  uri: `at://${self.did}/app.bsky.graph.starterpack/current`,
  creator: self,
  list: {
    uri: `at://${self.did}/app.bsky.graph.list/list`,
    cid,
    name: 'Current list',
    purpose: 'app.bsky.graph.defs#referencelist',
  },
  record: {name: 'Current', description: 'Original'},
}
const members: app.bsky.graph.defs.ListItemView[] = [
  {
    uri: `at://${self.did}/app.bsky.graph.listitem/1`,
    subject: target,
    subjectOptedOut: true,
  },
  {uri: `at://${self.did}/app.bsky.graph.listitem/2`, subject: sample},
]
const f: app.bsky.feed.defs.GeneratorView = {
  cid,
  indexedAt,
  uri: `at://${self.did}/app.bsky.feed.generator/feed`,
  did: self.did,
  displayName: 'Feed',
  creator: self,
}
const moderationOpts = {} as ModerationOpts

type Result<T> = {data?: T; isLoading: boolean; isError: boolean}
let mockPack: Result<app.bsky.graph.defs.StarterPackView>
let mockMembers: Result<app.bsky.graph.defs.ListItemView[]>
let mockProfile: Result<app.bsky.actor.defs.ProfileViewDetailed>
let mockModeration: ModerationOpts | undefined
let mockState: WizardState
let mockCanGoBack = true
let mockEvents: string[]
const mockDispatch = jest.fn((action: WizardAction) => {
  mockEvents.push(action.type)
})
const mockCreate = jest.fn((_params: object) => {
  mockEvents.push('create')
})
const mockEdit = jest.fn((_params: object) => {
  mockEvents.push('edit')
})
const mockMetric = jest.fn((_name: string, _args: object) => {
  mockEvents.push('metric')
})
const mockPrefetch = jest.fn((_urls: string[]) => {
  mockEvents.push('prefetch')
  return Promise.resolve(true)
})
const mockToast = jest.fn((_message: string, _options: object) => {
  mockEvents.push('toast')
})
const mockError = jest.fn((_message: string, _details: object) => {
  mockEvents.push('error')
})
const mockNavigation = {
  setOptions: jest.fn(),
  goBack: jest.fn(() => {
    mockEvents.push('goBack')
  }),
  replace: jest.fn((_name: string, _params: object) => {
    mockEvents.push('replace')
  }),
  canGoBack: jest.fn(() => mockCanGoBack),
}
const mockControl = {open: jest.fn(), close: jest.fn()}
const mockPackQuery = jest.fn((_args: object) => mockPack)
const mockMembersQuery = jest.fn((_uri?: string) => mockMembers)
const mockProfileQuery = jest.fn((args: {did?: string; staleTime?: number}) =>
  args.staleTime === 0
    ? {data: self, isLoading: false, isError: false}
    : mockProfile,
)
const mockProvider = jest.fn((_props: object) => {})
const mockPlaceholder = jest.fn((_props: object) => {})
const mockProfileStep = jest.fn((_props: {optedOutDids: Set<string>}) => {})
const mockEditDialog = jest.fn((_props: object) => {})
type CreateCallbacks = {
  onSuccess: (data: {uri: string; cid: string}) => void
  onError: (reason: unknown) => void
}
type EditCallbacks = {onSuccess: () => void; onError: (reason: unknown) => void}
let mockCreateCallbacks: CreateCallbacks
let mockEditCallbacks: EditCallbacks
let mockBackPress: (event: {preventDefault: () => void}) => void
const mockEditButton = jest.fn(
  (_props: {label: string; onPress: () => void}) => {},
)

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: self}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (args: Parameters<typeof mockProfileQuery>[0]) =>
    mockProfileQuery(args),
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  useAllListMembersQuery: (uri?: string) => mockMembersQuery(uri),
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  useStarterPackQuery: (args: object) => mockPackQuery(args),
  useCreateStarterPackMutation: (callbacks: CreateCallbacks) => {
    mockCreateCallbacks = callbacks
    return {mutate: mockCreate}
  },
  useEditStarterPackMutation: (callbacks: EditCallbacks) => {
    mockEditCallbacks = callbacks
    return {mutate: mockEdit}
  },
}))
jest.mock('#/screens/StarterPack/Wizard/StarterPackWizardState', () => {
  const Provider = ({children, ...props}: PropsWithChildren) => {
    'use no memo'
    mockProvider(props)
    return children
  }
  return {
    Provider,
    make: Provider,
    useWizardState: () => [mockState, mockDispatch],
  }
})
jest.mock('#/screens/StarterPack/Wizard/StepDetails', () => {
  const StepDetails = () => null
  return {StepDetails, make: StepDetails}
})
jest.mock('#/screens/StarterPack/Wizard/StepProfiles', () => {
  const StepProfiles = (props: {optedOutDids: Set<string>}) => {
    'use no memo'
    mockProfileStep(props)
    return null
  }
  return {StepProfiles, make: StepProfiles}
})
jest.mock('#/screens/StarterPack/Wizard/StepFeeds', () => {
  const StepFeeds = () => null
  return {StepFeeds, make: StepFeeds}
})
jest.mock('#/components/StarterPack/Wizard/WizardEditListDialog', () => {
  const WizardEditListDialog = (props: object) => {
    'use no memo'
    mockEditDialog(props)
    return null
  }
  return {WizardEditListDialog, make: WizardEditListDialog}
})
jest.mock('#/components/Lists', () => {
  const Placeholder = (props: object) => {
    'use no memo'
    mockPlaceholder(props)
    return null
  }
  return {
    ListMaybePlaceholder: Placeholder,
    Placeholder: {make: Placeholder},
    Placeholder$make: Placeholder,
  }
})
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const Outer = ({children}: PropsWithChildren) => {
    'use no memo'
    return <View>{children}</View>
  }
  return {
    Screen: Outer,
    Center: Outer,
    Header: {
      Outer,
      Content: Outer,
      TitleText: ({children}: PropsWithChildren) => {
        'use no memo'
        return <Text>{children}</Text>
      },
      Slot: () => null,
      BackButton: ({
        onPress,
      }: {
        onPress: (event: {preventDefault: () => void}) => void
      }) => {
        'use no memo'
        mockBackPress = onPress
        return null
      },
    },
  }
})
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, opts: object) => mockToast(message, opts),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: object) => mockError(message, details),
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('react-native-keyboard-controller', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    KeyboardAwareScrollView: ({children}: PropsWithChildren) => {
      'use no memo'
      return <View>{children}</View>
    },
  }
})
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({bottom: 7}),
}))
jest.mock('expo-image', () => ({
  Image: {prefetch: (urls: string[]) => mockPrefetch(urls)},
}))
jest.mock('#/env', () => ({IS_NATIVE: true}))
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {pb_lg: {paddingBottom: 16}},
    {
      get(target, key) {
        return key === 'pb_lg' ? target.pb_lg : {[key]: true}
      },
    },
  ),
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: 'white'},
      border_contrast_medium: {borderColor: 'gray'},
      shadow_md: {},
      text_contrast_medium: {color: 'gray'},
    },
  }),
  web: () => undefined,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => {
    'use no memo'
    const {Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return <Text>{children}</Text>
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({UserAvatar: () => null}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const {Pressable, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({
      children,
      label,
      disabled,
      onPress,
    }: PropsWithChildren<{
      label: string
      disabled?: boolean
      onPress: () => void
    }>) => {
      'use no memo'
      if (label === 'Edit') mockEditButton({label, onPress})
      return (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={label}
          accessibilityHint=""
          accessibilityState={{disabled}}
          disabled={disabled}
          onPress={onPress}>
          {children}
        </Pressable>
      )
    },
    ButtonText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <Text>{children}</Text>
    },
    ButtonIcon: () => null,
  }
})

type Params = {
  rkey?: string
  targetDid?: string
  fromDialog?: boolean
  onSuccess?: () => void
}
function show(params: Params = {}) {
  const props: ComponentProps<typeof Wizard> = {
    route: {
      key: 'wizard',
      name: params.rkey ? 'StarterPackEdit' : 'StarterPackWizard',
      params,
    },
    // The screen receives the actual hook's narrow navigation mock in this test.
    navigation: mockNavigation as unknown as ComponentProps<
      typeof Wizard
    >['navigation'],
  }
  return render(
    <I18nProvider i18n={i18n}>
      <Wizard {...props} />
    </I18nProvider>,
  )
}

beforeEach(() => {
  jest.clearAllMocks()
  mockEvents = []
  mockCanGoBack = true
  mockPack = {isLoading: false, isError: false}
  mockMembers = {isLoading: false, isError: false}
  mockProfile = {data: target, isLoading: false, isError: false}
  mockModeration = moderationOpts
  mockState = {
    canNext: true,
    currentStep: 'Details',
    profiles: [target],
    profileLimit: 50,
    feeds: [],
    processing: false,
    transitionDirection: 'Forward',
  }
  i18n.loadAndActivate({locale: 'en', messages})
})

test('route target, loading and unauthorized edit use original query data', () => {
  mockProfile = {isLoading: true, isError: false}
  let ui = show({targetDid: target.did})
  expect(mockProfileQuery).toHaveBeenLastCalledWith({did: target.did})
  expect(mockPlaceholder).toHaveBeenLastCalledWith({
    isLoading: true,
    isError: false,
    errorMessage: 'That Starter Pack could not be found.',
  })
  expect(mockProvider).not.toHaveBeenCalled()
  ui.unmount()

  mockProfile = {data: target, isLoading: false, isError: false}
  mockPack = {
    data: {...pack, creator: target},
    isLoading: false,
    isError: false,
  }
  mockMembers = {data: members, isLoading: false, isError: false}
  ui = show({rkey: 'current'})
  expect(mockPackQuery).toHaveBeenLastCalledWith(
    expect.objectContaining({did: self.did, rkey: 'current'}),
  )
  expect(mockMembersQuery).toHaveBeenLastCalledWith(pack.list?.uri)
  expect(mockPlaceholder).toHaveBeenLastCalledWith({
    isLoading: false,
    isError: true,
    errorMessage: 'That Starter Pack could not be found.',
  })
  expect(mockProvider).not.toHaveBeenCalled()
})

test('details and profiles back, keyboard timing, and dialog callback identity', () => {
  jest.useFakeTimers()
  const keyboardVisible = jest
    .spyOn(Keyboard, 'isVisible')
    .mockReturnValue(true)
  const dismiss = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('dismiss')
  })
  try {
    let ui = show()
    expect(mockNavigation.setOptions).toHaveBeenCalledWith({
      gestureEnabled: false,
    })
    fireEvent.press(ui.getByRole('button', {name: 'Next'}))
    expect(mockEvents).toEqual(['Next'])
    const preventDefault = jest.fn()
    mockBackPress({preventDefault})
    expect(preventDefault).not.toHaveBeenCalled()
    ui.unmount()

    mockEvents = []
    mockState = {
      ...mockState,
      currentStep: 'Profiles',
      profiles: [target, ...Array.from({length: 7}, () => sample)],
    }
    mockPack = {data: pack, isLoading: false, isError: false}
    mockMembers = {data: members, isLoading: false, isError: false}
    ui = show({rkey: 'current'})
    expect(mockProfileStep.mock.lastCall?.[0].optedOutDids).toEqual(
      new Set([target.did]),
    )
    expect(mockEditButton.mock.lastCall?.[0].onPress === mockControl.open).toBe(
      true,
    )
    fireEvent.press(ui.getByRole('button', {name: 'Edit'}))
    expect(mockControl.open).toHaveBeenCalledTimes(1)
    mockBackPress({preventDefault})
    expect(preventDefault).toHaveBeenCalledTimes(1)
    fireEvent.press(ui.getByRole('button', {name: 'Next'}))
    expect(mockEvents).toEqual(['Back', 'dismiss'])
    act(() => jest.advanceTimersByTime(15))
    expect(mockEvents).toEqual(['Back', 'dismiss'])
    act(() => jest.advanceTimersByTime(1))
    expect(mockEvents).toEqual(['Back', 'dismiss', 'Next'])
  } finally {
    keyboardVisible.mockRestore()
    dismiss.mockRestore()
    jest.useRealTimers()
  }
})

test('create, raw inputs, ordered success metric/prefetch/dispatch/navigation and error', () => {
  mockState = {
    ...mockState,
    currentStep: 'Feeds',
    name: '   ',
    description: '  description  ',
    feeds: [f],
  }
  const ui = show({targetDid: target.did})
  fireEvent.press(ui.getByRole('button', {name: 'Finish'}))
  expect(mockEvents).toEqual(['SetProcessing', 'create'])
  const args = mockCreate.mock.lastCall?.[0]
  expect(args).toEqual({
    name: 'Self’s Starter Pack',
    description: 'description',
    profiles: mockState.profiles,
    feeds: mockState.feeds,
  })
  expect((args as {profiles: unknown}).profiles === mockState.profiles).toBe(
    true,
  )
  expect((args as {feeds: unknown}).feeds === mockState.feeds).toBe(true)
  const uri = `at://${self.did}/app.bsky.graph.starterpack/newpack`
  mockEvents = []
  expect(mockCreateCallbacks.onSuccess({uri, cid: 'cid'})).toBeUndefined()
  expect(mockEvents).toEqual(['metric', 'prefetch', 'SetProcessing', 'replace'])
  expect(mockMetric).toHaveBeenCalledWith('starterPack:create', {
    setName: true,
    setDescription: true,
    profilesCount: 1,
    feedsCount: 1,
  })
  expect(mockPrefetch).toHaveBeenCalledWith([
    'https://ogcard.cdn.bsky.app/start/' + self.did + '/newpack',
  ])
  expect(mockNavigation.replace).toHaveBeenCalledWith('StarterPack', {
    name: target.handle,
    rkey: 'newpack',
    new: true,
  })
  const raw = {reason: 'failure'}
  mockEvents = []
  mockCreateCallbacks.onError(raw)
  expect(mockEvents).toEqual(['error', 'SetProcessing', 'toast'])
  expect(mockError.mock.lastCall?.[1]).toEqual({safeMessage: raw})
  expect(mockToast).toHaveBeenCalledWith('Failed to create Starter Pack', {
    type: 'error',
  })
})

test('from-dialog creation and edit preserve callbacks and navigation', () => {
  mockState = {...mockState, currentStep: 'Feeds', name: '  Named  ', feeds: []}
  const onSuccess = jest.fn(() => {
    mockEvents.push('callback')
    return 'ignored'
  })
  let ui = show({fromDialog: true, onSuccess})
  fireEvent.press(ui.getByRole('button', {name: 'Skip'}))
  expect(mockCreate).toHaveBeenCalledWith({
    name: 'Named',
    description: undefined,
    profiles: mockState.profiles,
    feeds: [],
  })
  mockEvents = []
  expect(
    mockCreateCallbacks.onSuccess({
      uri: `at://${self.did}/app.bsky.graph.starterpack/newpack`,
      cid: 'cid',
    }),
  ).toBeUndefined()
  expect(mockEvents).toEqual([
    'metric',
    'prefetch',
    'SetProcessing',
    'goBack',
    'callback',
  ])
  ui.unmount()

  mockPack = {data: pack, isLoading: false, isError: false}
  mockMembers = {data: members, isLoading: false, isError: false}
  mockCanGoBack = false
  mockEvents = []
  ui = show({rkey: 'current'})
  fireEvent.press(ui.getByRole('button', {name: 'Skip'}))
  expect(mockEvents).toEqual(['SetProcessing', 'edit'])
  const args = mockEdit.mock.lastCall?.[0] as {
    currentStarterPack: unknown
    currentListItems: unknown
  }
  expect(args.currentStarterPack === pack).toBe(true)
  expect(args.currentListItems === members).toBe(true)
  mockEditCallbacks.onSuccess()
  expect(mockNavigation.replace).toHaveBeenLastCalledWith('StarterPack', {
    name: self.handle,
    rkey: 'current',
  })
  mockCanGoBack = true
  mockEditCallbacks.onSuccess()
  expect(mockNavigation.goBack).toHaveBeenCalledTimes(2)
  const err = {message: 'offline'}
  mockEditCallbacks.onError(err)
  expect(mockError.mock.lastCall?.[1]).toEqual({safeMessage: err})
  expect(mockToast).toHaveBeenLastCalledWith('Failed to create Starter Pack', {
    type: 'error',
  })
})
