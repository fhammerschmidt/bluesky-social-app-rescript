type icon = {
  id: string,
  name: string,
  iosImage: unit => Bindings.ExpoImage.asset,
  androidImage: unit => Bindings.ExpoImage.asset,
}

type sets = {defaults: array<icon>, core: array<icon>}
