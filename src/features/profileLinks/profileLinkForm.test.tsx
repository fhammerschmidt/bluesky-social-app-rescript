import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {LinkFormDialog} from './components/LinkFormDialog'
import {type ProfileLink} from './profileLinkTypes'

type Deferred = ReturnType<typeof Promise.withResolvers<unknown>>
const mockRequests: {kind: string; url?: string; deferred: Deferred}[] = []
const mockTrace: unknown[][] = []
function mockRequest(kind: string, url?: string) {
  const deferred = Promise.withResolvers<unknown>()
  mockRequests.push({kind, url, deferred})
  mockTrace.push([kind, url])
  return deferred.promise
}
const mockMeta = jest.fn((url: string, _timeout: number) =>
  mockRequest('meta', url),
)
const mockIcon = jest.fn((url: string) => mockRequest('icon', url))
const mockSafe = jest.fn((url: string) => mockRequest('safe', url))
const mockDismiss = jest.fn(() => mockRequest('keyboard'))
const mockMetric = jest.fn((name: string, props: unknown) =>
  mockTrace.push(['metric', name, props]),
)
const mockSuffix = jest.fn((_label: string) => {})
const mockInputs = jest.fn((_props: Record<string, unknown>) => {})
const mockButtons = jest.fn((_props: Record<string, unknown>) => {})
const mockInline = jest.fn((_props: Record<string, unknown>) => {})
const mockOuter = jest.fn((_props: Record<string, unknown>) => {})
let mockClosed: (() => void) | undefined
const mockControl = {
  close: (cb?: () => void) => {
    mockTrace.push(['close'])
    mockClosed = cb
  },
}
const mockSites = {open: () => mockTrace.push(['sites-open'])}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  tokens: {space: {xl: 20, _2xl: 24}},
  useTheme: () => ({
    atoms: {
      text_contrast_high: {color: '#333'},
      text_contrast_low: {color: '#999'},
    },
    palette: {negative_500: '#b00'},
  }),
  web: (style: unknown) => style,
}))
jest.mock('#/env', () => ({IS_LIQUID_GLASS: false}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/link-meta/linkMeta', () => ({
  getLinkMeta: (url: string, timeout: number) => mockMeta(url, timeout),
}))
jest.mock('#/features/profileLinks/profileLinksState', () => ({
  useUploadLinkIcon: () => mockIcon,
}))
jest.mock('./safelink', () => ({checkSafelink: (url: string) => mockSafe(url)}))
jest.mock('./palette', () => ({
  useSupportPalette: () => ({bg: '#060', bgHover: '#070', tintText: '#050'}),
}))
jest.mock('react-native-keyboard-controller', () => ({
  KeyboardController: {dismiss: () => mockDismiss()},
}))
jest.mock('#/components/icons/SvgIconTimesLarge', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Icon: () => null,
  SuffixText: ({children, label}: PropsWithChildren<{label: string}>) => {
    mockSuffix(label)
    return <MockText>{children}</MockText>
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  useDialogControl: () => mockSites,
  Outer: ({children, ...props}: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
  Handle: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Input: (props: Record<string, unknown>) => {
    'use no memo'
    mockInputs(props)
    return (
      <MockText>{typeof props.value === 'string' ? props.value : ''}</MockText>
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: PropsWithChildren<{
    label: string
    testID?: string
    onPress: () => void
    disabled?: boolean
  }>) => {
    'use no memo'
    mockButtons(props)
    return (
      <MockPressable
        disabled={props.disabled}
        testID={props.testID}
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  createStaticClick: (onPress: () => void) => ({to: '', onPress}),
  InlineLinkText: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockInline(props)
    return <MockText>{children}</MockText>
  },
}))
jest.mock('./components/ProviderLogo', () => {
  const Logo = () => null
  return {ProviderLogo: Logo, make: Logo}
})
jest.mock('./components/SupportedSitesDialog', () => {
  const Sites = () => null
  return {SupportedSitesDialog: Sites, make: Sites}
})
function reset(locale: 'en' | 'de') {
  jest.clearAllMocks()
  mockRequests.length = 0
  mockTrace.length = 0
  mockClosed = undefined
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
const input = (id: string) =>
  mockInputs.mock.calls
    .map(([p]) => p)
    .filter(p => p.testID === id)
    .at(-1)!
const urlInput = () => input('profileLinkUrlInput')
const titleInput = () => input('profileLinkTitleInput')
const save = () =>
  mockButtons.mock.calls
    .map(([p]) => p)
    .filter(p => p.testID === 'profileLinkSaveBtn')
    .at(-1)!
const change = (id: string, value: string) =>
  act(() => (input(id).onChangeText as (v: string) => void)(value))
const pressSave = () => act(() => (save().onPress as () => void)())
async function settle(index: number, value: unknown) {
  await act(async () => {
    mockRequests[index].deferred.resolve(value)
    await mockRequests[index].deferred.promise
  })
}
const normalUrl = 'https://example.test/a'
const otherUrl = 'https://example.test/b'
const oldIcon = {
  ref: {$link: 'old'},
  mimeType: 'image/png',
  size: 1,
} as unknown as NonNullable<ProfileLink['icon']>
const newIcon = {
  ref: {$link: 'new'},
  mimeType: 'image/png',
  size: 2,
} as unknown as NonNullable<ProfileLink['icon']>
async function cases(C: typeof LinkFormDialog, locale: 'en' | 'de') {
  const onSave = jest.fn((_link: ProfileLink) => {})
  const onRemove = jest.fn()
  const control = mockControl as unknown as Parameters<typeof C>[0]['control']
  const wrap = (
    link: ProfileLink | null = null,
    existingUrls: string[] = [],
    remove = false,
  ): ReactNode => (
    <I18nProvider i18n={i18n}>
      <C
        control={control}
        link={link}
        existingUrls={existingUrls}
        onSave={onSave}
        onRemove={remove ? onRemove : undefined}
      />
    </I18nProvider>
  )
  reset(locale)
  const tree = await renderAsync(wrap() as React.ReactElement)
  expect(save().disabled).toBe(true)
  expect(mockOuter.mock.lastCall?.[0]).toEqual({
    control,
    webOptions: {alignCenter: true},
    nativeOptions: {preventExpansion: true},
  })
  change('profileLinkUrlInput', 'http://example.test/a')
  expect(save().disabled).toBe(true)
  expect(mockRequests).toHaveLength(0)
  change('profileLinkUrlInput', normalUrl)
  expect(mockMeta).toHaveBeenLastCalledWith(normalUrl, 8000)
  change('profileLinkUrlInput', otherUrl)
  await settle(0, {title: 'stale'})
  expect(titleInput().value).toBe('')
  await settle(1, {view: {external: {title: 'A very useful portfolio | Site'}}})
  expect(titleInput().value).toBe('A very useful portfolio')
  expect(mockSuffix).toHaveBeenLastCalledWith(
    locale === 'en' ? '23 out of 30 characters' : '23 von 30 Zeichen',
  )
  change('profileLinkTitleInput', ' Custom title ')
  change('profileLinkUrlInput', normalUrl)
  await settle(2, {title: 'Ignored automatic title'})
  expect(titleInput().value).toBe(' Custom title ')
  pressSave()
  // Already-reachable destination: no new metadata check; icon and safelink start together.
  expect(mockRequests.map(r => r.kind)).toEqual([
    'meta',
    'meta',
    'meta',
    'icon',
    'safe',
  ])
  expect(save().disabled).toBe(true)
  await settle(3, {icon: newIcon, previewUrl: 'data:image/png;base64,abc'})
  expect(mockClosed).toBeUndefined()
  await settle(4, 'block')
  expect(mockMetric).toHaveBeenLastCalledWith('profile:links:rejected', {
    reason: 'safelink',
  })
  expect(onSave).not.toHaveBeenCalled()
  expect(mockClosed).toBeUndefined()
  pressSave()
  expect(mockRequests.slice(5).map(r => r.kind)).toEqual([
    'meta',
    'icon',
    'safe',
  ])
  await settle(6, {icon: newIcon, previewUrl: 'ignored'})
  await settle(7, 'warn')
  await settle(5, {error: 'offline'})
  expect(mockClosed).toBeUndefined()
  const warningLabel = save().label
  expect(warningLabel).toBe(
    locale === 'en' ? 'Save anyway' : 'Trotzdem speichern',
  )
  pressSave()
  expect(mockRequests.slice(8).map(r => r.kind)).toEqual(['icon', 'safe'])
  await settle(9, 'whitelist')
  expect(mockClosed).toBeUndefined()
  await settle(8, {icon: newIcon, previewUrl: 'preview'})
  expect(onSave).not.toHaveBeenCalled()
  act(() => mockClosed?.())
  expect(onSave.mock.lastCall?.[0]).toEqual({
    url: normalUrl,
    title: 'Custom title',
    icon: newIcon,
    iconUrl: 'preview',
  })
  expect(onSave.mock.lastCall?.[0].icon).toBe(newIcon)
  expect(Object.keys(onSave.mock.lastCall![0])).toEqual([
    'url',
    'title',
    'icon',
    'iconUrl',
  ])
  const added = onSave.mock.lastCall![0]
  const addedTrace = [...mockTrace]
  await tree.unmountAsync()
  reset(locale)
  const existing: ProfileLink = {
    url: normalUrl,
    title: 'Manual',
    icon: oldIcon,
    iconUrl: 'old-preview',
    uri: 'at://did:plc:a/app.bsky.actor.link/x',
    cid: 'old-cid',
  }
  const edit = await renderAsync(wrap(existing, [], true) as React.ReactElement)
  expect(save().disabled).toBe(true)
  await settle(0, {title: 'Automatic should not overwrite'})
  expect(titleInput().value).toBe('Manual')
  change('profileLinkTitleInput', 'Edited')
  pressSave()
  expect(mockRequests.map(r => r.kind)).toEqual(['meta', 'icon'])
  await settle(1, undefined)
  act(() => mockClosed?.())
  expect(onSave.mock.lastCall?.[0]).toEqual({
    url: normalUrl,
    title: 'Edited',
    icon: oldIcon,
    iconUrl: 'old-preview',
    uri: existing.uri,
  })
  expect(onSave.mock.lastCall?.[0].icon).toBe(oldIcon)
  const edited = onSave.mock.lastCall![0]
  const remove = mockButtons.mock.calls
    .map(([p]) => p)
    .filter(p => p.testID === 'profileLinkRemoveBtn')
    .at(-1)!
  act(() => (remove.onPress as () => void)())
  expect(mockClosed).toBe(onRemove)
  const inline = mockInline.mock.lastCall![0]
  act(() => (inline.onPress as () => void)())
  expect(mockTrace.at(-1)).toEqual(['keyboard', undefined])
  await settle(2, undefined)
  expect(mockTrace.at(-1)).toEqual(['sites-open'])
  await edit.unmountAsync()
  reset(locale)
  const duplicate = await renderAsync(
    wrap(null, [normalUrl]) as React.ReactElement,
  )
  change('profileLinkUrlInput', normalUrl)
  pressSave()
  expect(mockRequests.map(r => r.kind)).toEqual(['meta'])
  expect(mockClosed).toBeUndefined()
  await duplicate.unmountAsync()
  reset(locale)
  const support = await renderAsync(wrap() as React.ReactElement)
  change('profileLinkUrlInput', 'https://ko-fi.com/alice')
  expect(mockRequests).toHaveLength(0)
  pressSave()
  expect(mockRequests.map(r => r.kind)).toEqual(['meta', 'safe'])
  await settle(0, {title: 'No icon for support'})
  await settle(1, 'none')
  act(() => mockClosed?.())
  expect(onSave.mock.lastCall?.[0]).toEqual({url: 'https://ko-fi.com/alice'})
  await support.unmountAsync()
  return {
    added,
    edited,
    addedTrace,
    warningLabel,
    support: onSave.mock.lastCall?.[0],
    url: urlInput()?.value,
  }
}
test.each(['en', 'de'] as const)(
  'form preserves concurrent saves, safety and original edit behavior (%s)',
  async locale => {
    await cases(LinkFormDialog, locale)
  },
)
