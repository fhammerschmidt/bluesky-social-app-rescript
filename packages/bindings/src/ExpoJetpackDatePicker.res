type selectableDates = {start: option<Date.t>, end: option<Date.t>}

module Host = {
  type props = {colorScheme: [#light | #dark], children: React.element}
  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "Host"
}

module Dialog = {
  type props = {
    initialDate: string,
    selectableDates?: selectableDates,
    showVariantToggle: bool,
    onDateSelected: Date.t => unit,
    onDismissRequest: unit => unit,
  }

  @module("@expo/ui/jetpack-compose") external make: React.component<props> = "DatePickerDialog"
}
