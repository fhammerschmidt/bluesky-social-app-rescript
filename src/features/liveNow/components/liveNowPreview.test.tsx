import {type ComponentType, type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {LikelyType, type LinkMeta} from '#/lib/link-meta/link-meta'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {LinkPreview} from './LinkPreview'
import {LiveIndicator} from './LiveIndicator'

type PreviewProps = Parameters<typeof LinkPreview>[0]
type IndicatorProps = Parameters<typeof LiveIndicator>[0]
type ImageProps = {source: string; onLoad: () => void; onError: () => void}
const mockImage = jest.fn((_props: ImageProps) => {})
const mockIcons = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
const mockTheme = {
  palette: {negative_500: '#ff0000', white: '#ffffff', contrast_50: '#cccccc'},
  atoms: {
    border_contrast_low: {borderColor: '#ddd'},
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#eee'},
    text_contrast_low: {color: '#666'},
    text_contrast_medium: {color: '#555'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
  tokens: {TRACKING: 0, borderRadius: {xs: 3}},
}))
jest.mock('expo-image', () => ({
  Image: (props: ImageProps) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconGlobe', () => ({
  Globe_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcons('globe', props)
    return <MockView testID="globe-icon" />
  },
}))
jest.mock('#/components/icons/SvgIconImage', () => ({
  Image_Stroke2_Corner2_Rounded: (props: Record<string, unknown>) => {
    mockIcons('image', props)
    return <MockView testID="image-placeholder" />
  },
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => {
  const Placeholder = ({width, height}: {width: number; height: number}) => {
    'use no memo'
    return <MockView style={{width, height}} />
  }
  return {LoadingPlaceholder: Placeholder, make: Placeholder}
})

const meta: LinkMeta = {
  url: 'https://example.invalid/path',
  likelyType: LikelyType.HTML,
  title: 'Stream',
  image: 'https://example.invalid/preview.webp',
}
const next = {...meta, title: '', image: 'https://example.invalid/new.webp'}
const noImage = {...meta, image: undefined}
function clear() {
  mockImage.mockClear()
  mockIcons.mockClear()
}

async function preview(
  Component: ComponentType<PreviewProps>,
  locale: 'en' | 'de',
) {
  clear()
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const render = (props: PreviewProps) => (
    <I18nProvider i18n={i18n}>
      <Component {...props} />
    </I18nProvider>
  )
  const tree = await renderAsync(render({loading: false}))
  expect(tree.toJSON()).toBeNull()
  await tree.rerenderAsync(render({loading: true}))
  expect(tree.toJSON()).not.toBeNull()
  expect(mockImage).not.toHaveBeenCalled()
  await tree.rerenderAsync(render({loading: false, linkMeta: meta}))
  expect(tree.getByText('Stream')).toBeTruthy()
  expect(mockImage.mock.calls.at(-1)![0]).toMatchObject({
    source: meta.image,
    accessibilityIgnoresInvertColors: true,
    transition: 200,
    contentFit: 'cover',
    useAppleWebpCodec: true,
  })
  act(() => mockImage.mock.calls.at(-1)![0].onError())
  expect(tree.getByTestId('image-placeholder')).toBeTruthy()
  await tree.rerenderAsync(render({loading: false, linkMeta: next}))
  expect(tree.getByTestId('image-placeholder')).toBeTruthy()
  act(() => mockImage.mock.calls.at(-1)![0].onLoad())
  expect(tree.queryByTestId('image-placeholder')).toBeNull()
  await tree.rerenderAsync(render({loading: false, linkMeta: noImage}))
  expect(tree.getByTestId('image-placeholder')).toBeTruthy()
  await tree.unmountAsync()
}

async function indicator(
  Component: ComponentType<IndicatorProps>,
  locale: 'en' | 'de',
) {
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  for (const props of [
    {},
    {size: 'tiny' as const},
    {size: 'large' as const, style: {opacity: 0.5}},
  ]) {
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <Component {...props} />
      </I18nProvider>,
    )
    expect(tree.toJSON()).toMatchObject({
      props: {
        style: expect.arrayContaining([
          {bottom: props.size === 'large' ? -8 : -5},
        ]),
      },
    })
    await tree.unmountAsync()
  }
}

it.each(['en', 'de'] as const)(
  'preserves the live indicator and preview loading/error/recovery render states (%s)',
  async locale => {
    await indicator(LiveIndicator, locale)
    await preview(LinkPreview, locale)
  },
)
