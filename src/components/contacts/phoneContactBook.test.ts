import {i18n} from '@lingui/core'
import examples from 'libphonenumber-js/examples.mobile.json'
import {getExampleNumber, ParseError} from 'libphonenumber-js/max'

import {
  type CountryCode,
  INTERNATIONAL_TELEPHONE_CODES,
} from '#/lib/internationalTelephoneCodes'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import * as contacts from './contacts'
import {type Contact} from './contactsFlowState'
import * as phone from './phoneNumber'

function capture<T>(fn: () => T) {
  try {
    return {value: fn()}
  } catch (error) {
    return {
      error:
        error instanceof Error
          ? {
              name: error.name,
              message: error.message,
              constructor: error.constructor,
            }
          : error,
    }
  }
}

function example(country: CountryCode) {
  const number = getExampleNumber(country, examples)
  if (!number) throw new Error('Missing pinned public mobile example')
  return number
}
beforeEach(() => i18n.loadAndActivate({locale: 'en', messages: en}))
afterEach(() => jest.restoreAllMocks())

function fixture() {
  const us = example('US'),
    gb = example('GB'),
    de = example('DE')
  const book: Contact[] = [
    {
      id: 'a',
      contactType: 'person',
      name: 'A',
      phoneNumbers: [
        {label: 'own', number: us.number},
        {label: 'mobile', number: gb.number},
        {
          label: 'fallback',
          number: '',
          digits: gb.nationalNumber,
          countryCode: 'GB',
        },
        {label: 'invalid', number: 'invalid'},
      ],
    },
    {
      id: 'b',
      contactType: 'person',
      name: 'B',
      phoneNumbers: [
        {label: 'mobile', number: de.number},
        {label: 'empty', digits: ''},
      ],
    },
    {
      id: 'c',
      contactType: 'company',
      name: 'Company',
      phoneNumbers: [{label: 'mobile', number: gb.number}],
    },
    {id: 'd', contactType: 'person', name: 'D'},
    {id: 'e', contactType: 'person', name: 'Empty', phoneNumbers: []},
    {
      id: 'a',
      contactType: 'person',
      name: 'Later duplicate',
      phoneNumbers: [{label: 'mobile', number: de.number}],
    },
  ]
  return {book, own: us.number, gb: gb.number, de: de.number}
}

describe('contact book', () => {
  const api = contacts
  it('filters only contacts with phone numbers and preserves original native references', () => {
    const {book} = fixture()
    const result = api.contactsWithPhoneNumbersOnly(book)
    expect(result).toHaveLength(3)
    expect(result[0]).toBe(book[0])
    expect(result[1]).toBe(book[1])
    expect(result[2]).toBe(book[5])
  })
  it('retains duplicates and source indices, uses digits fallback, skips own/invalid and preserves lookup references', () => {
    jest.spyOn(console, 'log').mockImplementation(() => {})
    const {book, own, gb, de} = fixture()
    const filtered = api.contactsWithPhoneNumbersOnly(book)
    const result = api.normalizeContactBook(filtered, 'US', own)
    expect(result.phoneNumbers).toEqual([gb, gb, de, de])
    expect(Array.from(result.indexToContactId.entries())).toEqual([
      [0, 'a'],
      [1, 'a'],
      [2, 'b'],
      [3, 'a'],
    ])
    const match: app.bsky.actor.defs.ProfileView = {
      did: 'did:plc:sample',
      handle: 'sample.test',
    }
    const second: app.bsky.actor.defs.ProfileView = {
      did: 'did:plc:other',
      handle: 'other.test',
    }
    const results: app.bsky.contact.defs.MatchAndContactIndex[] = [
      {match, contactIndex: 0},
      {match: second, contactIndex: 99},
      {match, contactIndex: 2},
    ]
    const matched = api.getMatchedContacts(
      book,
      results,
      result.indexToContactId,
    )
    expect(matched[0].contact).toBe(book[5])
    expect(matched[0].profile).toBe(match)
    expect(matched[1].profile).toBe(second)
    expect(matched[1].contact).toBeUndefined()
    expect(Object.hasOwn(matched[1], 'contact')).toBe(true)
    expect(matched[2].contact).toBe(book[1])
    const remaining = api.filterMatchedNumbers(
      book,
      results,
      result.indexToContactId,
    )
    expect(remaining).toEqual([book[2], book[3], book[4]])
    expect(remaining[0]).toBe(book[2])
    expect(api.normalizeContactBook(book, 'US', own).phoneNumbers).toEqual([
      gb,
      gb,
      de,
      gb,
      de,
    ])
  })
  it('preserves native field getter read order and sparse array error semantics', () => {
    const {gb} = fixture()
    const log = jest.spyOn(console, 'log').mockImplementation(() => {})
    const reads: string[] = []
    let numberReads = 0
    const entry = {
      label: 'test',
      get number() {
        reads.push('number')
        numberReads++
        return numberReads === 1 ? gb : undefined
      },
      get digits() {
        reads.push('digits')
        return gb
      },
      get countryCode() {
        reads.push('countryCode')
        return 'GB'
      },
    }
    const book: Contact[] = [
      {id: 'one', name: 'One', contactType: 'person', phoneNumbers: [entry]},
    ]
    expect(api.normalizeContactBook(book, 'US', '').phoneNumbers).toEqual([])
    expect(reads).toEqual(['number', 'number', 'countryCode'])
    expect(log).toHaveBeenCalledTimes(1)
    expect(() =>
      api.normalizeContactBook(new Array<Contact>(1), 'US', ''),
    ).toThrow(TypeError)
  })
})

function fingerprint(value: unknown) {
  const serialized = JSON.stringify(value)
  let hash = 0xcbf29ce484222325n
  for (let i = 0; i < serialized.length; i++)
    hash = BigInt.asUintN(
      64,
      (hash ^ BigInt(serialized.charCodeAt(i))) * 0x100000001b3n,
    )
  return [serialized.length, hash.toString(16)]
}
function mobileOutcomes() {
  return Object.keys(INTERNATIONAL_TELEPHONE_CODES).map(key => {
    const country = key as CountryCode
    const ex = example(country)
    return [
      country,
      ...[ex.nationalNumber, ex.number].flatMap(input => [
        phone.processPhoneNumber(input, country),
        phone.normalizePhoneNumber(input, country, country),
      ]),
      phone.processPhoneNumber(ex.number, 'US'),
      phone.getCountryCodeFromPastedNumber(ex.number),
      phone.prettyPhoneNumber(ex.number),
      capture(() => phone.constructFullPhoneNumber(country, ex.nationalNumber)),
    ]
  })
}
function errorOutcomes() {
  const values: unknown[] = []
  const log = jest.spyOn(console, 'log').mockImplementation(() => {})
  for (const [locale, messages] of [
    ['en', en],
    ['de', de],
  ] as const) {
    i18n.loadAndActivate({locale, messages})
    for (const raw of [
      '',
      'not a number',
      '123',
      '+9991234',
      '+442079460018',
      '020 7946 0018',
      '+1 202 555 0101',
    ]) {
      const country = 'GB'
      values.push([
        locale,
        raw,
        phone.processPhoneNumber(raw, country),
        phone.getCountryCodeFromPastedNumber(raw),
        capture(() => phone.prettyPhoneNumber(raw)),
        capture(() => phone.constructFullPhoneNumber(country, raw)),
      ])
      for (const inputCountry of [undefined, '', 'GB', 'gb', 'ZZ']) {
        log.mockClear()
        const actual = phone.normalizePhoneNumber(raw, inputCountry, country)
        values.push([
          inputCountry,
          actual,
          log.mock.calls.map(([message, error]) => [
            message,
            error instanceof ParseError,
            error instanceof Error ? error.message : error,
          ]),
        ])
      }
    }
  }
  for (const country of ['AC', 'TA'] as const) {
    const number = getExampleNumber(country, examples)
    if (!number) throw new Error('Missing pinned excluded-region example')
    values.push([
      country,
      phone.processPhoneNumber(number.number, 'SH'),
      phone.getCountryCodeFromPastedNumber(number.number),
    ])
  }
  log.mockRestore()
  return values
}
it('preserves independent original mobile and error outcome fingerprints', () => {
  expect(fingerprint(mobileOutcomes())).toEqual([70282, '5984a296a20e8fdc'])
  expect(fingerprint(errorOutcomes())).toEqual([5567, 'a1e2e3d7462db609'])
  const log = jest.spyOn(console, 'log').mockImplementation(() => {})
  expect(phone.normalizePhoneNumber('not a number', undefined, 'US')).toBeNull()
  expect(log.mock.lastCall![0]).toBe('Failed to normalize phone number:')
  expect(log.mock.lastCall![1]).toBeInstanceOf(ParseError)
})
