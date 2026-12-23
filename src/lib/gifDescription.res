let userAltPrefix = "Alt: "
let defaultAltPrefix = "ALT: "

let createGIFDescription = (tenorDescription, preferredAlt) => {
  let preferredAlt = preferredAlt->Option.getOr("")->String.trim
  preferredAlt != "" ? userAltPrefix ++ preferredAlt : defaultAltPrefix ++ tenorDescription
}

type parsed = {isPreferred: bool, alt: string}

let parseAltFromGIFDescription = description =>
  if description->String.startsWith(userAltPrefix) {
    {isPreferred: true, alt: description->String.replace(userAltPrefix, "")}
  } else if description->String.startsWith(defaultAltPrefix) {
    {isPreferred: false, alt: description->String.replace(defaultAltPrefix, "")}
  } else {
    {isPreferred: false, alt: description}
  }
