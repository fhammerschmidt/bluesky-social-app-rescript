import {createElement as mockCreateElement, type ReactNode} from 'react'
import {LayoutAnimation, Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerOptsPostRef} from '#/state/shell/ShellComposerState'
import {ComposerReplyTo} from './ComposerReplyTo'

type Data = Record<PropertyKey, unknown>
const mockAvatar = jest.fn((_props: Data) => {})
const mockBadge = jest.fn((_props: Data) => {})
const mockThumb = jest.fn((_props: Data) => {})
const mockQuote = jest.fn((_props: Data) => {})
const mockTheme = {
  atoms: {
    border_contrast_medium: {borderColor: 'gray'},
    text_contrast_high: {color: 'black'},
    shadow_sm: {shadowOpacity: 0.1},
  },
  palette: {contrast_600: 'gray', black: 'black', white: 'white'},
}
const mockAlpha = jest.fn(
  (_color: string, _opacity: number) => 'rgba(0,0,0,0.6)',
)
jest.mock('#/alf', () => ({
  atoms: {flex_1: {flex: 1}, flex_row: {flexDirection: 'row'}},
  useTheme: () => mockTheme,
  utils: {alpha: (color: string, opacity: number) => mockAlpha(color, opacity)},
  web: (value: unknown) => value,
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: {children: ReactNode}) => mockCreateElement(MockText, props),
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  PreviewableUserAvatar: (props: Data) => {
    mockAvatar(props)
    return mockCreateElement(MockView, {testID: 'avatar'})
  },
}))
jest.mock('#/components/ProfileBadges', () => {
  const component = (props: Data) => {
    mockBadge(props)
    return mockCreateElement(MockView, {testID: 'badges'})
  }
  return {ProfileBadges: component, make: component}
})
jest.mock('expo-image', () => ({
  Image: (props: Data) => {
    mockThumb(props)
    return mockCreateElement(MockView, {testID: 'thumb'})
  },
}))
jest.mock('#/components/Post/Embed/PostEmbed', () => ({
  QuoteEmbed: (props: Data) => {
    mockQuote(props)
    return mockCreateElement(MockView, {testID: 'quote'})
  },
}))

const author = {
  did: 'did:plc:test',
  handle: 'example.test',
  displayName: 'Example ✓',
  pronouns: ' they/them ',
  associated: {labeler: true},
}
const avatarDecision = {blur: false, extra: Symbol('avatar')}
const record = {
  $type: 'app.bsky.embed.record#viewRecord',
  uri: 'at://did:plc:quoted/app.bsky.feed.post/1',
  value: {$type: 'app.bsky.feed.post', text: 'Quoted text'},
}
const quote = {$type: 'app.bsky.embed.record#view', record}
const image = (n: number) => ({
  thumb: `https://example.test/thumb${n}`,
  fullsize: `https://example.test/full${n}`,
  alt: `Image ${n}`,
  aspectRatio: {width: 4, height: 3},
})
const galleryImage = (n: number) => ({
  $type: 'app.bsky.embed.gallery#viewImage',
  thumbnail: `https://example.test/thumb${n}`,
  fullsize: `https://example.test/full${n}`,
  alt: `Image ${n}`,
  aspectRatio: {width: 4, height: 3},
})
const gallery = {
  $type: 'app.bsky.embed.gallery#view',
  items: [
    galleryImage(0),
    {$type: 'app.bsky.embed.gallery#viewVideo'},
    ...[1, 2, 3, 4].map(galleryImage),
  ],
}
const images = (count: number) => ({
  $type: 'app.bsky.embed.images#view',
  images: Array.from({length: count}, (_, i) => image(i)),
})
function props(embed: unknown, profileBlur = false, mediaBlur = false) {
  const ui = jest.fn((kind: string) => {
    if (kind === 'avatar') return avatarDecision
    return {blur: kind === 'profileView' ? profileBlur : mediaBlur}
  })
  const replyTo = {
    uri: 'at://did:plc:test/app.bsky.feed.post/1',
    cid: 'cid',
    text: 'Original post text',
    author,
    embed,
    moderation: {ui},
  } as unknown as ComposerOptsPostRef
  return {replyTo, ui}
}
async function renderReply(replyTo: ComposerOptsPostRef, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  const res = await renderAsync(
    <I18nProvider i18n={i18n}>
      <ComposerReplyTo replyTo={replyTo} />
    </I18nProvider>,
  )
  return {...res, i18n}
}

beforeEach(() => {
  jest.clearAllMocks()
})
afterEach(() => {
  jest.restoreAllMocks()
})

test('retains the original profile, moderation and quote while expanding and collapsing', async () => {
  const config = jest
    .spyOn(LayoutAnimation, 'configureNext')
    .mockImplementation(() => {})
  const {replyTo, ui} = props(quote)
  const r = await renderReply(replyTo)
  expect(r.getByText('Example')).toBeTruthy()
  expect(r.getByTestId('composerReplyToPronouns')).toHaveTextContent(
    'they/them',
  )
  expect(r.getByText('Original post text').props.numberOfLines).toBe(6)
  expect(mockAvatar.mock.lastCall?.[0]).toMatchObject({
    size: 42,
    type: 'labeler',
    disableNavigation: true,
  })
  expect(mockAvatar.mock.lastCall?.[0].profile).toBe(author)
  expect(mockAvatar.mock.lastCall?.[0].moderation).toBe(avatarDecision)
  expect(mockBadge.mock.lastCall?.[0].profile).toBe(author)
  expect(ui.mock.calls.map(([kind]) => kind).slice(0, 3)).toEqual([
    'profileView',
    'avatar',
    'contentMedia',
  ])
  expect(r.queryByTestId('quote')).toBeNull()
  fireEvent.press(r.getByRole('button'))
  expect(config).toHaveBeenLastCalledWith({
    duration: 350,
    update: {type: 'spring', springDamping: 0.7},
  })
  expect(r.getByText('Original post text').props.numberOfLines).toBeUndefined()
  expect(mockQuote.mock.lastCall?.[0]).toMatchObject({
    linkDisabled: true,
    embed: {type: 'post'},
  })
  expect((mockQuote.mock.lastCall?.[0].embed as Data).view).toBe(record)
  fireEvent.press(r.getByRole('button'))
  expect(r.queryByTestId('quote')).toBeNull()
  expect(r.getByText('Original post text').props.numberOfLines).toBe(6)
})

test.each([0, 1, 2, 3, 4, 5])(
  'retains image tiling for %i images',
  async count => {
    const {replyTo} = props(images(count))
    const r = await renderReply(replyTo)
    const rendered = count >= 1 && count <= 4 ? count : 0
    expect(r.queryAllByTestId('thumb')).toHaveLength(rendered)
    expect(mockThumb.mock.calls.map(([p]) => p.source)).toEqual(
      Array.from({length: rendered}, (_, i) => ({uri: image(i).thumb})),
    )
    expect(
      mockThumb.mock.calls.every(
        ([p]) => p.accessibilityIgnoresInvertColors && p.useAppleWebpCodec,
      ),
    ).toBe(true)
  },
)

test.each(['en', 'de'])(
  'preserves gallery filtering, four-tile cap, quote and localized count (%s)',
  async locale => {
    const {replyTo} = props({
      $type: 'app.bsky.embed.recordWithMedia#view',
      record: quote,
      media: gallery,
    })
    const r = await renderReply(replyTo, locale)
    expect(r.queryAllByTestId('thumb')).toHaveLength(4)
    expect(mockThumb.mock.calls.map(([p]) => p.source)).toEqual(
      [0, 1, 2, 3].map(i => ({uri: image(i).thumb})),
    )
    expect(mockAlpha).toHaveBeenCalledWith('black', 0.6)
    expect(r.getByText('+3')).toBeTruthy()
    fireEvent.press(r.getByRole('button'))
    expect((mockQuote.mock.lastCall?.[0].embed as Data).view).toBe(record)
  },
)

test('moderation blurs pronouns and image tiles without changing avatar decision', async () => {
  const {replyTo} = props(images(4), true, true)
  const r = await renderReply(replyTo)
  expect(r.queryByTestId('composerReplyToPronouns')).toBeNull()
  expect(r.queryAllByTestId('thumb')).toHaveLength(0)
  expect(mockAvatar.mock.lastCall?.[0].moderation).toBe(avatarDecision)
  expect(mockQuote).not.toHaveBeenCalled()
})
