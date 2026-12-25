module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module DialogUi = ModerationDialogUi
module Cause = UseModerationCauseDescription

type props = {control: BadgeUi.dialogControl, modcause?: Cause.cause}
@get external rawCause: props => Nullable.t<Cause.cause> = "modcause"
@get external listUri: Cause.sourceList => string = "uri"
@get external sourceDid: Cause.source => option<string> = "did"
@module("#/env") external isNative: bool = "IS_NATIVE"
@unboxed type gutter = Pixels(float) | @as("base") Base
@module("#/alf") external useGutters: array<gutter> => Style.t = "useGutters"

let describeCause = (
  cause: option<Cause.cause>,
  desc: Cause.description,
  translate,
  t: RescriptUi.theme,
  currentDid,
) => {
  switch cause {
  | None => (
      translate(Lingui.msgTag`Content Warning`),
      React.string(
        translate(Lingui.msgTag`Moderator has chosen to set a general warning on the content.`),
      ),
    )
  | Some(cause) =>
    switch cause.kind {
    | "blocking" =>
      if cause.source.kind == "list" {
        let list = cause.source.list
        (
          translate(Lingui.msgTag`User Blocked by List`),
          Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`This user is included in the <0>${Lingui.Text(
                list.name,
              )}</0> list which you have blocked.`,
            }),
            dict{
              "0": <DialogUi.InlineLinkText
                label=list.name
                to={UrlHelpers.listUriToHref(listUri(list))}
                style={Style.Array([RescriptUi.textSm])}
              />,
            },
          ),
        )
      } else {
        (
          translate(Lingui.msgTag`User Blocked`),
          React.string(
            translate(Lingui.msgTag`You have blocked this user. You cannot view their content.`),
          ),
        )
      }
    | "blocked-by" => (
        translate(Lingui.msgTag`User Blocks You`),
        React.string(
          translate(Lingui.msgTag`This user has blocked you. You cannot view their content.`),
        ),
      )
    | "block-other" => (
        translate(Lingui.msgTag`Content Not Available`),
        React.string(
          translate(
            Lingui.msgTag`This content is not available because one of the users involved has blocked the other.`,
          ),
        ),
      )
    | "muted" =>
      if cause.source.kind == "list" {
        let list = cause.source.list
        (
          translate(Lingui.msgTag`Account Muted by List`),
          Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`This user is included in the <0>${Lingui.Text(
                list.name,
              )}</0> list which you have muted.`,
            }),
            dict{
              "0": <DialogUi.InlineLinkText
                label=list.name
                to={UrlHelpers.listUriToHref(listUri(list))}
                style={Style.Array([RescriptUi.textSm])}
              />,
            },
          ),
        )
      } else {
        (
          translate(Lingui.msgTag`Account Muted`),
          React.string(translate(Lingui.msgTag`You have muted this account.`)),
        )
      }
    | "mute-word" => (
        translate(Lingui.msgTag`Post Hidden by Muted Word`),
        React.string(
          translate(Lingui.msgTag`You've chosen to hide a word or tag within this post.`),
        ),
      )
    | "hidden" => (
        translate(Lingui.msgTag`Post Hidden by You`),
        React.string(translate(Lingui.msgTag`You have hidden this post.`)),
      )
    | "reply-hidden" =>
      if currentDid === sourceDid(cause.source) {
        (
          translate(Lingui.msgTag`Reply Hidden by You`),
          React.string(translate(Lingui.msgTag`You hid this reply.`)),
        )
      } else {
        (
          translate(Lingui.msgTag`Reply Hidden by Thread Author`),
          React.string(translate(Lingui.msgTag`The author of this thread has hidden this reply.`)),
        )
      }
    | "label" => (
        desc.name,
        <RescriptUi.Text
          emoji=true
          style={Style.Array([
            Style.Object(t.atoms.text),
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
          ])}
        >
          {React.string(desc.description)}
        </RescriptUi.Text>,
      )
    | _ => ("", React.string(""))
    }
  }
}

let \"ModerationDetailsDialogInner" = React.component((props: props) => {
  let t = RescriptUi.useTheme()
  let xGutters = useGutters([Pixels(0.0), Base])
  let {translate} = Lingui.useLingui()
  let cause = rawCause(props)
  let desc = Cause.useModerationCauseDescription(cause)
  let currentDid = DialogUi.currentDid()
  let timeDiff = UseTimeAgo.useGetTimeAgo(Some({future: true}))
  let (isAppealing, setIsAppealing) = Bindings.ReactState.useBoolState(false)
  let {gtPhone} = DialogUi.useBreakpoints()
  let control = props.control
  let modcause = Nullable.toOption(cause)
  // Appeal only non-self labels on content belonging to the current account.
  let canAppeal = switch (modcause, currentDid) {
  | (Some(cause), Some(did)) if cause.kind == "label" =>
    cause.label.src != did &&
      (cause.label.uri == did || String.startsWith(cause.label.uri, `at://${did}/`))
  | _ => false
  }
  let (name, description) = describeCause(modcause, desc, translate, t, currentDid)
  let sourceName = switch desc.source {
  | Some(source) if JsValue.isTruthy(source) => source
  | _ =>
    switch desc.sourceDisplayName {
    | Some(displayName) if JsValue.isTruthy(displayName) => displayName
    | _ => translate(Lingui.msgTag`an unknown labeler`)
    }
  }
  let webWidth = RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(460)}))
  switch modcause {
  | Some(cause) if isAppealing && cause.kind == "label" =>
    <DialogUi.ScrollableInner label={translate(Lingui.msgTag`Appeal label`)} style=webWidth>
      <AppealForm label=cause.label control onPressBack={() => setIsAppealing(false)} />
      <DialogUi.Close />
    </DialogUi.ScrollableInner>
  | _ =>
    <DialogUi.ScrollableInner
      label={translate(Lingui.msgTag`Moderation details`)}
      contentContainerStyle={Style.Object(
        dict{
          "paddingLeft": JsValue.toUnknown(0),
          "paddingRight": JsValue.toUnknown(0),
          "paddingBottom": JsValue.toUnknown(0),
        },
      )}
      style=webWidth
    >
      <Bindings.NativeView style={Style.Array([xGutters, RescriptUi.pbLg])}>
        <RescriptUi.Text
          emoji=true
          style={Style.Array([
            Style.Object(t.atoms.text),
            RescriptUi.text2xl,
            RescriptUi.fontBold,
            RescriptUi.mbSm,
          ])}
        >
          {React.string(name)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            Style.Object(t.atoms.text),
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
          ])}
        >
          {description}
        </RescriptUi.Text>
        {canAppeal
          ? <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.flexWrap,
                RescriptUi.gapSm,
                RescriptUi.ptMd,
                RescriptUi.pbXs,
                RescriptUi.mtMd,
                RescriptUi.borderT,
                Style.Object(t.atoms.border_contrast_low),
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  Style.Object(t.atoms.text_contrast_medium),
                  gtPhone ? RescriptUi.flex1 : RescriptUi.wFull,
                ])}
              >
                {Lingui.trans(
                  Lingui.msgTag`You may appeal these labels if you feel they were placed in error.`,
                )}
              </RescriptUi.Text>
              <DialogUi.Button
                variant=#solid
                color=#primary_subtle
                size=#small
                label={translate(Lingui.msgTag`Appeal this label`)}
                style={Style.Array([gtPhone ? Style.Undefined : RescriptUi.wFull])}
                onPress={() => setIsAppealing(true)}
              >
                <DialogUi.ButtonText>{Lingui.trans(Lingui.msgTag`Appeal`)}</DialogUi.ButtonText>
              </DialogUi.Button>
            </Bindings.NativeView>
          : Bindings.ReactElements.falseNode}
        {JsValue.isTruthy(desc.isSubjectAccount)
          ? <DialogUi.Admonition kind=#info style={Style.Array([RescriptUi.mtMd])}>
              {Lingui.trans(
                Lingui.msgTag`This label was applied to the entire user account and will appear on all posts.`,
              )}
            </DialogUi.Admonition>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      {switch modcause {
      | Some(cause) if cause.kind == "label" =>
        let label = cause.label
        <Bindings.NativeView
          style={Style.Array([
            xGutters,
            RescriptUi.pyMd,
            RescriptUi.borderT,
            !isNative ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
            Style.Object(t.atoms.border_contrast_low),
            Style.Object(
              dict{
                "borderBottomLeftRadius": JsValue.toUnknown(RescriptUi.roundedMdRadius),
                "borderBottomRightRadius": JsValue.toUnknown(RescriptUi.roundedMdRadius),
              },
            ),
          ])}
        >
          {cause.source.kind == "user"
            ? <RescriptUi.Text
                style={Style.Array([
                  Style.Object(t.atoms.text),
                  RescriptUi.textMd,
                  RescriptUi.leadingSnug,
                ])}
              >
                {Lingui.trans(Lingui.msgTag`This label was applied by the author.`)}
              </RescriptUi.Text>
            : <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flexRow,
                  RescriptUi.justifyBetween,
                  RescriptUi.gapXl,
                  Style.Object(dict{"paddingBottom": JsValue.toUnknown(1)}),
                ])}
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.flex1,
                    RescriptUi.leadingSnug,
                    Style.Object(t.atoms.text_contrast_medium),
                  ])}
                  numberOfLines=1.0
                >
                  {Lingui.transWithComponents(
                    Lingui.msg({
                      message: Lingui.macroTemplate`Source: <0>${Lingui.Text(sourceName)}</0>`,
                    }),
                    dict{
                      "0": <DialogUi.InlineLinkText
                        label=sourceName
                        to={DialogUi.makeProfileLink({did: label.src, handle: ""})}
                        onPress={() => BadgeUi.close(control)}
                      />,
                    },
                  )}
                </RescriptUi.Text>
                {switch DialogUi.expiration(label) {
                | Some(exp) if JsValue.isTruthy(exp) =>
                  <Bindings.NativeView>
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.leadingSnug,
                        RescriptUi.textSm,
                        RescriptUi.italic,
                        Style.Object(t.atoms.text_contrast_medium),
                      ])}
                    >
                      {Lingui.trans(
                        Lingui.msgTag`Expires in ${Lingui.Text(
                          timeDiff(UseTimeAgo.Number(Date.now()), Text(exp), Nullable.undefined),
                        )}`,
                      )}
                    </RescriptUi.Text>
                  </Bindings.NativeView>
                | _ => React.null
                }}
              </Bindings.NativeView>}
        </Bindings.NativeView>
      | _ => Bindings.ReactElements.falseNode
      }}
      {isNative
        ? <Bindings.NativeView style={Style.Object(dict{"height": JsValue.toUnknown(40)})} />
        : Bindings.ReactElements.falseNode}
      <DialogUi.Close />
    </DialogUi.ScrollableInner>
  }
})

let \"ModerationDetailsDialog" = React.component((props: props) =>
  <BadgeUi.DialogOuter control=props.control nativeOptions={{preventExpansion: true}}>
    <DialogUi.Handle />
    {React.jsx(\"ModerationDetailsDialogInner", props)}
  </BadgeUi.DialogOuter>
)

type dialogHook = unit => BadgeUi.dialogControl
@module("#/components/Dialog") external rawDialogHook: dialogHook = "useDialogControl"
let useModerationDetailsDialogControl = rawDialogHook
let make = \"ModerationDetailsDialog"
