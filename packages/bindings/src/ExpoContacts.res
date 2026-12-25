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

type accessPrivileges = [#all | #limited | #none]
type permissions = {granted: bool, canAskAgain: bool, accessPrivileges: option<accessPrivileges>}

@module("expo-contacts/legacy")
external getPermissionsAsync: unit => promise<permissions> = "getPermissionsAsync"

@module("expo-contacts/legacy")
external requestPermissionsAsync: unit => promise<permissions> = "requestPermissionsAsync"

type field
@module("expo-contacts/legacy") @scope("Fields") external firstName: field = "FirstName"
@module("expo-contacts/legacy") @scope("Fields") external lastName: field = "LastName"
@module("expo-contacts/legacy") @scope("Fields") external phoneNumbersField: field = "PhoneNumbers"
@module("expo-contacts/legacy") @scope("Fields") external imageField: field = "Image"
type contactOptions = {fields: array<field>}
type response = {data: array<contact>}

@module("expo-contacts/legacy")
external getContactsAsync: contactOptions => promise<response> = "getContactsAsync"

@get external name: contact => Nullable.t<string> = "name"
@get external firstNameLabel: contact => Nullable.t<string> = "firstName"
@get external lastNameLabel: contact => Nullable.t<string> = "lastName"
@get external isPrimary: phone => option<bool> = "isPrimary"
type image
@get external image: contact => Nullable.t<image> = "image"
@get external imageUri: image => Nullable.t<string> = "uri"
