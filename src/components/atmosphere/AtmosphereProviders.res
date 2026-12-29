type provider = {name: string, @as("Icon") icon: TEMPLATE.icon}

// Attribution only: unverified provider IDs must never be treated as domains.
let providers = Map.fromArray([
  ("leaflet.pub", {name: "Leaflet", icon: SvgIconCommunityLeaflet.\"Leaflet"}),
  ("pckt.blog", {name: "pckt", icon: SvgIconCommunityPckt.\"Pckt"}),
  ("offprint.app", {name: "Offprint", icon: SvgIconCommunityOffprint.\"Offprint"}),
  ("grain.social", {name: "Grain", icon: SvgIconCommunityGrain.\"GrainMark"}),
  ("stream.place", {name: "Streamplace", icon: SvgIconCommunityStreamplace.\"Streamplace"}),
])

let getAtmosphereProvider = providerId => providerId->Option.flatMap(id => Map.get(providers, id))
