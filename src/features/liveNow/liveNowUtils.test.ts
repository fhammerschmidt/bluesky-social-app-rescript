import {i18n as globalI18n, setupI18n} from '@lingui/core'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as utils from './liveNowUtils'

const valid = {
  $type: 'app.bsky.actor.status',
  status: 'app.bsky.actor.status#live',
  createdAt: '2026-07-01T10:00:00.000Z',
  durationMinutes: 60,
  embed: {
    $type: 'app.bsky.embed.external',
    external: {
      uri: 'https://twitch.tv/example',
      title: 'Stream',
      description: 'Live',
    },
  },
}

it('preserves actual schema validation, raw record identity and link extraction', () => {
  expect(utils.getValidLiveStatusRecord(valid)).toBe(valid)
  expect(utils.getLiveLinkFromStatusRecord(valid)).toBe(
    valid.embed.external.uri,
  )
  expect(utils.getLiveLinkFromStatusRecord({...valid, embed: undefined})).toBe(
    '',
  )
  for (const record of [{status: valid.status}, null, undefined, 0, 'record']) {
    expect(utils.getValidLiveStatusRecord(record)).toBeNull()
    expect(utils.getLiveLinkFromStatusRecord(record)).toBe('')
  }
})
it.each([
  [
    'en',
    en,
    ['0 minutes', '1 minute', '1 hour', '1 hour 1 minute', '2 hours 6 minutes'],
  ],
  [
    'de',
    de,
    [
      '0 Minuten',
      '1 Minute',
      '1 Stunde',
      '1 Stunde 1 Minute',
      '2 Stunden 6 Minuten',
    ],
  ],
] as const)(
  'preserves duration rounding and translated plurals (%s)',
  (locale, messages, expected) => {
    const i18n = setupI18n({locale, messages: {[locale]: messages}})
    globalI18n.loadAndActivate({locale, messages})
    expect(
      [0, 1, 59.5, 61, 125.5].map(minutes =>
        utils.displayDuration(i18n, minutes),
      ),
    ).toEqual(expected)
  },
)

it('preserves service names, de-duplication, custom values iteration and primitive expiry', () => {
  const allowed = new Set([
    'twitch.tv',
    'youtube.com',
    'Twitch',
    'example.invalid',
    'nba.smart.link',
  ])
  expect(utils.getLiveServiceNames(allowed)).toEqual({
    names: ['Twitch', 'YouTube', 'example.invalid', 'nba.smart.link'],
    formatted: 'Twitch, YouTube, example.invalid, nba.smart.link',
  })
  // The original uses values(), not the Set's overridable Symbol.iterator.
  class CustomSet extends Set<string> {
    override values() {
      return new Set(['twitch.tv', 'youtube.com']).values()
    }
  }
  expect(utils.getLiveServiceNames(new CustomSet(['example.invalid']))).toEqual(
    {names: ['Twitch', 'YouTube'], formatted: 'Twitch, YouTube'},
  )
  const now = Date.UTC(2026, 6, 1)
  jest.spyOn(Date, 'now').mockReturnValue(now)
  for (const stamp of [
    undefined,
    '',
    'not a date',
    new Date(now - 1).toISOString(),
    new Date(now).toISOString(),
  ])
    expect(utils.isStatusStillActive(stamp)).toBe(false)
  expect(utils.isStatusStillActive(new Date(now + 1).toISOString())).toBe(true)
  jest.restoreAllMocks()
})
