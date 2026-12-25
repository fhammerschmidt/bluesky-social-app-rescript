type icon = {
  id: string,
  name: string,
  iosImage: unit => ExpoImage.asset,
  androidImage: unit => ExpoImage.asset,
}

type sets = {defaults: array<icon>, core: array<icon>}
