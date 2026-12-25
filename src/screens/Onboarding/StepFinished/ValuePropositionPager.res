module U = ValuePropositionPagerShared
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Pager = Bindings.NativePager
module Image = Bindings.ExpoImage.AccessibleAsset
module Avatar = Bindings.ExpoImage.AccessibleString

type props = U.props

module Page = {
  type props = {page: int, image: U.asset, avatarUri: option<string>}

  let make = React.component(({page, image, avatarUri}: props) => {
    let {translate: l} = Lingui.useLingui()
    let t = Ui.useTheme()
    let {title, description, alt} = U.useValuePropText(page)
    <View key={Int.toString(page)}>
      <View style={U.pictureStyle()}>
        <Image
          source=image
          style={Style.Array([Ui.wFull, U.aspectSquare])}
          alt
          accessibilityIgnoresInvertColors=false
          useAppleWebpCodec=true
        />
        {page == 1
          ? <Avatar
              source=avatarUri
              style={U.avatarStyle()}
              accessibilityIgnoresInvertColors=true
              useAppleWebpCodec=true
              alt={l(Lingui.msgTag`Your profile picture`)}
            />
          : React.null}
      </View>
      <View style={Style.Array([U.mt4xl, U.gap2xl, U.pxXl, Ui.alignCenter])}>
        {U.dots(page)}
        <View style={Style.Array([Ui.gapSm])}>
          <Ui.Text style={U.textStyle()}>{React.string(title)}</Ui.Text>
          <Ui.Text style={U.descriptionStyle(t)}>{React.string(description)}</Ui.Text>
        </View>
      </View>
    </View>
  })
}

let \"ValuePropositionPager" = React.component(({step, setStep, ?avatarUri}: props) => {
  let t = Ui.useTheme()
  let (activePage, setActivePage) = Bindings.ReactState.useIntState(step)
  let pagerRef = React.useRef(Null.null)
  if step != activePage {
    setActivePage(step)
  }
  React.useEffect1(() => {
    switch pagerRef.current {
    | Null.Value(pager) => pager->Pager.setPage(step)
    | _ => ()
    }
    None
  }, [step])
  let images = U.images(t)
  <View
    style={Style.Array([
      U.hFull,
      Style.Object(dict{"marginHorizontal": V.toUnknown(U.spaceXl *. -1.)}),
    ])}
  >
    <Pager
      ref=pagerRef
      style={Style.Array([Ui.flex1])}
      initialPage=step
      onPageSelected={event => {
        let page = event.nativeEvent.position
        if step != page {
          setActivePage(page)
          setStep(page)
        }
      }}
    >
      {React.array(
        [0, 1, 2]->Array.map(page =>
          <Page key={Int.toString(page)} page image={images->Array.getUnsafe(page)} avatarUri />
        ),
      )}
    </Pager>
  </View>
})

let make = \"ValuePropositionPager"
