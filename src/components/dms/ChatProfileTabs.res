module Ui = RescriptUi
module Style = Bindings.NativeStyle
module U = DmProfilePickerUi
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Animation = Bindings.Reanimated
type props = {testID?: string, profiles: array<Profile.view>, onRemove?: string => unit}

module Tab = {
  type props = {
    testID: option<string>,
    index: int,
    profile: Profile.view,
    total: int,
    onRemove: option<string => unit>,
  }

  let make = ({testID, index, profile, total, onRemove}: props) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    let moderationOpts = DmInfoPanelUi.useModerationOpts()
    let moderation = U.moderateNullable(profile, moderationOpts)
    let name = profile->U.displayName->Nullable.toOption
    let displayName = DisplayNames.sanitizeDisplayName(
      switch name {
      | Some(name) if name !== "" => name
      | _ => Handles.sanitizeHandle(DmInfoPanelUi.handle(profile), None, None)
      },
      Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
    )
    let isLabeler =
      profile
      ->DmInfoPanelUi.associated
      ->Nullable.toOption
      ->Option.map(associated => associated.labeler)
      ->Option.getOr(false)
    let onPressItem = React.useCallback1(did => onRemove->Option.forEach(f => f(did)), [onRemove])
    React.jsxs(
      Bindings.NativeView.raw,
      dict{
        "testID": JsValue.toUnknown(
          `${testID->Option.getOr("undefined")}-selector-${profile->Profile.did}`,
        ),
        "style": JsValue.toUnknown(
          Style.Array([
            Ui.flexRow,
            Ui.alignCenter,
            Ui.border,
            Ui.justifyCenter,
            U.roundedLg,
            isLabeler ? U.plSm : Ui.plXs,
            Ui.prSm,
            U.pyXs,
            Style.Object(t.atoms.border_contrast_low),
            Style.Object(t.atoms.bg),
            index == 0 ? U.mlLg : index == total - 1 ? U.mrLg : Style.Null,
          ]),
        ),
        "children": JsValue.toUnknown(
          React.array([
            switch moderationOpts {
            | Nullable.Value(moderationOpts) =>
              <>
                <U.Avatar profile moderationOpts size=24. disabledPreview=true />
                <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.maxWFull, U.mlXs])}>
                  <Ui.Text
                    emoji=true
                    style={Style.Array([
                      Ui.textSm,
                      U.fontNormal,
                      Ui.leadingSnug,
                      Ui.selfStart,
                      Ui.flexShrink,
                      Style.Object(t.atoms.text),
                    ])}
                    numberOfLines=1.
                  >
                    {React.string(displayName)}
                  </Ui.Text>
                </View>
              </>
            | _ =>
              <>
                <U.AvatarPlaceholder size=24. />
                {React.jsx(U.NamePlaceholder.make, dict{})}
              </>
            },
            <U.TabButton
              hitSlop=Ui.hitSlop10
              label={l(Lingui.msgTag`Remove ${Lingui.Text(displayName)} from group chat`)}
              style={Style.Array([U.mlXs])}
              onPress={() => onPressItem(profile->Profile.did)}
            >
              {({hovered, pressed, focused}) =>
                React.jsx(
                  SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
                  dict{
                    "size": JsValue.toUnknown("sm"),
                    "style": JsValue.toUnknown([
                      hovered || pressed || focused ? t.atoms.text : t.atoms.text_contrast_high,
                    ]),
                  },
                )}
            </U.TabButton>,
          ]),
        ),
      },
    )
  }

  let make = React.component(make)
}

let \"ChatProfileTabs" = ({?testID, profiles, ?onRemove}: props) => {
  let t = Ui.useTheme()
  let scrollElRef = Animation.useAnimatedRef()
  let contentSize = Animation.useSharedValue(0.)
  let scrollX = Animation.useSharedValue(0.)
  React.useEffect2(() => {
    U.requestAnimationFrame(() =>
      switch scrollElRef.current {
      | Nullable.Value(scrollView) => scrollView->Animation.scrollToEnd({animated: true})
      | _ => ()
      }
    )->ignore
    None
  }, (profiles, scrollElRef))
  React.jsx(
    Bindings.NativeView.raw,
    dict{
      "testID": JsValue.toUnknown(testID),
      "accessibilityRole": JsValue.toUnknown("list"),
      "style": JsValue.toUnknown([t.atoms.bg]),
      "children": JsValue.toUnknown(
        <U.DraggableScrollView
          ref=scrollElRef
          testID={`${testID->Option.getOr("undefined")}-selector`}
          horizontal=true
          showsHorizontalScrollIndicator=false
          onScroll={e => scrollX->Animation.set(U.round(e.nativeEvent["contentOffset"]["x"]))}
        >
          <U.AnimatedView
            style={Style.Array([Ui.flexRow, U.flexGrow, Ui.gapSm, Ui.alignCenter, Ui.justifyStart])}
            onLayout={e => contentSize->Animation.set(e.nativeEvent["layout"].width)}
          >
            {React.array(
              profiles->Array.mapWithIndex((profile, index) =>
                React.jsxKeyed(
                  Tab.make,
                  {testID, index, profile, total: profiles->Array.length, onRemove},
                  ~key=profile->Profile.did,
                  (),
                )
              ),
            )}
          </U.AnimatedView>
        </U.DraggableScrollView>,
      ),
    },
  )
}

let \"ChatProfileTabs" = React.component(\"ChatProfileTabs")
