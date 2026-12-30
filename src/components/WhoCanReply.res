module Style = NativeStyle
module Post = RescriptAtproto.PostView
module Graph = RescriptAtproto.Graph
module Gate = ThreadgateTypes

let atom = name => Alf.atoms->Dict.getUnsafe(name)
type permission = Open | Closed | Limited

let permission = settings =>
  switch settings {
  | [Gate.Everybody(_)] => Open
  | [Gate.Nobody(_)] => Closed
  | _ => Limited
  }

let rootUri = post =>
  switch LexiconBindings.asType(PostPresentationUi.postSchema, Post.record(post)) {
  | Nullable.Value(record) =>
    switch record.reply {
    | Nullable.Value(reply) =>
      switch reply.root {
      | Nullable.Value(root) => root.uri
      | _ => Post.uri(post)
      }
    | _ => Post.uri(post)
    }
  | _ => Post.uri(post)
  }

module Icon = {
  @react.component
  let make = (~color, ~width=?, ~settings) => {
    let everybody = settings->Array.every(setting =>
      switch setting {
      | Gate.Everybody(_) => true
      | _ => false
      }
    )
    let nobody = settings->Array.some(setting =>
      switch setting {
      | Gate.Nobody(_) => true
      | _ => false
      }
    )
    let icon = if everybody {
      SvgIconEarth.\"Earth_Stroke2_Corner0_Rounded"
    } else if nobody {
      SvgIconCircle.\"CircleBanSign_Stroke2_Corner0_Rounded"
    } else {
      SvgIconGroup3.\"Group3_Stroke2_Corner0_Rounded"
    }
    React.jsx(icon, dict{"fill": JsValue.toUnknown(color), "width": JsValue.toUnknown(width)})
  }
}

module Separator = {
  @react.component
  let make = (~index, ~length) =>
    if length < 2 || index === length - 1 {
      React.null
    } else if index === length - 2 {
      <>
        {React.string(length > 2 ? "," : "")}
        {React.string(" ")}
        {Lingui.trans(Lingui.msgTag`and`)}
        {React.string(" ")}
      </>
    } else {
      React.string(", ")
    }
}

module Rule = {
  @react.component
  let make = (~rule, ~post, ~lists) => {
    let author = PostModeration.author(post)
    let linkStyle = Style.Array([atom("text_sm"), atom("leading_snug")])
    switch rule {
    | Gate.Mention(_) => Lingui.trans(Lingui.msgTag`mentioned users`)
    | Followers(_) =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroTemplate`users following <0>@${Lingui.Text(
            ProfileModeration.handle(author),
          )}</0>`,
        }),
        dict{
          "0": <Link.InlineText
            label={`@${ProfileModeration.handle(author)}`}
            to={Link.Path(PostUi.makeProfileLink(author, []))}
            style=linkStyle
          >
            {React.null}
          </Link.InlineText>,
        },
      )
    | Following(_) =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroTemplate`users followed by <0>@${Lingui.Text(
            ProfileModeration.handle(author),
          )}</0>`,
        }),
        dict{
          "0": <Link.InlineText
            label={`@${ProfileModeration.handle(author)}`}
            to={Link.Path(PostUi.makeProfileLink(author, []))}
            style=linkStyle
          >
            {React.null}
          </Link.InlineText>,
        },
      )
    | List({list}) =>
      switch lists->Option.flatMap(lists =>
        lists->Array.find(value => Graph.listUri(value) === list)
      ) {
      | Some(list) =>
        let parsed = RescriptAtproto.AtUri.make(Graph.listUri(list))
        Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`<0>${Lingui.Text(Graph.listName(list))}</0> members`,
          }),
          dict{
            "0": <Link.InlineText
              label={Graph.listName(list)}
              to={Link.Path(
                ProfileListMenuUi.makeListLink(
                  RescriptAtproto.AtUri.host(parsed),
                  RescriptAtproto.AtUri.rkey(parsed),
                ),
              )}
              style=linkStyle
            >
              {React.null}
            </Link.InlineText>,
          },
        )
      | None => ReactElements.undefined
      }
    | Everybody(_) | Nobody(_) => ReactElements.undefined
    }
  }
}

module Rules = {
  @react.component
  let make = (~post, ~settings, ~embeddingDisabled) => {
    let theme = Alf.useTheme(None)
    let lists =
      PostPresentationUi.threadgate(post)->Nullable.toOption->Option.flatMap(view => view.lists)
    let textStyle = Style.Array([
      atom("text_sm"),
      atom("leading_snug"),
      atom("flex_wrap"),
      Style.Object(theme.atoms.text_contrast_medium),
    ])
    <>
      <Typography style=textStyle>
        {switch settings->Array.get(0) {
        | None =>
          Lingui.trans(
            Lingui.msgTag`This post has an unknown type of threadgate on it. Your app may be out of date.`,
          )
        | Some(Gate.Everybody(_)) => Lingui.trans(Lingui.msgTag`Everybody can reply to this post.`)
        | Some(Nobody(_)) => Lingui.trans(Lingui.msgTag`Replies to this post are disabled.`)
        | Some(_) =>
          Lingui.trans(
            Lingui.msg({
              message: Lingui.macroElementTemplate`Only ${Lingui.Element(
                React.array(
                  settings->Array.mapWithIndex((rule, index) =>
                    <React.Fragment key={`rule-${Int.toString(index)}`}>
                      <Rule rule post lists />
                      <Separator index length={settings->Array.length} />
                    </React.Fragment>
                  ),
                ),
              )} can reply.`,
            }),
          )
        }}
        {React.string(" ")}
      </Typography>
      {embeddingDisabled
        ? <Typography style=textStyle>
            {Lingui.trans(Lingui.msgTag`No one but the author can quote this post.`)}
          </Typography>
        : ReactElements.falseNode}
    </>
  }
}

module InfoDialog = {
  @react.component
  let make = (~control, ~post, ~settings, ~embeddingDisabled) => {
    let {translate: l} = Lingui.useLingui()
    <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
      <Dialog.HandleView />
      <Dialog.ScrollableInnerView
        label={l(Lingui.msgTag`Dialog: adjust who can interact with this post`)}
        style=?{Alf.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))}
      >
        <NativeView style={Style.Array([atom("gap_sm")])}>
          <Typography style={Style.Array([atom("font_semi_bold"), atom("text_xl"), atom("pb_sm")])}>
            {Lingui.trans(Lingui.msgTag`Who can interact with this post?`)}
          </Typography>
          <Rules post settings embeddingDisabled />
        </NativeView>
        {AppEnv.isNative
          ? <Button
              label={l(Lingui.msgTag`Close`)}
              onPress={_ => DialogTypes.closeControl(control)}
              size=#small
              variant=#solid
              color=#secondary
              style={Style.Array([atom("mt_5xl")])}
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Close`)}</Button.Text>
            </Button>
          : ReactElements.falseNode}
        <Dialog.CloseView />
      </Dialog.ScrollableInnerView>
    </Dialog.OuterView>
  }
}

type props = {post: Post.t, isThreadAuthor: bool, style?: Style.t, plain?: bool}

@react.componentWithProps
let make = ({post, isThreadAuthor, ?style, ?plain}: props) => {
  let plain = plain->Option.getOr(false)
  let theme = Alf.useTheme(None)
  let analytics = Analytics.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let infoDialogControl = Dialog.useDialogControl()
  let editDialogControl = Dialog.useDialogControl()
  let root = rootUri(post)
  let threadgate = PostPresentationUi.threadgate(post)
  let settings = React.useMemo1(
    () => ThreadgatePolicy.threadgateViewToAllowUISetting(threadgate),
    [threadgate],
  )
  let prefetchPostInteractionSettings = PostInteractionSettingsDialog.usePrefetchPostInteractionSettings({
    postUri: Post.uri(post),
    rootPostUri: root,
  })
  let prefetchPromise = React.useRef(Promise.resolve())
  let prefetch = () => prefetchPromise.current = prefetchPostInteractionSettings()
  let permission = permission(settings)
  let description = switch permission {
  | Open => plain ? l(Lingui.msgTag`Anyone can reply`) : l(Lingui.msgTag`Everybody can reply`)
  | Closed => l(Lingui.msgTag`Replies disabled`)
  | Limited => plain ? l(Lingui.msgTag`Some can reply`) : l(Lingui.msgTag`Some people can reply`)
  }
  let onPressOpen = _ => {
    if AppEnv.isNative && NativeApi.Keyboard.isVisible() {
      NativeApi.Keyboard.dismiss()
    }
    if isThreadAuthor {
      Analytics.metricEvent(
        analytics :> Analytics.baseContext,
        MetricEvent.threadClickEditOwnThreadgate,
        {},
        None,
      )
      JsPromise.race([
        prefetchPromise.current,
        Promise.make((resolve, _) => Timer.setTimeout(resolve, 200.)->ignore),
      ])
      ->JsPromise.finallyDo(() => DialogTypes.openControl(editDialogControl))
      ->ignore
    } else {
      Analytics.metricEvent(
        analytics :> Analytics.baseContext,
        MetricEvent.threadClickViewSomeoneElsesThreadgate,
        {},
        None,
      )
      DialogTypes.openControl(infoDialogControl)
    }
  }
  if plain && permission === Open && !isThreadAuthor {
    React.null
  } else {
    <>
      <Button.Render
        label={isThreadAuthor
          ? l(Lingui.msgTag`Edit who can reply`)
          : l(Lingui.msgTag`Who can reply`)}
        onPress=onPressOpen
        onHoverIn=?{isThreadAuthor && AppEnv.isWeb ? Some(_ => prefetch()) : None}
        onPressIn=?{isThreadAuthor && !AppEnv.isWeb ? Some(_ => prefetch()) : None}
        hitSlop=RescriptUi.hitSlop10Input
      >
        {ReactElements.RenderChild.renderer(({hovered, focused, pressed}: Button.context) => {
          let active = hovered || focused || pressed
          let plainColor = if AppEnv.isWeb && active {
            theme.scheme === #dark ? theme.palette.primary_600 : theme.palette.primary_500
          } else if isThreadAuthor {
            RescriptUi.color(theme.atoms.text)
          } else {
            RescriptUi.color(theme.atoms.text_contrast_medium)
          }
          <NativeView
            style={Style.Array([
              atom("flex_row"),
              atom("align_center"),
              atom("gap_xs"),
              active
                ? AlfSdk.nativeStyle(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}))
                : Style.False,
              style->Option.getOr(Style.Undefined),
            ])}
          >
            {!plain
              ? <Icon
                  color={isThreadAuthor ? theme.palette.primary_500 : theme.palette.contrast_400}
                  width=16.
                  settings
                />
              : ReactElements.falseNode}
            <Typography
              style={Style.Array([
                atom("text_sm"),
                atom("leading_tight"),
                if plain {
                  Style.Object(dict{"color": JsValue.toUnknown(plainColor)})
                } else if isThreadAuthor {
                  Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_500)})
                } else {
                  Style.Object(theme.atoms.text_contrast_medium)
                },
                !plain && active ? AlfSdk.webStyle(atom("underline")) : Style.False,
              ])}
            >
              {React.string(description)}
            </Typography>
            {isThreadAuthor
              ? React.jsx(
                  SvgIconTinyChevronBottom.\"TinyChevronBottom_Stroke2_Corner0_Rounded",
                  dict{
                    "width": JsValue.toUnknown(8),
                    "fill": JsValue.toUnknown(plain ? plainColor : theme.palette.primary_500),
                  },
                )
              : ReactElements.falseNode}
          </NativeView>
        })}
      </Button.Render>
      {isThreadAuthor
        ? <PostInteractionSettingsDialog
            postUri={Post.uri(post)}
            rootPostUri=root
            control=editDialogControl
            initialThreadgateView=?{threadgate->Nullable.toOption}
          />
        : <InfoDialog
            control=infoDialogControl
            post
            settings
            embeddingDisabled={Post.viewer(post)
            ->Nullable.toOption
            ->Option.mapOr(false, viewer => JsValue.isTruthy(viewer.embeddingDisabled))}
          />}
    </>
  }
}

let \"WhoCanReply" = make
