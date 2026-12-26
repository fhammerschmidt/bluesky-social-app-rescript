module Style = NativeStyle

type props = {post: RescriptAtproto.PostView.t}

let \"BackdatedPostIndicator" = React.component(({post}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate, i18n} = Lingui.useLingui()
  let control = DraftUi.usePromptControl()
  let indexedAt = Date.fromString(RescriptAtproto.PostView.indexedAt(post))
  let record = RescriptAtproto.PostView.record(post)
  let createdAt = switch LexiconBindings.asType(ExpandedPostDetailsUi.postSchema, record) {
  | Nullable.Value(record) => Date.fromString(record.createdAt)
  | _ => Date.fromString(RescriptAtproto.PostView.indexedAt(post))
  }
  let isBackdated = Date.getTime(indexedAt) - Date.getTime(createdAt) > 86400000.0
  if !isBackdated {
    React.null
  } else {
    <>
      <ExpandedPostDetailsUi.ArchiveButton
        label={translate(Lingui.msgTag`Archived post`)}
        accessibilityHint={translate(
          Lingui.msgTag`Shows information about when this post was created`,
        )}
        onPress={event => {
          NativeEvents.preventGestureDefault(event)
          NativeEvents.stopGesturePropagation(event)
          BadgeUi.openDialog(control)
        }}
      >
        {({hovered, pressed}) =>
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.roundedFull,
              Style.Object(theme.atoms.bg_contrast_25),
              hovered || pressed ? Style.Object(RescriptUi.bgContrast50(theme.atoms)) : Style.False,
              Style.Object(
                dict{
                  "gap": JsValue.toUnknown(3),
                  "paddingHorizontal": JsValue.toUnknown(6),
                  "paddingVertical": JsValue.toUnknown(3),
                },
              ),
            ])}
          >
            {React.jsx(
              SvgIconCalendar.\"CalendarClock_Stroke2_Corner0_Rounded",
              dict{
                "fill": JsValue.toUnknown(RescriptUi.yellow(theme.palette)),
                "size": JsValue.toUnknown("sm"),
                "aria-hidden": JsValue.toUnknown(true),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textXs,
                RescriptUi.fontSemiBold,
                RescriptUi.leadingTight,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(
                Lingui.msgTag`Archived from ${Lingui.Text(
                  ExpandedPostDetailsUi.niceDateWithStyle(i18n, createdAt, #medium),
                )}`,
              )}
            </RescriptUi.Text>
          </NativeView>}
      </ExpandedPostDetailsUi.ArchiveButton>
      <DraftUi.Prompt.Outer control>
        <DraftUi.Prompt.Content>
          <DraftUi.Prompt.Title>{Lingui.trans(Lingui.msgTag`Archived post`)}</DraftUi.Prompt.Title>
          <DraftUi.Prompt.Description>
            {Lingui.transWithComponents(
              Lingui.msgTag`This post claims to have been created on <0>${Lingui.Text(
                ExpandedPostDetailsUi.niceDate(i18n, createdAt),
              )}</0>, but was first seen by Bluesky on <1>${Lingui.Text(
                ExpandedPostDetailsUi.niceDate(i18n, indexedAt),
              )}</1>.`,
              dict{
                "0": <ExpandedPostDetailsUi.BoldNativeText
                  style={Style.Array([RescriptUi.fontSemiBold])}
                />,
                "1": <ExpandedPostDetailsUi.BoldNativeText
                  style={Style.Array([RescriptUi.fontSemiBold])}
                />,
              },
            )}
          </DraftUi.Prompt.Description>
          <DraftUi.Prompt.Description>
            {Lingui.trans(
              Lingui.msgTag`Bluesky cannot confirm the authenticity of the claimed date.`,
            )}
          </DraftUi.Prompt.Description>
        </DraftUi.Prompt.Content>
        <DraftUi.Prompt.Actions>
          <DraftUi.Prompt.Action cta={translate(Lingui.msgTag`Okay`)} onPress={() => ()} />
        </DraftUi.Prompt.Actions>
      </DraftUi.Prompt.Outer>
    </>
  }
})

let make = \"BackdatedPostIndicator"
