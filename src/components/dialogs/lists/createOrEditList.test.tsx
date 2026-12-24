import {type PropsWithChildren, type ReactElement, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {CreateOrEditListDialog} from './CreateOrEditListDialog'

type Props = Parameters<typeof CreateOrEditListDialog>[0]
type P = Record<string, unknown>
type ButtonProps = PropsWithChildren<{
  testID: string
  label: string
  onPress: () => void | Promise<void>
  disabled?: boolean
}>
type InputProps = {
  testID: string
  value: string
  onChangeText: (s: string) => void
  placeholder: string
}
type Img = {path: string; width: number; height: number; mime: string}
type AvatarProps = {
  avatar?: string | null
  size: number
  type: string
  onSelectNewAvatar: (img: Img | null) => void
}
type Mutation = {
  purpose?: string
  uri?: string
  name: string
  description: string
  descriptionFacets?: {
    features: {$type: string; did?: string; uri?: string}[]
  }[]
  avatar?: Img | null
}
const mockTrace: unknown[][] = []
const mockOuter = jest.fn((_p: P) => {})
const mockInner = jest.fn((_p: P) => {})
const mockPrompt = jest.fn(
  (_p: {
    control: unknown
    title: string
    description: string
    onConfirm: () => void
    confirmButtonCta: string
    confirmButtonColor: string
  }) => {},
)
const mockButton = jest.fn((_p: ButtonProps) => {})
const mockInput = jest.fn((_p: InputProps) => {})
const mockAvatar = jest.fn((_p: AvatarProps) => {})
const mockField = jest.fn((_p: {isInvalid: boolean}) => {})
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockClean = jest.fn((v: unknown) =>
  v instanceof Error ? v.message : String(v),
)
const mockOnSave = jest.fn((uri: string) => mockTrace.push(['onSave', uri]))
const mockControl = {
  close: () => mockTrace.push(['root-close']),
  open: jest.fn(),
}
const mockCancel = {
  open: () => mockTrace.push(['cancel-open']),
  close: jest.fn(),
}
let mockCloseCallback: (() => void) | undefined
const mockContext = {
  close: (callback?: () => void) => {
    mockTrace.push(['context-close'])
    mockCloseCallback = callback
  },
}
const mockCreate = jest.fn(
  (p: Mutation): Promise<{uri: string; cid: string}> => {
    mockTrace.push(['create', p])
    return Promise.resolve({uri: 'at://new/list', cid: 'cid'})
  },
)
const mockUpdate = jest.fn(
  (p: Mutation): Promise<{uri: string; cid: string}> => {
    mockTrace.push(['update', p])
    return Promise.resolve({uri: 'at://updated/list', cid: 'cid'})
  },
)
const mockResolve = jest.fn((_method: unknown, p: {handle: string}) => {
  mockTrace.push(['resolve', p.handle])
  return Promise.resolve({did: 'did:plc:alice'})
})
const mockClient = {call: mockResolve}
const mockTheme = {
  atoms: {text_contrast_low: {color: 'gray'}},
  palette: {negative_400: 'red'},
}
let mockWeb = false
let mockCreateError: unknown = null
let mockUpdateError: unknown = null
let mockCreating = false
let mockUpdating = false

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (s: unknown) => (mockWeb ? s : undefined),
}))
jest.mock('#/state/session', () => ({useAppviewClient: () => mockClient}))
jest.mock('#/state/queries/listQueries', () => ({
  useListCreateMutation: () => ({
    mutateAsync: mockCreate,
    isPending: mockCreating,
    error: mockCreateError,
    isError: !!mockCreateError,
  }),
  useListMetadataMutation: () => ({
    mutateAsync: mockUpdate,
    isPending: mockUpdating,
    error: mockUpdateError,
    isError: !!mockUpdateError,
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (v: unknown) => mockClean(v),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockCancel,
  useDialogContext: () => mockContext,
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
        {p.header as ReactNode}
        {p.children}
      </MockView>
    )
  },
  Header: (p: {
    children: ReactNode
    renderLeft: () => ReactElement
    renderRight: () => ReactElement
  }) => (
    <MockView>
      {p.renderLeft()}
      {p.children}
      {p.renderRight()}
    </MockView>
  ),
  HeaderText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
  Input: (p: InputProps) => {
    'use no memo'
    mockInput(p)
    return <MockText>{p.value}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    'use no memo'
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonIcon: () => <MockText>loading</MockText>,
  ButtonText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: (p: PropsWithChildren<{isInvalid: boolean}>) => {
    'use no memo'
    mockField(p)
    return <MockView>{p.children}</MockView>
  },
  LabelText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/Prompt', () => ({
  Basic: (p: Parameters<typeof mockPrompt>[0]) => {
    'use no memo'
    mockPrompt(p)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: {message: string}) => <MockText>{p.message}</MockText>,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  EditableUserAvatar: (p: AvatarProps) => {
    'use no memo'
    mockAvatar(p)
    return <MockText>avatar</MockText>
  },
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))

const mockProps = {control: mockControl, onSave: mockOnSave} as unknown as Props
const mockList = {
  uri: 'at://did:plc:owner/list/old',
  name: 'Original',
  description: 'Original description',
  avatar: 'original-avatar',
  purpose: 'app.bsky.graph.defs#modlist',
} as unknown as NonNullable<Props['list']>
const element = (props = mockProps) => (
  <I18nProvider i18n={i18n}>
    <CreateOrEditListDialog {...props} />
  </I18nProvider>
)
const save = () =>
  mockButton.mock.calls.findLast(([p]) => p.testID === 'editProfileSaveBtn')![0]
const cancel = () =>
  mockButton.mock.calls.findLast(
    ([p]) => p.testID === 'editProfileCancelBtn',
  )![0]
const input = (testID: string) =>
  mockInput.mock.calls.findLast(([p]) => p.testID === testID)![0]
const name = () => input('editListNameInput')
const description = () => input('editListDescriptionInput')
const change = async (p: InputProps, value: string) => {
  await act(async () => {
    p.onChangeText(value)
    await Promise.resolve()
  })
}

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockCloseCallback = undefined
  mockWeb = false
  mockCreating = false
  mockUpdating = false
  mockCreateError = null
  mockUpdateError = null
  mockCreate.mockImplementation(p => {
    mockTrace.push(['create', p])
    return Promise.resolve({uri: 'at://new/list', cid: 'cid'})
  })
  mockUpdate.mockImplementation(p => {
    mockTrace.push(['update', p])
    return Promise.resolve({uri: 'at://updated/list', cid: 'cid'})
  })
  i18n.load({en, de})
  i18n.activate('en')
})

test('clean creation, dirty cancellation and submit validation', async () => {
  const rendered = await renderAsync(element())
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    control: mockControl,
    nativeOptions: {preventDismiss: false, fullHeight: true},
    testID: 'createOrEditListDialog',
  })
  expect(mockInner.mock.lastCall?.[0].label).toBe('Create user list')
  expect(name().placeholder).toBe('e.g. Great Posters')
  expect(description().placeholder).toBe('e.g. The posters who never miss.')
  expect(save().disabled).toBe(true)
  void cancel().onPress()
  expect(mockTrace).toEqual([['root-close']])
  await change(name(), 'New List')
  expect(save().disabled).toBe(false)
  expect(mockOuter.mock.lastCall?.[0].nativeOptions).toMatchObject({
    preventDismiss: true,
  })
  void cancel().onPress()
  expect(mockTrace.at(-1)).toEqual(['cancel-open'])
  expect(mockPrompt.mock.lastCall?.[0]).toMatchObject({
    control: mockCancel,
    title: 'Discard changes?',
    confirmButtonCta: 'Discard',
    confirmButtonColor: 'negative',
  })
  mockPrompt.mock.lastCall?.[0].onConfirm()
  expect(mockTrace.at(-1)).toEqual(['root-close'])
  await change(description(), 'text')
  await change(name(), '')
  await act(async () => {
    await save().onPress()
  })
  expect(rendered.getByText('List must have a name.')).toBeTruthy()
  expect(mockCreate).not.toHaveBeenCalled()
  await change(name(), 'Okay')
  expect(rendered.queryByText('List must have a name.')).toBeNull()
  await rendered.unmountAsync()
})

test('prefilled create with actual richtext resolution, image identity, exact transaction and close callback', async () => {
  const rendered = await renderAsync(
    element({
      ...mockProps,
      initialValues: {
        name: 'Starter',
        description:
          'Hi @alice.test https://example.com/a/long/path?query=verylong   ',
        avatar: 'initial-avatar',
      },
    }),
  )
  expect(mockOuter.mock.lastCall?.[0].nativeOptions).toMatchObject({
    preventDismiss: true,
  })
  expect(save().disabled).toBe(false)
  expect(mockAvatar.mock.lastCall?.[0].avatar).toBe('initial-avatar')
  const img = {
    path: 'file:///new.jpg',
    mime: 'image/jpeg',
    height: 100,
    width: 120,
  }
  await act(async () => {
    mockAvatar.mock.lastCall?.[0].onSelectNewAvatar(img)
    await Promise.resolve()
  })
  expect(mockAvatar.mock.lastCall?.[0].avatar).toBe(img.path)
  await act(async () => {
    await save().onPress()
  })
  expect(mockResolve).toHaveBeenCalledTimes(1)
  expect(mockResolve.mock.lastCall?.[1]).toEqual({handle: 'alice.test'})
  const result = mockCreate.mock.lastCall![0]
  expect(result).toMatchObject({
    purpose: 'app.bsky.graph.defs#curatelist',
    name: 'Starter',
  })
  expect(result.avatar).toBe(img)
  expect(result.description.endsWith(' ')).toBe(false)
  expect(result.description).toContain('Hi @alice.test')
  expect(result.descriptionFacets?.flatMap(f => f.features)).toEqual(
    expect.arrayContaining([
      expect.objectContaining({
        $type: 'app.bsky.richtext.facet#mention',
        did: 'did:plc:alice',
      }),
      expect.objectContaining({
        $type: 'app.bsky.richtext.facet#link',
        uri: 'https://example.com/a/long/path?query=verylong',
      }),
    ]),
  )
  expect(mockTrace.map(e => e[0])).toEqual([
    'resolve',
    'create',
    'toast',
    'context-close',
  ])
  expect(mockTrace.at(-2)).toEqual(['toast', 'User list created'])
  expect(mockOnSave).not.toHaveBeenCalled()
  mockCloseCallback?.()
  expect(mockOnSave).toHaveBeenLastCalledWith('at://new/list')
  await rendered.unmountAsync()
})

test('editing prefers actual purpose, preserves unchanged/cleared avatar and raw save error', async () => {
  const rendered = await renderAsync(
    element({
      ...mockProps,
      list: mockList,
      purpose: 'app.bsky.graph.defs#curatelist',
    }),
  )
  expect(mockInner.mock.lastCall?.[0].label).toBe('Edit moderation list')
  expect(name().value).toBe('Original')
  expect(description().value).toBe('Original description')
  expect(name().placeholder).toBe('e.g. Spammers')
  expect(save().disabled).toBe(true)
  await change(name(), 'Edited')
  await act(async () => {
    await save().onPress()
  })
  expect(mockUpdate.mock.lastCall?.[0]).toMatchObject({
    uri: mockList.uri,
    name: 'Edited',
    description: 'Original description',
    avatar: undefined,
  })
  expect(mockTrace.at(-2)).toEqual(['toast', 'Moderation list updated'])
  mockCloseCallback?.()
  expect(mockOnSave).toHaveBeenLastCalledWith(mockList.uri)
  mockTrace.length = 0
  await act(async () => {
    mockAvatar.mock.lastCall?.[0].onSelectNewAvatar(null)
    await Promise.resolve()
  })
  expect(mockAvatar.mock.lastCall?.[0].avatar).toBeNull()
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- The original converts arbitrary JS throws with String(e).
  mockUpdate.mockRejectedValueOnce(Symbol('raw list error'))
  await act(async () => {
    await save().onPress()
  })
  expect(mockUpdate.mock.lastCall?.[0].avatar).toBeNull()
  expect(mockTrace).toEqual([
    ['log', 'Failed to create/edit list', {message: 'Symbol(raw list error)'}],
  ])
  await rendered.unmountAsync()
})

test('name and description grapheme limits, translated plural text, pending and error rendering', async () => {
  mockCreating = true
  mockCreateError = new Error('create failure')
  mockUpdateError = new Error('update failure')
  const rendered = await renderAsync(
    element({...mockProps, initialValues: {name: 'X'}}),
  )
  expect(save().disabled).toBe(true)
  expect(rendered.getByText('loading')).toBeTruthy()
  expect(rendered.getByText('create failure')).toBeTruthy()
  expect(rendered.getByText('update failure')).toBeTruthy()
  mockCreating = false
  await change(name(), '👩‍💻'.repeat(64))
  expect(save().disabled).toBe(false)
  await change(name(), '👩‍💻'.repeat(65))
  expect(save().disabled).toBe(true)
  expect(
    rendered.getByText(
      'List name is too long. The maximum number of characters is 64.',
    ),
  ).toBeTruthy()
  await change(name(), 'valid')
  await change(description(), 'a'.repeat(301))
  expect(save().disabled).toBe(true)
  expect(
    rendered.getByText(
      'List description is too long. The maximum number of characters is 300.',
    ),
  ).toBeTruthy()
  await act(async () => {
    i18n.activate('de')
    await Promise.resolve()
  })
  expect(
    rendered.queryByText(
      'List description is too long. The maximum number of characters is 300.',
    ),
  ).toBeNull()
  await change(description(), 'a'.repeat(300))
  expect(save().disabled).toBe(false)
  await rendered.unmountAsync()
})

test('original nullish vs empty initial description and raw avatar getter failure', async () => {
  const list = {...mockList, name: '', description: ''} as NonNullable<
    Props['list']
  >
  const rendered = await renderAsync(
    element({
      ...mockProps,
      list,
      initialValues: {name: 'Fallback', description: 'fallback description'},
    }),
  )
  expect(name().value).toBe('Fallback')
  expect(description().value).toBe('')
  expect(save().disabled).toBe(false)
  const raw = {toString: () => 'raw avatar failure'}
  const img = {
    get path(): string {
      // oxlint-disable-next-line typescript/only-throw-error -- Preserve the exact raw getter rejection passed to cleanError.
      throw raw
    },
    width: 5,
    height: 6,
    mime: 'image/jpeg',
  }
  await act(async () => {
    mockAvatar.mock.lastCall?.[0].onSelectNewAvatar(img)
    await Promise.resolve()
  })
  expect(mockClean.mock.lastCall?.[0]).toBe(raw)
  expect(rendered.getByText('raw avatar failure')).toBeTruthy()
  await rendered.unmountAsync()
})

test('web beforeunload registration is dirty-gated, prevents default, and aborts on clean/unmount', async () => {
  mockWeb = true
  const mockRegister = jest.fn(
    (
      _type: string,
      _listener: (event: {preventDefault: () => void}) => void,
      _opts: {signal: AbortSignal},
    ) => {},
  )
  const windowDescriptor = Object.getOwnPropertyDescriptor(globalThis, 'window')
  const currentWindow = globalThis.window as unknown as object | undefined
  const listenerDescriptor =
    currentWindow instanceof Object
      ? Object.getOwnPropertyDescriptor(currentWindow, 'addEventListener')
      : undefined
  if (currentWindow instanceof Object) {
    Object.defineProperty(currentWindow, 'addEventListener', {
      value: mockRegister,
      configurable: true,
    })
  } else {
    Object.defineProperty(globalThis, 'window', {
      value: {addEventListener: mockRegister},
      configurable: true,
    })
  }
  try {
    const rendered = await renderAsync(element())
    expect(mockRegister).not.toHaveBeenCalled()
    await change(name(), 'draft')
    const registration = mockRegister.mock.lastCall!
    expect(registration[0]).toBe('beforeunload')
    expect(registration[2].signal.aborted).toBe(false)
    const preventDefault = jest.fn()
    registration[1]({preventDefault})
    expect(preventDefault).toHaveBeenCalledTimes(1)
    await change(name(), '')
    expect(registration[2].signal.aborted).toBe(true)
    await change(name(), 'new draft')
    const next = mockRegister.mock.lastCall!
    expect(next[2].signal).not.toBe(registration[2].signal)
    await rendered.unmountAsync()
    expect(next[2].signal.aborted).toBe(true)
  } finally {
    if (currentWindow instanceof Object) {
      if (listenerDescriptor)
        Object.defineProperty(
          currentWindow,
          'addEventListener',
          listenerDescriptor,
        )
      else Reflect.deleteProperty(currentWindow, 'addEventListener')
    } else if (windowDescriptor) {
      Object.defineProperty(globalThis, 'window', windowDescriptor)
    } else {
      Reflect.deleteProperty(globalThis, 'window')
    }
  }
})

test('preserves a prefilled raw null avatar without treating it as an avatar deletion', async () => {
  const rendered = await renderAsync(
    element({
      ...mockProps,
      initialValues: {
        name: 'Prefilled',
        avatar: null,
      } as unknown as Props['initialValues'],
    }),
  )
  expect(mockAvatar.mock.lastCall?.[0].avatar).toBeNull()
  await act(async () => {
    await save().onPress()
  })
  expect(mockCreate.mock.lastCall?.[0].avatar).toBeUndefined()
  await rendered.unmountAsync()
})
