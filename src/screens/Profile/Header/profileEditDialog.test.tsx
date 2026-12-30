import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {EditProfileDialog} from './EditProfileDialog'

type P = Record<string, unknown>
type ButtonProps = PropsWithChildren<{
  label: string
  testID?: string
  onPress: () => void | Promise<void>
  disabled?: boolean
}>
type InputProps = {
  value: string
  onChangeText: (v: string) => void
  testID: string
}
const mockTrace: unknown[][] = []
const mockOuter = jest.fn((_p: P) => {})
const mockInner = jest.fn((_p: P) => {})
const mockPrompt = jest.fn((_p: P) => {})
const mockInput = jest.fn((_p: InputProps) => {})
const mockButton = jest.fn((_p: ButtonProps) => {})
const mockAvatar = jest.fn((_p: P) => {})
const mockBanner = jest.fn((_p: P) => {})
const mockPronouns = jest.fn((_p: P) => {})
const mockLinks = jest.fn((_p: P) => {})
const mockLink = jest.fn((_p: P) => {})
const mockMetric = jest.fn((name: string, p: unknown) =>
  mockTrace.push(['metric', name, p]),
)
const mockAx = {metric: mockMetric}
const mockUpdate = jest.fn((p: unknown) => {
  mockTrace.push(['update', p])
  return Promise.resolve()
})
const mockDelete = jest.fn(() => {
  mockTrace.push(['delete'])
  return Promise.resolve()
})
const mockRefs = [{uri: 'at://did:plc:a/link/new', cid: 'cid'}]
const mockWrite = jest.fn((did: string, next: unknown, old: unknown) => {
  mockTrace.push(['write', did, next, old])
  return Promise.resolve({refs: mockRefs, deleteRemoved: mockDelete})
})
const mockSetCache = jest.fn((...args: unknown[]) =>
  mockTrace.push(['cache', ...args]),
)
const mockLinkMetric = jest.fn((...args: unknown[]) =>
  mockTrace.push(['linkMetric', ...args]),
)
const mockToast = jest.fn((v: string) => mockTrace.push(['toast', v]))
const mockError = jest.fn((m: string, p: unknown) =>
  mockTrace.push(['log', m, p]),
)
const mockClean = jest.fn((v: unknown) =>
  v instanceof Error ? v.message : String(v),
)
let mockUpdateError: unknown = null
let mockLinksEnabled = true
let mockStoredLinks: unknown = [{url: 'https://old.invalid', uri: 'at://old'}]
let mockVerified = true
const mockRootControl = {
  open: jest.fn(),
  close: jest.fn((callback?: () => void) => {
    mockTrace.push(['close'])
    callback?.()
  }),
}
const mockContextControl = {
  ...mockRootControl,
  disableDrag: false,
  setDisableDrag: jest.fn((v: boolean) => {
    mockContextControl.disableDrag = v
    mockTrace.push(['drag', v])
  }),
}
const mockCancelControl = {
  open: jest.fn(() => mockTrace.push(['cancel-open'])),
  close: jest.fn(),
}
const mockPronounsControl = {
  open: jest.fn(() => mockTrace.push(['pronouns-open'])),
  close: jest.fn(),
}
let mockControlCount = 0
const mockTheme = {
  atoms: {
    text: {color: 'text'},
    text_contrast_low: {color: 'low'},
    bg: {backgroundColor: 'bg'},
  },
  palette: {negative_400: 'red', contrast_600: 'gray'},
}
const mockProfile = {
  did: 'did:plc:a',
  displayName: 'Alice',
  description: 'Original bio',
  pronouns: '',
  avatar: 'https://avatar.invalid',
  banner: 'https://banner.invalid',
}

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/constants', () => ({
  MAX_DISPLAY_NAME: 8,
  MAX_DESCRIPTION: 20,
  urls: {
    website: {
      blog: {
        initialVerificationAnnouncement: 'https://bsky.social/verification',
      },
    },
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (v: unknown) => mockClean(v),
}))
jest.mock('#/lib/strings/helpers', () => ({
  isOverMaxGraphemeCount: ({
    text,
    maxCount,
  }: {
    text: string
    maxCount: number
  }) => Array.from(text).length > maxCount,
}))
jest.mock('#/logger', () => ({
  logger: {error: (m: string, p: unknown) => mockError(m, p)},
}))
jest.mock('#/state/queries/profile', () => ({
  useProfileUpdateMutation: () => ({
    mutateAsync: mockUpdate,
    error: mockUpdateError,
    isError: !!mockUpdateError,
  }),
}))
jest.mock('#/components/verification/verificationState', () => ({
  useSimpleVerificationState: () => ({
    isVerified: mockVerified,
    role: 'default',
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const r = mockUseRef<null | typeof mockCancelControl>(null)
    if (!r.current) {
      r.current =
        mockControlCount++ === 0 ? mockCancelControl : mockPronounsControl
    }
    return r.current
  },
  useDialogContext: () => mockContextControl,
  Outer: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockOuter(p)
    return <MockView>{p.children}</MockView>
  },
  ScrollableInner: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockInner(p)
    return (
      <MockView>
        {p.header as React.ReactNode}
        {p.children}
      </MockView>
    )
  },
  Header: ({
    children,
    renderLeft,
    renderRight,
  }: PropsWithChildren<{
    renderLeft: () => React.ReactElement
    renderRight: () => React.ReactElement
  }>) => (
    <MockView>
      {renderLeft()}
      {children}
      {renderRight()}
    </MockView>
  ),
  HeaderText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  Input: (p: InputProps) => {
    'use no memo'
    mockInput(p)
    return <MockText>{p.value}</MockText>
  },
}))
jest.mock('#/components/Prompt', () => ({
  Basic: (p: P) => {
    'use no memo'
    mockPrompt(p)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    'use no memo'
    mockButton(p)
    return <MockView testID={p.testID}>{p.children}</MockView>
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: ({message}: {message: string}) => (
    <MockText>{message}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockLink(p)
    return <MockText>{p.children}</MockText>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Toast', () => ({show: (v: string) => mockToast(v)}))
jest.mock('#/components/icons/SvgIconPencil', () => ({
  Pencil_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusSmall_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  EditableUserAvatar: (p: P) => {
    'use no memo'
    mockAvatar(p)
    return null
  },
}))
jest.mock('#/view/com/util/UserBanner', () => ({
  UserBanner: (p: P) => {
    'use no memo'
    mockBanner(p)
    return null
  },
}))
jest.mock('./PronounsDialog', () => {
  const C = (p: P) => {
    'use no memo'
    mockPronouns(p)
    return null
  }
  return {
    PronounsDialog: C,
    make: C,
    PRONOUN_SUGGESTIONS: [
      {id: 'p1', message: 'she/her'},
      {id: 'p2', message: 'he/him'},
      {id: 'p3', message: 'they/them'},
    ],
  }
})
jest.mock('#/features/profileLinks/components/ProfileLinksEditor', () => {
  const C = (p: P) => {
    'use no memo'
    mockLinks(p)
    return null
  }
  return {make: C, ProfileLinksEditor: C}
})
jest.mock('#/features/profileLinks', () => ({
  ProfileLinksEditor: jest.requireMock<{
    make: (p: P) => React.ReactElement | null
  }>('#/features/profileLinks/components/ProfileLinksEditor').make,
  useCanEditProfileLinks: () => mockLinksEnabled,
  useOwnProfileLinksQuery: () => ({data: mockStoredLinks}),
  useWriteProfileLinks: () => mockWrite,
  useSetOwnProfileLinksCache: () => mockSetCache,
  logProfileLinkChanges: (...args: unknown[]) => mockLinkMetric(...args),
  sameProfileLinks: (a: unknown, b: unknown) => a === b,
}))

jest.mock('#/state/queries/ProfileUpdate', () =>
  jest.requireMock('#/state/queries/profile'),
)
jest.mock('#/features/profileLinks/profileLinksState', () =>
  jest.requireMock('#/features/profileLinks'),
)
jest.mock('#/features/profileLinks/record', () =>
  jest.requireMock('#/features/profileLinks'),
)
jest.mock('#/features/profileLinks/metrics', () =>
  jest.requireMock('#/features/profileLinks'),
)
jest.mock('#/components/Dialog/DialogContext', () =>
  jest.requireMock('#/components/Dialog'),
)

const latest = (f: jest.Mock<void, [P]>) => f.mock.calls.at(-1)![0]
const input = (id: string) =>
  mockInput.mock.calls.map(x => x[0]).findLast(x => x.testID === id)!
const button = (id: string) =>
  mockButton.mock.calls.map(x => x[0]).findLast(x => x.testID === id)!
const wrap = (children: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockControlCount = 0
  mockContextControl.disableDrag = false
  mockVerified = true
  mockUpdateError = null
  mockLinksEnabled = true
  mockStoredLinks = [{url: 'https://old.invalid', uri: 'at://old'}]
  mockUpdate.mockImplementation(p => {
    mockTrace.push(['update', p])
    return Promise.resolve()
  })
  i18n.loadAndActivate({locale: 'en', messages: en})
}

describe.each([['port', EditProfileDialog]] as const)(
  'profile edit %s',
  (_name, Component) => {
    beforeEach(reset)
    test('dirty confirmation, validation, verification disclosure, pronouns and image callbacks', async () => {
      const p = {
        profile: mockProfile,
        control: mockRootControl,
      } as unknown as React.ComponentProps<typeof Component>
      const tree = await renderAsync(wrap(<Component {...p} />))
      expect(button('editProfileSaveBtn').disabled).toBe(true)
      expect(latest(mockOuter).nativeOptions).toEqual({
        preventDismiss: false,
        fullHeight: true,
      })
      expect(mockMetric).toHaveBeenCalledWith('profile:edit:open', {})
      expect(mockMetric).toHaveBeenCalledWith('profile:links:editorOpen', {
        linkCount: 1,
      })
      await act(async () => {
        input('editProfileDisplayNameInput').onChangeText('New Name Too Long')
        await Promise.resolve()
      })
      expect(button('editProfileSaveBtn').disabled).toBe(true)
      expect(
        tree.getByText(
          'Name is too long. The maximum number of characters is 8.',
        ),
      ).toBeTruthy()
      expect(tree.getByText('Learn more.')).toBeTruthy()
      expect(latest(mockLink)).toMatchObject({
        label: 'Learn more',
        to: 'https://bsky.social/verification',
      })
      expect(latest(mockOuter).nativeOptions).toEqual({
        preventDismiss: true,
        fullHeight: true,
      })
      await button('editProfileCancelBtn').onPress()
      ;((latest(mockOuter).webOptions as P).onBackgroundPress as () => void)()
      expect(mockCancelControl.open).toHaveBeenCalledTimes(2)
      expect(mockRootControl.close).not.toHaveBeenCalled()
      await act(async () => {
        input('editProfileDisplayNameInput').onChangeText('Alice')
        ;(latest(mockPronouns).onSave as (v: string) => void)('they/them')
        await Promise.resolve()
      })
      expect(button('editProfilePronounsBtn')).toMatchObject({
        label: 'Edit pronouns: they/them',
      })
      await button('editProfilePronounsBtn').onPress()
      expect(mockPronounsControl.open).toHaveBeenCalled()
      expect(button('editProfileSaveBtn').disabled).toBe(false)
      await act(async () => {
        ;(latest(mockAvatar).onSelectNewAvatar as (v: unknown) => void)(null)
        const bad = {
          get path() {
            throw Error('image failed')
          },
        }
        ;(latest(mockBanner).onSelectNewBanner as (v: unknown) => void)(bad)
        await Promise.resolve()
      })
      expect(latest(mockAvatar).avatar).toBeNull()
      expect(tree.getByText('image failed')).toBeTruthy()
      const drag = latest(mockLinks).onDragStateChange as (x: boolean) => void
      await act(async () => {
        drag(true)
        await Promise.resolve()
      })
      expect(latest(mockInner).scrollEnabled).toBe(false)
      await act(async () => {
        drag(false)
        await Promise.resolve()
      })
      expect(latest(mockInner).scrollEnabled).toBe(true)
      expect(mockContextControl.setDisableDrag.mock.calls).toEqual([
        [true],
        [false],
      ])
      await act(async () => {
        i18n.loadAndActivate({locale: 'de', messages: de})
        await Promise.resolve()
      })
      expect(button('editProfileCancelBtn').label).not.toBe('Cancel')
      await tree.unmountAsync()
    })
    test('absent media preserves undefined versus explicit removal and unloaded links are not written', async () => {
      mockStoredLinks = undefined
      const profile = {
        did: mockProfile.did,
        displayName: 'Alice',
        description: 'Bio',
      }
      const p = {
        profile,
        control: mockRootControl,
      } as unknown as React.ComponentProps<typeof Component>
      const tree = await renderAsync(wrap(<Component {...p} />))
      expect(latest(mockAvatar).avatar).toBeUndefined()
      expect(latest(mockBanner).banner).toBeUndefined()
      expect(mockLinks).not.toHaveBeenCalled()
      expect(button('editProfileSaveBtn').disabled).toBe(true)
      await act(async () => {
        ;(latest(mockAvatar).onSelectNewAvatar as (v: unknown) => void)(
          undefined,
        )
        await Promise.resolve()
      })
      expect(mockClean).toHaveBeenLastCalledWith(expect.any(TypeError))
      expect(latest(mockAvatar).avatar).toBeUndefined()
      expect(button('editProfileSaveBtn').disabled).toBe(true)
      await act(async () => {
        ;(latest(mockBanner).onSelectNewBanner as (v: unknown) => void)(
          undefined,
        )
        await Promise.resolve()
      })
      expect(latest(mockBanner).banner).toBeNull()
      expect(button('editProfileSaveBtn').disabled).toBe(false)
      await act(async () => {
        await button('editProfileSaveBtn').onPress()
      })
      expect(mockWrite).not.toHaveBeenCalled()
      expect(mockUpdate).toHaveBeenCalledWith({
        profile,
        updates: {displayName: 'Alice', description: 'Bio'},
        newUserAvatar: undefined,
        newUserBanner: null,
      })
      await tree.unmountAsync()
    })
    test('save transaction preserves order, trims input, locks reentry, retries raw rejected error', async () => {
      const onUpdate = jest.fn(() => mockTrace.push(['onUpdate']))
      const p = {
        profile: mockProfile,
        control: mockRootControl,
        onUpdate,
      } as unknown as React.ComponentProps<typeof Component>
      const tree = await renderAsync(wrap(<Component {...p} />))
      const next = [{url: 'https://new.invalid'}]
      await act(async () => {
        input('editProfileDisplayNameInput').onChangeText('Bob  ')
        input('editProfileDescriptionInput').onChangeText('Bio  ')
        ;(latest(mockLinks).onChange as (v: unknown) => void)(next)
        await Promise.resolve()
      })
      const rejection = {toString: jest.fn(() => 'raw rejected')}
      mockUpdate.mockImplementationOnce(async p => {
        mockTrace.push(['update', p])
        await Promise.resolve()
        // oxlint-disable-next-line typescript/only-throw-error -- Deliberate raw JavaScript rejection identity control.
        throw rejection
      })
      await act(async () => {
        await button('editProfileSaveBtn').onPress()
      })
      expect(mockError).toHaveBeenCalledWith('Failed to update user profile', {
        message: 'raw rejected',
      })
      expect(rejection.toString).toHaveBeenCalledTimes(1)
      expect(button('editProfileSaveBtn').disabled).toBe(false)
      expect(mockRootControl.close).not.toHaveBeenCalled()
      mockTrace.length = 0
      mockWrite.mockClear()
      mockUpdate.mockClear()
      await act(async () => {
        const save = button('editProfileSaveBtn').onPress
        const first = save()
        await save()
        await first
      })
      expect(mockWrite).toHaveBeenCalledTimes(1)
      expect(mockUpdate).toHaveBeenCalledTimes(1)
      expect(mockWrite).toHaveBeenCalledWith(
        mockProfile.did,
        next,
        mockStoredLinks,
      )
      expect(mockUpdate).toHaveBeenCalledWith({
        profile: mockProfile,
        updates: {displayName: 'Bob', description: 'Bio', links: mockRefs},
        newUserAvatar: undefined,
        newUserBanner: undefined,
      })
      expect(mockTrace.map(x => x[0])).toEqual([
        'write',
        'update',
        'linkMetric',
        'cache',
        'delete',
        'close',
        'onUpdate',
        'toast',
      ])
      expect(button('editProfileSaveBtn').disabled).toBe(true)
      await tree.unmountAsync()
    })
  },
)
