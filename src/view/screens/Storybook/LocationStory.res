module StoryButton = {
  type props = {
    color: [#primary_subtle],
    size: [#large],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.component
let make = () => {
  let requestDeviceGeolocation = GeolocationProvider.useRequestDeviceGeolocation()
  let {setDeviceGeolocation} = GeolocationProvider.useDeviceGeolocationApi()
  <StoryButton
    color=#primary_subtle
    size=#large
    label="Get GPS Location"
    onPress={() =>
      requestDeviceGeolocation()
      ->Promise.thenResolve(result =>
        switch result {
        | GeolocationDevice.Granted({location: Some(location)}) =>
          setDeviceGeolocation(Some(location))
        | _ => ()
        }
      )
      ->ignore}
  >
    <BadgeUi.ButtonText>{React.string("Get GPS Location")}</BadgeUi.ButtonText>
  </StoryButton>
}

let default = make
