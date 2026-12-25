module AtUri = RescriptAtproto.AtUri
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type props = {report: BskyRecordSnapshot.report, uri: AtUri.t, allowReportRecordSnapshot?: bool}

let shouldSnapshot = (props: props, isLoading, available) =>
  props.allowReportRecordSnapshot->Option.getOr(false) &&
  !isLoading &&
  !available &&
  BskyRecordSnapshot.canShowBskyRecordSnapshot(props.uri, props.report)

let link = (screen, uri, available) =>
  available
    ? Some(
        PreviewContent.Route({
          screen,
          params: dict{
            "name": Bindings.JsValue.toUnknown(AtUri.host(uri)),
            "rkey": Bindings.JsValue.toUnknown(AtUri.rkey(uri)),
          },
        }),
      )
    : None

let moderationUi = moderation =>
  moderation
  ->Nullable.toOption
  ->Option.map(value => Profile.ui(value, "contentView"))
  ->Nullable.fromOption

let descriptionContent = (available, unavailable, description) =>
  if !available {
    <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(unavailable)}
    </RescriptUi.Text>
  } else if Bindings.JsValue.isTruthy(description) {
    <RescriptUi.Text emoji=true numberOfLines=3.0 style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.nullableTextMsgTag`Description: “${description}”`)}
    </RescriptUi.Text>
  } else {
    Bindings.ReactElements.undefined
  }
