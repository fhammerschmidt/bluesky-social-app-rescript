module Contact = Bindings.ExpoContacts
module Match = RescriptAtproto.ContactMatch

// Preserve the original separate truthiness and field reads of the Expo object.
let contactsWithPhoneNumbersOnly = contacts =>
  contacts->Array.filter(contact =>
    Bindings.JsValue.isTruthy(Contact.phoneNumbers(contact)) &&
    Contact.phoneNumbers(contact)->Nullable.getUnsafe->Array.length > 0 &&
    Contact.contactType(contact) != "company"
  )

type normalizedBook = {phoneNumbers: array<string>, indexToContactId: Map.t<int, string>}

let normalizeContactBook = (contacts, countryCode, ownNumber) => {
  let phoneNumbers = []
  let indexToContactId = Map.make()
  let contactIndex = ref(0)
  while contactIndex.contents < contacts->Array.length {
    let contact = contacts->Array.getUnsafe(contactIndex.contents)
    let numbers = switch Contact.phoneNumbers(contact) {
    | Nullable.Value(numbers) => numbers
    | _ => []
    }
    let numberIndex = ref(0)
    while numberIndex.contents < numbers->Array.length {
      let number = numbers->Array.getUnsafe(numberIndex.contents)
      // Match the native field-read order, including checking digits only if
      // number is absent. The native SDK supplies ordinary string fields.
      let hasNumber = Bindings.JsValue.isTruthy(Contact.number(number))
      let hasDigits = !hasNumber && Bindings.JsValue.isTruthy(Contact.digits(number))
      if hasNumber || hasDigits {
        let raw = hasNumber
          ? Contact.number(number)->Nullable.getUnsafe
          : Contact.digits(number)->Nullable.getUnsafe
        switch PhoneNumber.normalizePhoneNumber(raw, Contact.countryCode(number), countryCode) {
        | Null.Value(normalized) if normalized != ownNumber =>
          phoneNumbers->Array.push(normalized)
          indexToContactId->Map.set(phoneNumbers->Array.length - 1, Contact.id(contact))
        | _ => ()
        }
      }
      numberIndex := numberIndex.contents + 1
    }
    contactIndex := contactIndex.contents + 1
  }
  {phoneNumbers, indexToContactId}
}

let filterMatchedNumbers = (
  contacts,
  results: array<Match.t<Bindings.ProfileModeration.view>>,
  mapping,
) => {
  let filteredIds = Set.make()
  let i = ref(0)
  while i.contents < results->Array.length {
    let result = results->Array.getUnsafe(i.contents)
    switch mapping->Map.get(result.contactIndex) {
    | Some(id) => filteredIds->Set.add(id)
    | None => ()
    }
    i := i.contents + 1
  }
  contacts->Array.filter(contact => !(filteredIds->Set.has(Contact.id(contact))))
}

type matched = {profile: Bindings.ProfileModeration.view, contact: option<Contact.contact>}

let getMatchedContacts = (
  contacts,
  results: array<Match.t<Bindings.ProfileModeration.view>>,
  mapping,
) => {
  let contactsById = contacts->Array.map(contact => (Contact.id(contact), contact))->Map.fromArray
  results->Array.map(result => {
    let contact =
      mapping->Map.get(result.contactIndex)->Option.flatMap(id => contactsById->Map.get(id))
    {profile: result.match, contact}
  })
}
