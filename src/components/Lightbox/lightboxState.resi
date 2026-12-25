type state = {activeLightbox: Null.t<LightboxTypes.lightbox>}

type methods = {
  openLightbox: LightboxTypes.openLightbox => unit,
  closeLightbox: unit => bool,
}

type props = {children: React.element}
let \"Provider": React.component<props>
let make: React.component<props>
let useLightbox: unit => state
let useLightboxControls: unit => methods
let useLightboxIsOpenSharedValue: unit => Null.t<Bindings.Reanimated.sharedValue<bool>>
