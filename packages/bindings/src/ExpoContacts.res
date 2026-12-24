@module("expo-contacts/legacy")
external isAvailableAsync: unit => promise<bool> = "isAvailableAsync"

// Retain the native contact objects rather than constructing narrowed records.
type contact
type phone
@get external id: contact => string = "id"
@get external contactType: contact => string = "contactType"
@get external phoneNumbers: contact => Nullable.t<array<phone>> = "phoneNumbers"
@get external number: phone => Nullable.t<string> = "number"
@get external digits: phone => Nullable.t<string> = "digits"
@get external countryCode: phone => Nullable.t<string> = "countryCode"
