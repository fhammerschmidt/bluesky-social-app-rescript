module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module U = DmProfilePickerUi

let \"ProfileCardSkeleton" = (_: dict<unknown>) =>
  <View
    style={Style.Array([
      Ui.flex1,
      DmRequestListUi.pyMd,
      DmRequestListUi.pxLg,
      Ui.gapMd,
      Ui.alignCenter,
      Ui.flexRow,
    ])}
  >
    <U.AvatarPlaceholder size=42. />
    {React.jsx(U.NameAndHandlePlaceholder.make, dict{})}
  </View>

let \"ProfileCardSkeleton" = React.component(\"ProfileCardSkeleton")
