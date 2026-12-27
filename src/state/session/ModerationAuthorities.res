@val external dev: bool = "__DEV__"

let brLabeler = "did:plc:ekitcvx7uwnauoqy5oest3hm"
let \"BR_LABELER" = brLabeler
let deLabeler = "did:plc:r55ow3tocux5kafs5dq445fy"
let \"DE_LABELER" = deLabeler
let ruLabeler = "did:plc:crm2agcxvvlj6hilnjdc4hox"
let \"RU_LABELER" = ruLabeler
let gbLabeler = "did:plc:gvkp7euswjjrctjmqwhhfzif"
let \"GB_LABELER" = gbLabeler
let auLabeler = "did:plc:dsynw7isrf2eqlhcjx3ffnmt"
let \"AU_LABELER" = auLabeler
let trLabeler = "did:plc:cquoj7aozvmkud2gifeinkda"
let \"TR_LABELER" = trLabeler
let jpLabeler = "did:plc:vhgppeyjwgrr37vm4v6ggd5a"
let \"JP_LABELER" = jpLabeler
let esLabeler = "did:plc:zlbbuj5nov4ixhvgl3bj47em"
let \"ES_LABELER" = esLabeler
let pkLabeler = "did:plc:zrp6a3tvprrsgawsbswbxu7m"
let \"PK_LABELER" = pkLabeler
let inLabeler = "did:plc:srr4rdvgzkbx6t7fxqtt6j5t"
let \"IN_LABELER" = inLabeler
let euLabeler = "did:plc:z57lz5dhgz2dkjogoysm3vut"
let \"EU_LABELER" = euLabeler

let authorities = dict{
  "BR": [brLabeler],
  "RU": [ruLabeler],
  "GB": [gbLabeler],
  "AU": [auLabeler],
  "TR": [trLabeler],
  "JP": [jpLabeler],
  "PK": [pkLabeler],
  "IN": [inLabeler],
  "AT": [euLabeler],
  "BE": [euLabeler],
  "BG": [euLabeler],
  "HR": [euLabeler],
  "CY": [euLabeler],
  "CZ": [euLabeler],
  "DK": [euLabeler],
  "EE": [euLabeler],
  "FI": [euLabeler],
  "FR": [euLabeler],
  "DE": [euLabeler, deLabeler],
  "GR": [euLabeler],
  "HU": [euLabeler],
  "IE": [euLabeler],
  "IT": [euLabeler],
  "LV": [euLabeler],
  "LT": [euLabeler],
  "LU": [euLabeler],
  "MT": [euLabeler],
  "NL": [euLabeler],
  "PL": [euLabeler],
  "PT": [euLabeler],
  "RO": [euLabeler],
  "SK": [euLabeler],
  "SI": [euLabeler],
  "ES": [euLabeler, esLabeler],
  "SE": [euLabeler],
}

let moderationAuthorityDids = authorities->JsObject.values->Array.flat->Set.fromArray->Set.toArray
let isNonConfigurableModerationAuthority = did => moderationAuthorityDids->Array.includes(did)
let configureGlobalAppLabelers = dids => RescriptAtproto.Client.configure({appLabelers: dids})

let configureAdditionalModerationAuthorities = () => {
  let geolocation = GeolocationStorage.get(["mergedGeolocation"])->Option.filter(JsValue.isTruthy)
  let additionalLabelers = switch geolocation->Option.flatMap(g =>
    g->GeolocationTypes.countryCode->Nullable.toOption
  ) {
  | Some(code) if code !== "" => authorities->Dict.get(code)->Option.getOr([])
  | _ => moderationAuthorityDids
  }
  let additionalLabelers = if dev {
    []
  } else {
    additionalLabelers
  }
  configureGlobalAppLabelers(
    [...RescriptAtproto.Client.appLabelers, ...additionalLabelers]->Set.fromArray->Set.toArray,
  )
}
