module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {profile: Profile.view, moderation: Profile.decision, disableTaps?: bool}

module NewskieDialog = {
  type props = {profile: Profile.view, disabled: option<bool>}

  @module("#/components/dialogs/NewskieDialog")
  external make: React.component<props> = "NewskieDialog"
}

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isNative: bool = "IS_NATIVE"

let make = React.component(({profile, moderation, ?disableTaps}: props) => {
  let theme = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let handle = profile->Profile.handle
  let invalidHandle = Handles.isInvalidHandle(handle)
  let viewer = profile->Profile.viewer->Nullable.toOption
  let blockHide =
    viewer->Option.mapOr(false, viewer =>
      Bindings.JsValue.isTruthy(viewer->Profile.blocking) ||
      Bindings.JsValue.isTruthy(viewer->Profile.blockedBy)
    )
  let pronouns = profile->Profile.pronouns->Option.map(String.trim)
  let showPronouns =
    Bindings.JsValue.isTruthy(pronouns) &&
    !blockHide &&
    !(moderation->Profile.ui("profileView")->Profile.blur)
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.gapSm,
      RescriptUi.alignCenter,
      Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown("100%")}),
    ])}
    pointerEvents={Bindings.JsValue.isTruthy(disableTaps) ? #none : isIos ? #auto : #"box-none"}
  >
    <NewskieDialog profile disabled=disableTaps />
    {viewer->Option.mapOr(false, viewer => Bindings.JsValue.isTruthy(viewer->Profile.followedBy)) &&
      !blockHide
      ? <Bindings.NativeView
          style={Style.Array([
            Style.Object(theme.atoms->RescriptUi.bgContrast50),
            RescriptUi.roundedXs,
            RescriptUi.pxSm,
            RescriptUi.pyXs,
          ])}
        >
          <RescriptUi.Text style={Style.Array([Style.Object(theme.atoms.text), RescriptUi.textSm])}>
            {Lingui.trans(Lingui.msgTag`Follows you`)}
          </RescriptUi.Text>
        </Bindings.NativeView>
      : Bindings.ReactElements.undefined}
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.flexShrink,
        RescriptUi.alignCenter,
        Style.Object(dict{"gap": Bindings.JsValue.toUnknown(10)}),
      ])}
    >
      <RescriptUi.Text
        emoji=true
        numberOfLines=1.
        style={Style.Array([
          RescriptUi.flexShrink,
          invalidHandle
            ? Style.Array([
                RescriptUi.border,
                RescriptUi.textXs,
                RescriptUi.pxSm,
                RescriptUi.pyXs,
                RescriptUi.roundedXs,
                Style.Object(
                  dict{
                    "borderColor": Bindings.JsValue.toUnknown(
                      theme.palette->RescriptUi.contrast200,
                    ),
                  },
                ),
              ])
            : Style.Array([
                RescriptUi.textMd,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text_contrast_medium),
              ]),
          RescriptUi.web(
            Style.Object(
              dict{
                "wordBreak": Bindings.JsValue.toUnknown("break-all"),
                "direction": Bindings.JsValue.toUnknown("ltr"),
                "unicodeBidi": Bindings.JsValue.toUnknown("isolate"),
              },
            ),
          ),
        ])}
      >
        {React.string(
          invalidHandle
            ? l(Lingui.msgTag`⚠Invalid Handle`)
            : Handles.sanitizeHandle(handle, Some("@"), Some(isNative)),
        )}
      </RescriptUi.Text>
      {showPronouns
        ? <RescriptUi.Text
            emoji=true
            numberOfLines=1.
            testID="profileHeaderPronouns"
            style={Style.Array([
              RescriptUi.flexShrink0,
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              Style.Object(
                dict{"color": Bindings.JsValue.toUnknown(theme.palette->RescriptUi.contrast600)},
              ),
              RescriptUi.web(
                Style.Object(dict{"unicodeBidi": Bindings.JsValue.toUnknown("isolate")}),
              ),
            ])}
          >
            {React.string(pronouns->Option.getOr(""))}
          </RescriptUi.Text>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let \"ProfileHeaderHandle" = make
