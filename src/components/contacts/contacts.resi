type normalizedBook = {phoneNumbers: array<string>, indexToContactId: Map.t<int, string>}

type matched = {
  profile: Bindings.ProfileModeration.view,
  contact: option<Bindings.ExpoContacts.contact>,
}

let contactsWithPhoneNumbersOnly: array<Bindings.ExpoContacts.contact> => array<
  Bindings.ExpoContacts.contact,
>

let normalizeContactBook: (
  array<Bindings.ExpoContacts.contact>,
  InternationalTelephoneCodes.countryCode,
  string,
) => normalizedBook

let filterMatchedNumbers: (
  array<Bindings.ExpoContacts.contact>,
  array<RescriptAtproto.ContactMatch.t<Bindings.ProfileModeration.view>>,
  Map.t<int, string>,
) => array<Bindings.ExpoContacts.contact>

let getMatchedContacts: (
  array<Bindings.ExpoContacts.contact>,
  array<RescriptAtproto.ContactMatch.t<Bindings.ProfileModeration.view>>,
  Map.t<int, string>,
) => array<matched>
