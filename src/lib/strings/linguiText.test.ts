import {i18n, setupI18n} from '@lingui/core'

import {DISCOVER_FEED_URI, TIMELINE_SAVED_FEED} from '#/lib/constants'
import {getLocalizedFeedName} from '#/lib/strings/feedNames'
import {sanitizeHandle} from '#/lib/strings/handles'

it('uses the existing localized message IDs from ReScript', () => {
  const local = setupI18n({
    locale: 'de',
    messages: {de: {CF9uW8: 'Gefolgt', '2IK+0d': 'Entdecken'}},
  })
  expect(
    getLocalizedFeedName(
      {uri: TIMELINE_SAVED_FEED.value, displayName: 'x'},
      local,
    ),
  ).toBe('Gefolgt')
  expect(
    getLocalizedFeedName({uri: DISCOVER_FEED_URI, displayName: 'x'}, local),
  ).toBe('Entdecken')
  expect(getLocalizedFeedName({uri: 'other', displayName: 'x'}, local)).toBe(
    'x',
  )

  const previous = i18n.locale
  try {
    i18n.load('de', {'5b/z6G': '⚠Ungültiger Handle'})
    i18n.activate('de')
    expect(sanitizeHandle('handle.invalid')).toBe('⚠Ungültiger Handle')
  } finally {
    if (previous) i18n.activate(previous)
  }
})
