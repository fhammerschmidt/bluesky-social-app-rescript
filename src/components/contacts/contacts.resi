type normalizedBook = {phoneNumbers: array<string>, indexToContactId: Map.t<int, string>}

type matched = ContactsFlowState.matched

let contactsWithPhoneNumbersOnly: array<ExpoContacts.contact> => array<ExpoContacts.contact>

let normalizeContactBook: (
  array<ExpoContacts.contact>,
  InternationalTelephoneCodes.countryCode,
  string,
) => normalizedBook

let filterMatchedNumbers: (
  array<ExpoContacts.contact>,
  array<RescriptAtproto.ContactMatch.t<ProfileModeration.view>>,
  Map.t<int, string>,
) => array<ExpoContacts.contact>

let getMatchedContacts: (
  array<ExpoContacts.contact>,
  array<RescriptAtproto.ContactMatch.t<ProfileModeration.view>>,
  Map.t<int, string>,
) => array<matched>
