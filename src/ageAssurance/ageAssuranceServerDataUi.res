type context = {
  config: Nullable.t<RescriptAtproto.AgeAssurance.config>,
  metadata: Nullable.t<AgeAssuranceTypes.metadata>,
}

@module("#/ageAssurance/data")
external useContext: unit => context = "useAgeAssuranceServerDataContext"
