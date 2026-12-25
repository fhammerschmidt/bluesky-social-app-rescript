import {type CountryCode} from '#/lib/internationalTelephoneCodes'
import {type app} from '#/lexicons'
import {type Contact, type Match} from './contactsFlowState'
export function contactsWithPhoneNumbersOnly(contacts: Contact[]): Contact[]
export function normalizeContactBook(
  contacts: Contact[],
  countryCode: CountryCode,
  ownNumber: string,
): {phoneNumbers: string[]; indexToContactId: Map<number, Contact['id']>}
export function filterMatchedNumbers(
  contacts: Contact[],
  results: app.bsky.contact.defs.MatchAndContactIndex[],
  mapping: Map<number, Contact['id']>,
): Contact[]
export function getMatchedContacts(
  contacts: Contact[],
  results: app.bsky.contact.defs.MatchAndContactIndex[],
  mapping: Map<number, Contact['id']>,
): Match[]
