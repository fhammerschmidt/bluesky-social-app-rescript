import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {BetaTag} from '#/components/BetaTag'
import {StandardSiteMetaRow} from '#/components/Post/Embed/StandardSiteEmbed/StandardSiteMetaRow'
import {type app} from '#/lexicons'

jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => ({
    palette: {primary_100: '#ffeeee', primary_600: '#aa2222'},
    atoms: {text_contrast_medium: {color: '#123456'}},
  }),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))

it('renders static and dynamic native Trans components using existing message IDs', async () => {
  const local = setupI18n({
    locale: 'de',
    messages: {de: {...de, YBt9YP: 'Beta-DE'}},
  })
  const view: app.bsky.embed.external.ViewExternal = {
    uri: 'https://article.test/post',
    title: 'Article',
    description: '',
    associatedRefs: [
      {uri: 'at://did:plc:a/site.standard.document/r', cid: 'cid'},
    ],
    associatedProfiles: [{did: 'did:plc:a', handle: 'author.test'}],
  }
  const screen = await renderAsync(
    <I18nProvider i18n={local}>
      <BetaTag />
      <StandardSiteMetaRow view={view} />
    </I18nProvider>,
  )
  expect(screen.getByText('Beta-DE')).toBeTruthy()
  expect(screen.getByText('article.test')).toBeTruthy()
  expect(screen.getByText('•')).toBeTruthy()
  expect(screen.getByText('von @author.test')).toBeTruthy()
  await screen.rerenderAsync(
    <I18nProvider i18n={local}>
      <StandardSiteMetaRow
        view={{
          ...view,
          source: {uri: 'https://leaflet.pub', title: 'Publisher'},
        }}
      />
    </I18nProvider>,
  )
  expect(screen.queryByText('article.test')).toBeNull()
  expect(screen.getByText('von @author.test')).toBeTruthy()
  await screen.unmountAsync()
})
