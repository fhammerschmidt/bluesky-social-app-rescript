module Contact = Bindings.ExpoContacts

let name = contact =>
  switch Contact.name(contact) {
  | Nullable.Value(_) as name => name
  | _ =>
    switch Contact.firstNameLabel(contact) {
    | Nullable.Value(_) as name => name
    | _ => Contact.lastNameLabel(contact)
    }
  }

let primaryPhone = contact =>
  switch Contact.phoneNumbers(contact)
  ->Nullable.toOption
  ->Option.flatMap(numbers =>
    numbers->Array.find(phone => Bindings.JsValue.isTruthy(Contact.isPrimary(phone)))
  ) {
  | Some(phone) => Some(phone)
  | None =>
    Contact.phoneNumbers(contact)
    ->Nullable.toOption
    ->Option.flatMap(numbers => numbers->Array.get(0))
  }

let phoneNumber = contact =>
  primaryPhone(contact)->Option.flatMap(phone => Contact.number(phone)->Nullable.toOption)
