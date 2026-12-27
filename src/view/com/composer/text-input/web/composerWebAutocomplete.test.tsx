import {
  type ComponentType,
  createElement as mockCreateElement,
  createRef,
  type ReactNode,
  type RefAttributes,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'
import {
  type SuggestionKeyDownProps,
  type SuggestionProps,
} from '@tiptap/suggestion'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {type AutocompleteRef, createSuggestion} from './ComposerWebAutocomplete'

type Data = Record<PropertyKey, unknown>
type Profile = app.bsky.actor.defs.ProfileViewBasic
type MentionRef = {onKeyDown: (props: SuggestionKeyDownProps) => boolean}
type MentionProps = Data & {
  items: Profile[]
  command: (item: {id: string}) => void
  hide: () => void
  autocompleteRef: React.Ref<AutocompleteRef>
}
type MentionComponent = ComponentType<MentionProps & RefAttributes<MentionRef>>
const mockCalls: string[] = []
const mockElement = {element: true}
const mockRendererInstance = {
  element: mockElement,
  ref: null as MentionRef | null,
  destroy: jest.fn(() => {
    mockCalls.push('renderer.destroy')
  }),
  updateProps: jest.fn((_props: Data) => {
    mockCalls.push('renderer.update')
  }),
}
const mockRenderer = jest.fn(
  (
    _component: MentionComponent,
    _options: {props: MentionProps; editor: unknown},
  ) => mockRendererInstance,
)
const mockPopup = {
  destroy: jest.fn(() => {
    mockCalls.push('popup.destroy')
  }),
  setProps: jest.fn((_props: Data) => {
    mockCalls.push('popup.setProps')
  }),
}
const mockTippy = jest.fn((_selector: string, _options: Data) => [mockPopup])
const mockProfileAvatar = jest.fn((_props: Data) => {})
const mockProfileName = jest.fn((_props: Data) => {})
const mockModeration = {moderation: true}
const mockUseModeration = jest.fn((): Data | null => mockModeration)
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'white'},
    border_contrast_low: {borderColor: 'gray'},
    bg_contrast_25: {backgroundColor: 'silver'},
  },
}
jest.mock('@tiptap/react', () => ({
  ReactRenderer: function (
    component: MentionComponent,
    options: {props: MentionProps; editor: unknown},
  ) {
    return mockRenderer(component, options)
  },
}))
jest.mock('tippy.js', () => ({
  __esModule: true,
  default: (selector: string, options: Data) => mockTippy(selector, options),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseModeration(),
}))
jest.mock('#/alf', () => ({
  atoms: {flex_1: {flex: 1}, flex_row: {flexDirection: 'row'}},
  useTheme: () => mockTheme,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: (props: {children: ReactNode}) =>
    mockCreateElement(MockView, null, props.children),
  Avatar: (props: Data) => {
    mockProfileAvatar(props)
    return mockCreateElement(MockView)
  },
  NameAndHandle: (props: {profile: Profile}) => {
    mockProfileName(props)
    return mockCreateElement(MockText, null, props.profile.handle)
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: {children: ReactNode}) => mockCreateElement(MockText, props),
}))
function profile(index: number): Profile {
  return {
    did: `did:plc:user${index}`,
    handle: `user${index}.test`,
  } as unknown as Profile
}
function keyboard(key: string): SuggestionKeyDownProps {
  return {
    event: {key},
    marker: Symbol(key),
  } as unknown as SuggestionKeyDownProps
}
function suggestionProps(
  items: Profile[],
  clientRect: (() => unknown) | undefined,
  command = jest.fn(),
): SuggestionProps {
  return {
    items,
    command,
    editor: {editor: true},
    clientRect,
  } as unknown as SuggestionProps
}
beforeEach(() => {
  jest.clearAllMocks()
  mockCalls.length = 0
  mockRendererInstance.ref = null
  mockUseModeration.mockReturnValue(mockModeration)
  mockTippy.mockReturnValue([mockPopup])
})

test('limits actual autocomplete queries to eight results and preserves rejection identity', async () => {
  const profiles = Array.from({length: 10}, (_, i) => profile(i))
  const autocomplete = jest.fn(() => Promise.resolve(profiles))
  const options = createSuggestion({autocomplete, autocompleteRef: createRef()})
  const result = await options.items!({query: 'bird'} as Parameters<
    NonNullable<typeof options.items>
  >[0])
  expect(autocomplete).toHaveBeenCalledWith({query: 'bird'})
  expect(result).toEqual(profiles.slice(0, 8))
  expect(result[0]).toBe(profiles[0])
  const reason = {raw: true}
  autocomplete.mockRejectedValueOnce(reason)
  await expect(
    options.items!({query: 'x'} as Parameters<
      NonNullable<typeof options.items>
    >[0]),
  ).rejects.toBe(reason)
})

test('keeps raw renderer props and popup lifecycle, optional rect and forwarding order', () => {
  const ref = createRef<AutocompleteRef>()
  const options = createSuggestion({
    autocomplete: () => Promise.resolve([]),
    autocompleteRef: ref,
  })
  const lifecycle = options.render!()
  const rect = jest.fn(() => null)
  const symbol = Symbol('future')
  const props = {
    ...suggestionProps([profile(0)], rect),
    [symbol]: 42,
    extra: {value: 'raw'},
  }
  expect(lifecycle.onKeyDown!(keyboard('ArrowDown'))).toBe(false)
  lifecycle.onStart!(props)
  const rendererProps = mockRenderer.mock.lastCall![1]
  expect(rendererProps.editor).toBe(props.editor)
  expect(rendererProps.props[symbol]).toBe(42)
  expect(rendererProps.props.extra).toBe(props.extra)
  expect(rendererProps.props.autocompleteRef).toBe(ref)
  expect(mockTippy).toHaveBeenCalledWith(
    'body',
    expect.objectContaining({
      getReferenceClientRect: rect,
      content: mockElement,
      showOnCreate: true,
      interactive: true,
      trigger: 'manual',
      placement: 'bottom-start',
    }),
  )
  const body = {body: true}
  const originalDocument = Object.getOwnPropertyDescriptor(
    globalThis,
    'document',
  )
  try {
    Object.defineProperty(globalThis, 'document', {
      value: {body},
      configurable: true,
    })
    const appendTo = mockTippy.mock.lastCall![1].appendTo as () => unknown
    expect(appendTo()).toBe(body)
  } finally {
    if (originalDocument)
      Object.defineProperty(globalThis, 'document', originalDocument)
    else Reflect.deleteProperty(globalThis, 'document')
  }
  const update = suggestionProps([profile(1)], rect)
  lifecycle.onUpdate!(update)
  expect(mockRendererInstance.updateProps.mock.lastCall?.[0]).toBe(update)
  expect(mockPopup.setProps).toHaveBeenCalledWith({
    getReferenceClientRect: rect,
  })
  const updateWithoutRect = suggestionProps([], undefined)
  lifecycle.onUpdate!(updateWithoutRect)
  expect(mockRendererInstance.updateProps.mock.lastCall?.[0]).toBe(
    updateWithoutRect,
  )
  expect(mockPopup.setProps).toHaveBeenCalledTimes(1)
  const handler = jest.fn((_props: SuggestionKeyDownProps) => true)
  mockRendererInstance.ref = {onKeyDown: handler}
  const arrow = keyboard('ArrowDown')
  expect(lifecycle.onKeyDown!(keyboard('Escape'))).toBe(false)
  expect(handler).not.toHaveBeenCalled()
  expect(lifecycle.onKeyDown!(arrow)).toBe(true)
  expect(handler.mock.lastCall?.[0]).toBe(arrow)
  handler.mockReturnValueOnce(false)
  expect(lifecycle.onKeyDown!(arrow)).toBe(false)
  lifecycle.onExit!(props)
  expect(mockCalls.slice(-2)).toEqual(['popup.destroy', 'renderer.destroy'])
  rendererProps.props.hide()
  expect(mockCalls.slice(-2)).toEqual(['popup.destroy', 'renderer.destroy'])
})

test('starts the renderer without a popup when client rect is absent', () => {
  const lifecycle = createSuggestion({
    autocomplete: () => Promise.resolve([]),
    autocompleteRef: createRef(),
  }).render!()
  const props = suggestionProps([], undefined)
  lifecycle.onStart!(props)
  expect(mockRenderer).toHaveBeenCalledTimes(1)
  expect(mockTippy).not.toHaveBeenCalled()
  lifecycle.onExit!(props)
  expect(mockCalls).toEqual(['renderer.destroy'])
})

async function renderMention(items: Profile[], locale = 'en') {
  const autocompleteRef = createRef<AutocompleteRef>()
  const command = jest.fn()
  const lifecycle = createSuggestion({
    autocomplete: () => Promise.resolve([]),
    autocompleteRef,
  }).render!()
  lifecycle.onStart!(suggestionProps(items, undefined, command))
  const [Component, options] = mockRenderer.mock.lastCall!
  const mentionRef = createRef<MentionRef>()
  const i18n = setupI18n({locale, messages: {en, de}})
  const render = (next: Profile[]) => (
    <I18nProvider i18n={i18n}>
      <Component {...options.props} items={next} ref={mentionRef} />
    </I18nProvider>
  )
  const r = await renderAsync(render(items))
  const key = (name: string) => {
    let handled = false
    act(() => {
      handled = mentionRef.current!.onKeyDown(keyboard(name))
    })
    return handled
  }
  return {
    ...r,
    render,
    key,
    command,
    autocompleteRef,
    translated: i18n._.bind(i18n),
  }
}

test('actual mention list handles wraparound, Enter/Tab, press and updated suggestions', async () => {
  const profiles = [profile(0), profile(1), profile(2)]
  const r = await renderMention(profiles)
  expect(mockProfileAvatar.mock.calls[0][0]).toMatchObject({
    profile: profiles[0],
    moderationOpts: mockModeration,
    disabledPreview: true,
  })
  expect(mockProfileAvatar.mock.calls[0][0].profile).toBe(profiles[0])
  expect(mockProfileName.mock.calls[0][0].profile).toBe(profiles[0])
  expect(r.key('ArrowUp')).toBe(true)
  expect(r.key('Enter')).toBe(true)
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[2].handle})
  expect(r.key('ArrowDown')).toBe(true)
  expect(r.key('Tab')).toBe(true)
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[0].handle})
  expect(r.key('Other')).toBe(false)
  fireEvent(r.getAllByRole('button')[2], 'pointerEnter')
  expect(r.key('Enter')).toBe(true)
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[2].handle})
  fireEvent.press(r.getAllByRole('button')[1])
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[1].handle})
  await r.rerenderAsync(r.render([profiles[2], profiles[1]]))
  expect(r.key('Enter')).toBe(true)
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[2].handle})
  expect(r.autocompleteRef.current?.maybeClose()).toBe(true)
  expect(mockRendererInstance.destroy).toHaveBeenCalledTimes(1)
})

test.each(['en', 'de'])(
  'empty list retains keyboard handling without selecting (%s)',
  async locale => {
    const r = await renderMention([], locale)
    expect(r.queryAllByRole('button')).toHaveLength(0)
    expect(r.key('ArrowDown')).toBe(true)
    expect(r.key('Enter')).toBe(true)
    expect(r.command).not.toHaveBeenCalled()
    const item = profile(0)
    await r.rerenderAsync(r.render([item]))
    expect(r.key('Enter')).toBe(true)
    expect(r.command).toHaveBeenLastCalledWith({id: item.handle})
  },
)

test('moderation absence keeps the imperative close API but renders no profile cards', async () => {
  mockUseModeration.mockReturnValue(null)
  const r = await renderMention([profile(0)])
  expect(r.queryAllByRole('button')).toHaveLength(0)
  expect(mockProfileAvatar).not.toHaveBeenCalled()
  expect(r.autocompleteRef.current?.maybeClose()).toBe(true)
  expect(mockRendererInstance.destroy).toHaveBeenCalledTimes(1)
})

test('keyboard handlers read the live suggestion array length', async () => {
  const profiles = [profile(0)]
  const r = await renderMention(profiles)
  profiles.push(profile(1))
  expect(r.key('ArrowUp')).toBe(true)
  expect(r.key('Enter')).toBe(true)
  expect(r.command).toHaveBeenLastCalledWith({id: profiles[1].handle})
})

test('supports the original React callback autocomplete ref as well as object refs', async () => {
  const callback = jest.fn((_api: AutocompleteRef | null) => {})
  const lifecycle = createSuggestion({
    autocomplete: () => Promise.resolve([]),
    autocompleteRef: callback,
  }).render!()
  lifecycle.onStart!(suggestionProps([], undefined))
  const [Component, options] = mockRenderer.mock.lastCall!
  const i18n = setupI18n({locale: 'en', messages: {en}})
  const r = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Component {...options.props} />
    </I18nProvider>,
  )
  const api = callback.mock.lastCall?.[0]
  expect(api?.maybeClose()).toBe(true)
  expect(mockRendererInstance.destroy).toHaveBeenCalledTimes(1)
  await r.unmountAsync()
  expect(callback.mock.lastCall?.[0]).toBeNull()
})
