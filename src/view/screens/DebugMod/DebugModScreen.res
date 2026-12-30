module Style = NativeStyle
module Moderation = ProfileModeration

let atom = name => Alf.atoms->Dict.getUnsafe(name)
let dimension = (name, value) => Style.Object(Dict.fromArray([(name, JsValue.toUnknown(value))]))
let height = value => dimension("height", value)
let labelValues = SdkModeration.labels->Dict.keysToArray
type scenario = [#label | #block | #mute]
type view = [#post | #notifications | #account | #data]

let parseScenario = value =>
  switch value {
  | "label" => Some(#label)
  | "block" => Some(#block)
  | "mute" => Some(#mute)
  | _ => None
  }

let parseView = value =>
  switch value {
  | "post" => Some(#post)
  | "notifications" => Some(#notifications)
  | "account" => Some(#account)
  | "data" => Some(#data)
  | _ => None
  }

let parseTarget = value =>
  switch value {
  | "account" => Some(#account)
  | "profile" => Some(#profile)
  | "post" => Some(#post)
  | "embed" => Some(#embed)
  | _ => None
  }

let parseVisibility = value =>
  switch value {
  | "hide" => Some(#hide)
  | "warn" => Some(#warn)
  | "ignore" => Some(#ignore)
  | _ => None
  }

let defaultLabel: SdkModeration.labelValueDefinition = {
  identifier: "custom",
  blurs: #content,
  severity: #alert,
  defaultSetting: #warn,
  locales: [
    {
      lang: "en",
      name: "Custom label",
      description: "A custom label created in this test environment",
    },
  ],
}

module Heading = {
  @react.component
  let make = (~title, ~subtitle=?) => {
    let theme = Alf.useTheme(None)
    <Typography.H3View
      style={Style.Array([atom("text_3xl"), atom("font_semi_bold"), atom("pb_md")])}
    >
      {React.string(title)}
      {React.string(" ")}
      {switch subtitle {
      | Some(subtitle) if subtitle !== "" =>
        <Typography.H3View
          style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), atom("text_lg")])}
        >
          {React.string(subtitle)}
        </Typography.H3View>
      | _ => React.null
      }}
    </Typography.H3View>
  }
}

module RadioOption = {
  @react.component
  let make = (~name, ~label, ~caption=?, ~disabled=?, ~style=?) =>
    <ToggleItem name label ?disabled ?style>
      {ReactElements.RenderChild.node(
        <>
          <ToggleChoice.RadioView />
          <ToggleChoice.LabelTextView>
            {React.string(caption->Option.getOr(label))}
          </ToggleChoice.LabelTextView>
        </>,
      )}
    </ToggleItem>
}

module CheckboxOption = {
  @react.component
  let make = (~name, ~label) =>
    <ToggleItem name label>
      {ReactElements.RenderChild.node(
        <>
          <ToggleChoice.CheckboxView />
          <ToggleChoice.LabelTextView>{React.string(label)}</ToggleChoice.LabelTextView>
        </>,
      )}
    </ToggleItem>
}

module CustomLabelForm = {
  @react.component
  let make = (~def: SdkModeration.labelValueDefinition, ~setDef) => {
    let theme = Alf.useTheme(None)
    let header = Style.Array([
      atom("font_semi_bold"),
      atom("text_xs"),
      Style.Object(theme.atoms.text),
      atom("pl_md"),
      atom("pb_xs"),
    ])
    let panel = Style.Array([
      atom("border"),
      atom("rounded_full"),
      atom("px_md"),
      atom("py_sm"),
      Style.Object(theme.atoms.border_contrast_medium),
      Style.Object(theme.atoms.bg),
    ])
    <NativeView
      style={Style.Array([
        atom("flex_row"),
        atom("flex_wrap"),
        atom("gap_md"),
        Style.Object(theme.atoms.bg_contrast_25),
        atom("rounded_md"),
        atom("p_md"),
        atom("mt_md"),
      ])}
    >
      <NativeView>
        <Typography.TextView style=header>{React.string("Blurs")}</Typography.TextView>
        <NativeView style=panel>
          <ToggleGroup
            label="Blurs"
            kind=#radio
            values=[def.blurs :> string]
            onChange={values =>
              switch values->Array.get(0) {
              | Some("content") =>
                setDef((value: SdkModeration.labelValueDefinition) => {...value, blurs: #content})
              | Some("media") => setDef(value => {...value, blurs: #media})
              | Some("none") => setDef(value => {...value, blurs: #none})
              | _ => ()
              }}
          >
            <NativeView style={Style.Array([atom("flex_row"), atom("gap_md"), atom("flex_wrap")])}>
              <RadioOption name="content" label="Content" />
              <RadioOption name="media" label="Media" />
              <RadioOption name="none" label="None" />
            </NativeView>
          </ToggleGroup>
        </NativeView>
      </NativeView>
      <NativeView>
        <Typography.TextView style=header>{React.string("Severity")}</Typography.TextView>
        <NativeView style=panel>
          <ToggleGroup
            label="Severity"
            kind=#radio
            values=[def.severity :> string]
            onChange={values =>
              switch values->Array.get(0) {
              | Some("alert") => setDef(value => {...value, severity: #alert})
              | Some("inform") => setDef(value => {...value, severity: #inform})
              | Some("none") => setDef(value => {...value, severity: #none})
              | _ => ()
              }}
          >
            <NativeView
              style={Style.Array([
                atom("flex_row"),
                atom("gap_md"),
                atom("flex_wrap"),
                atom("align_center"),
              ])}
            >
              <RadioOption name="alert" label="Alert" />
              <RadioOption name="inform" label="Inform" />
              <RadioOption name="none" label="None" />
            </NativeView>
          </ToggleGroup>
        </NativeView>
      </NativeView>
    </NativeView>
  }
}

module Toggler = {
  @react.component
  let make = (~label, ~children) => {
    let theme = Alf.useTheme(None)
    let (show, setShow) = ReactState.useBoolState(false)
    <NativeView style={atom("mb_md")}>
      <NativeView
        style={Style.Array([
          Style.Object(theme.atoms.border_contrast_medium),
          atom("border"),
          atom("rounded_sm"),
          atom("p_xs"),
        ])}
      >
        <Button
          variant=#solid
          color=#secondary
          label="Toggle visibility"
          size=#small
          onPress={_ => setShow(!show)}
        >
          <Button.Text>{React.string(label)}</Button.Text>
          <Button.Icon
            icon={show
              ? SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded"
              : SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded"}
            position=#right
          />
        </Button>
        {show ? children : React.null}
      </NativeView>
    </NativeView>
  }
}

module SmallToggler = {
  @react.component
  let make = (~label, ~children) => {
    let (show, setShow) = ReactState.useBoolState(false)
    <NativeView>
      <NativeView style={Style.Array([atom("flex_row")])}>
        <Button
          variant=#ghost
          color=#secondary
          label="Toggle visibility"
          size=#tiny
          onPress={_ => setShow(!show)}
        >
          <Button.Text>{React.string(label)}</Button.Text>
          <Button.Icon
            icon={show
              ? SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded"
              : SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded"}
            position=#right
          />
        </Button>
      </NativeView>
      {show ? children : React.null}
    </NativeView>
  }
}

module DataView = {
  @react.component
  let make = (~label, ~data) =>
    <Toggler label>
      <Typography.TextView
        style={Style.Array([
          Style.Object(dict{"fontFamily": JsValue.toUnknown("monospace")}),
          atom("p_md"),
        ])}
      >
        {React.string(JsObject.stringifyPretty(data, 2))}
      </Typography.TextView>
    </Toggler>
}

module Flag = {
  @react.component
  let make = (~value, ~label) => {
    let theme = Alf.useTheme(None)
    <NativeView style={Style.Array([atom("flex_row"), atom("align_center"), atom("gap_xs")])}>
      <NativeView
        style={Style.Array([
          atom("justify_center"),
          atom("align_center"),
          atom("rounded_xs"),
          atom("border"),
          Style.Object(theme.atoms.border_contrast_medium),
          Style.Object(
            dict{
              "backgroundColor": JsValue.toUnknown(theme.palette.contrast_25),
              "width": JsValue.toUnknown(14),
              "height": JsValue.toUnknown(14),
            },
          ),
        ])}
      >
        {if value {
          React.jsx(
            SvgIconCheck.\"Check_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("xs"),
              "fill": JsValue.toUnknown(theme.palette.contrast_900),
            },
          )
        } else {
          React.null
        }}
      </NativeView>
      <Typography.Paragraph style={atom("text_xs")}>{React.string(label)}</Typography.Paragraph>
    </NativeView>
  }
}

module ModerationUIView = {
  @react.component
  let make = (~mod, ~label) =>
    <Toggler label>
      <NativeView style={atom("p_lg")}>
        {[
          "profileList",
          "profileView",
          "avatar",
          "banner",
          "displayName",
          "contentList",
          "contentView",
          "contentMedia",
        ]
        ->Array.map(key => {
          let ui = Moderation.ui(mod, key)
          <NativeView key style={Style.Array([atom("flex_row"), atom("gap_md")])}>
            <Typography.TextView
              style={Style.Array([atom("font_semi_bold"), dimension("width", 100.)])}
            >
              {React.string(key)}
            </Typography.TextView>
            <Flag value={Moderation.filter(ui)} label="Filter" />
            <Flag value={Moderation.blur(ui)} label="Blur" />
            <Flag
              value={Moderation.alert(ui)->Nullable.toOption->Option.getOr(false)} label="Alert"
            />
            <Flag value={Moderation.inform(ui)} label="Inform" />
            <Flag value={Moderation.noOverride(ui)} label="No-override" />
          </NativeView>
        })
        ->React.array}
      </NativeView>
    </Toggler>
}

external presentationRecord: Mock.postRecord => PostPresentationUi.postRecord = "%identity"

type threadFixtureValue = {
  @as("$type") tag: [#"app.bsky.unspecced.defs#threadItemPost"],
  post: RescriptAtproto.PostView.t,
  moreParents: bool,
  moreReplies: float,
  opThread: bool,
  hiddenByThreadgate: bool,
  mutedByViewer: bool,
}

external threadValue: threadFixtureValue => ThreadQueryModel.postValue = "%identity"
external anchorItem: ThreadQueryViews.row => ThreadAnchorUi.item = "%identity"
external replyItem: ThreadQueryViews.row => ThreadPostPresentation.item = "%identity"

module MockPostFeedItem = {
  @react.component
  let make = (~post: Mock.postView, ~moderation) => {
    let theme = Alf.useTheme(None)
    if Moderation.ui(moderation, "contentList")->Moderation.filter {
      <Typography.Paragraph
        style={Style.Array([
          Style.Object(theme.atoms.bg_contrast_25),
          atom("px_lg"),
          atom("py_md"),
          atom("mb_lg"),
        ])}
      >
        {React.string("Filtered from the feed")}
      </Typography.Paragraph>
    } else {
      <PostFeedItem
        post={Mock.asPost(post)}
        record={presentationRecord(post.record)}
        moderation
        parentAuthor=Nullable.undefined
        showReplyTo=false
        reason=Nullable.undefined
        feedContext={Nullable.Value("")}
        reqId=Nullable.undefined
        rootPost={Mock.asPost(post)}
      />
    }
  }
}

module MockPostThreadItem = {
  @react.component
  let make = (~post: Mock.postView, ~moderationOpts, ~isReply=false) => {
    let thread = ThreadQueryViews.threadPost({
      uri: post.uri,
      depth: isReply ? 1. : 0.,
      value: threadValue({
        tag: #"app.bsky.unspecced.defs#threadItemPost",
        post: Mock.asPost(post),
        moreParents: false,
        moreReplies: 0.,
        opThread: false,
        hiddenByThreadgate: false,
        mutedByViewer: false,
      }),
      moderationOpts,
      threadgateHiddenReplies: Set.make(),
    })
    if isReply {
      <ThreadItemPost item={replyItem(thread)} />
    } else {
      <ThreadItemAnchor item={anchorItem(thread)} />
    }
  }
}

module MockAccountCard = {
  @react.component
  let make = (~profile: Mock.profile, ~moderation) => {
    let theme = Alf.useTheme(None)
    switch ModerationOptions.useModerationOpts() {
    | None => React.null
    | Some(moderationOpts) =>
      if Moderation.ui(moderation, "profileList")->Moderation.filter {
        <Typography.Paragraph
          style={Style.Array([
            Style.Object(theme.atoms.bg_contrast_25),
            atom("px_lg"),
            atom("py_md"),
            atom("mb_lg"),
          ])}
        >
          {React.string("Filtered from the listing")}
        </Typography.Paragraph>
      } else {
        <ProfileCardMain.CardView profile={Mock.asProfile(profile)} moderationOpts />
      }
    }
  }
}

module MockAccountScreen = {
  @react.component
  let make = (~profile: Mock.profile, ~moderation, ~moderationOpts) => {
    let theme = Alf.useTheme(None)
    let {translate: l} = Lingui.useLingui()
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.border_contrast_medium),
        atom("border"),
        atom("mb_md"),
      ])}
    >
      <ScreenHider
        style={Style.Object(dict{})}
        screenDescription={l(Lingui.msgTag`profile`)}
        modui={Moderation.ui(moderation, "profileView")}
      >
        <ProfileHeaderStandard
          profile={Mock.asProfile(profile)}
          moderationOpts
          descriptionRT={Null.Value(
            SdkRichText.makeText({text: profile.description->Option.getOr("")}),
          )}
        />
      </ScreenHider>
    </NativeView>
  }
}

let setRadio = (set, parse, values) =>
  switch values->Array.get(0)->Option.flatMap(parse) {
  | Some(value) => set(previous => previous->Array.get(0) === Some(value) ? previous : [value])
  | None => ()
  }

let hasSwitch = (switches, name) => switches->Array.includes(name)

type emptyProps = {}

@react.componentWithProps
let make = (_: emptyProps) => {
  let theme = Alf.useTheme(None)
  let (scenario, setScenario) = React.useState((): array<scenario> => [#label])
  let (scenarioSwitches, setScenarioSwitches) = React.useState(() => [])
  let (label, setLabel) = React.useState(() => [labelValues->Array.getUnsafe(0)])
  let (target, setTarget) = React.useState((): array<GroupedNotifications.labelTarget> => [
    #account,
  ])
  let (visibility, setVisibility) = React.useState((): array<SdkModeration.labelPreference> => [
    #warn,
  ])
  let (customLabelDef, setCustomLabelDef) = React.useState(() => defaultLabel)
  let (view, setView) = React.useState((): array<view> => [#post])
  let labelStrings = UseGlobalLabelStrings.useGlobalLabelStrings()
  let {SessionAccount.currentAccount: currentAccount} = SessionContexts.useSession()
  let currentScenario = scenario->Array.getUnsafe(0)
  let currentTarget = target->Array.getUnsafe(0)
  let currentLabel = label->Array.getUnsafe(0)
  let currentView = view->Array.getUnsafe(0)
  let isTargetMe = currentScenario === #label && hasSwitch(scenarioSwitches, "targetMe")
  let isSelfLabel = currentScenario === #label && hasSwitch(scenarioSwitches, "selfLabel")
  let noAdult = currentScenario === #label && hasSwitch(scenarioSwitches, "noAdult")
  let isLoggedOut = currentScenario === #label && hasSwitch(scenarioSwitches, "loggedOut")
  let isFollowing = hasSwitch(scenarioSwitches, "following")
  let did = switch currentAccount {
  | Some(account) if isTargetMe => account.did
  | _ => "did:web:bob.test"
  }
  let labelsFor = (on, uri) =>
    if currentScenario === #label && currentTarget === on {
      Some([Mock.label({value: currentLabel, uri, src: ?{isSelfLabel ? Some(did) : None}})])
    } else {
      None
    }
  let profile = React.useMemo7(() => {
    let labels = switch currentTarget {
    | #account => labelsFor(#account, `at://${did}/`)
    | #profile => labelsFor(#profile, `at://${did}/app.bsky.actor.profile/self`)
    | _ => None
    }
    let mocked = Mock.profileViewBasic({
      handle: "bob.test",
      displayName: "Bob Robertson",
      description: "User with this as their bio",
      ?labels,
      viewer: Mock.actorViewerState({
        following: ?{
          isFollowing
            ? Some(
                `at://${currentAccount
                  ->Option.map(account => account.did)
                  ->Option.getOr("")}/app.bsky.graph.follow/1234`,
              )
            : None
        },
        muted: currentScenario === #mute,
        blocking: ?{
          currentScenario === #block
            ? Some("at://did:web:alice.test/app.bsky.actor.block/fake")
            : None
        },
      }),
    })
    {
      ...mocked,
      did,
      avatar: "https://bsky.social/about/images/favicon-32x32.png",
      banner: "https://bsky.social/about/images/social-card-default-gradient.png",
    }
  }, (scenario, target, label, isSelfLabel, did, isFollowing, currentAccount))
  let post = React.useMemo6(() => {
    let uri = `at://${did}/app.bsky.feed.post/fake`
    let embed: Mock.viewEmbed = if currentTarget === #embed {
      (
        Mock.embedRecordView({
          record: Mock.post({text: "Embed"}),
          labels: ?labelsFor(#embed, uri),
          author: profile,
        }) :> Mock.viewEmbed
      )
    } else {
      (Mock.imagesView() :> Mock.viewEmbed)
    }
    Mock.postView({
      record: Mock.post({
        text: "This is the body of the post. It's where the text goes. You get the idea.",
      }),
      author: profile,
      labels: ?labelsFor(#post, uri),
      embed,
    })
  }, (scenario, label, target, profile, isSelfLabel, did))
  let modOpts = React.useMemo7(() => {
    let preference = visibility->Array.getUnsafe(0)
    let labels = Dict.fromArray([(currentLabel, preference)])
    let userDid = if isLoggedOut {
      ""
    } else if isTargetMe {
      did
    } else {
      "did:web:alice.test"
    }

    (
      {
        userDid: Some(userDid),
        prefs: {
          adultContentEnabled: !noAdult,
          labels,
          labelers: [
            {did: "did:plc:fake-labeler", labels: Dict.fromArray([(currentLabel, preference)])},
          ],
          mutedWords: [],
          hiddenPosts: [],
        },
        labelDefs: dict{
          "did:plc:fake-labeler": [
            SdkModeration.interpretLabelValueDefinition(customLabelDef, "did:plc:fake-labeler"),
          ],
        },
      }: SdkModerationTypes.options
    )
  }, (label, visibility, noAdult, isLoggedOut, isTargetMe, did, customLabelDef))
  let profileModeration = React.useMemo2(
    () => Moderation.moderate(Mock.asProfile(profile), modOpts),
    (profile, modOpts),
  )
  let postModeration = React.useMemo2(
    () => PostModeration.moderatePost(Mock.asPost(post), modOpts),
    (post, modOpts),
  )
  let scenarioValues = React.useMemo1(
    () => scenario->Array.map(value => (value :> string)),
    [scenario],
  )
  let targetValues = React.useMemo1(() => target->Array.map(value => (value :> string)), [target])
  let visibilityValues = React.useMemo1(
    () => visibility->Array.map(value => (value :> string)),
    [visibility],
  )
  let viewValues = React.useMemo1(() => view->Array.map(value => (value :> string)), [view])
  let scrollY = Reanimated.useSharedValue(0.)
  let preferenceHeader = Style.Array([
    atom("font_semi_bold"),
    atom("text_xs"),
    Style.Object(theme.atoms.text),
    atom("pb_sm"),
  ])
  let targetHeader = Style.Array([
    atom("font_semi_bold"),
    atom("text_xs"),
    Style.Object(theme.atoms.text),
    atom("pl_md"),
    atom("pb_xs"),
  ])
  let targetPanel = Style.Array([
    atom("border"),
    atom("rounded_full"),
    atom("px_md"),
    atom("py_sm"),
    Style.Object(theme.atoms.border_contrast_medium),
    Style.Object(theme.atoms.bg),
  ])
  <Layout.ScreenView>
    <PagerHeaderContext headerHeight=0. scrollY>
      {React.jsx(
        React.Context.provider(ModerationOptions.moderationOptsOverrideContext),
        {
          value: Some(modOpts),
          children: <Views.ScrollViewComponent>
            <Views.Centered
              style={Style.Array([Style.Object(theme.atoms.bg), atom("px_lg"), atom("py_lg")])}
            >
              <Typography.H1View
                style={Style.Array([atom("text_5xl"), atom("font_semi_bold"), atom("pb_lg")])}
              >
                {React.string("Moderation states")}
              </Typography.H1View>
              <Heading title="" subtitle="Scenario" />
              <ToggleButton.GroupView
                label="Scenario"
                values={scenarioValues}
                onChange={values => setRadio(setScenario, parseScenario, values)}
              >
                <ToggleButton.ButtonView name="label" label="Label">
                  <ToggleButton.TextView>{React.string("Label")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
                <ToggleButton.ButtonView name="block" label="Block">
                  <ToggleButton.TextView>{React.string("Block")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
                <ToggleButton.ButtonView name="mute" label="Mute">
                  <ToggleButton.TextView>{React.string("Mute")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
              </ToggleButton.GroupView>
              {if currentScenario === #label {
                <>
                  <NativeView
                    style={Style.Array([
                      atom("border"),
                      atom("rounded_sm"),
                      atom("mt_lg"),
                      atom("mb_lg"),
                      atom("p_lg"),
                      Style.Object(theme.atoms.border_contrast_medium),
                    ])}
                  >
                    <ToggleGroup
                      label="Toggle"
                      kind=#radio
                      values=label
                      onChange={values => setLabel(_ => values)}
                    >
                      <NativeView
                        style={Style.Array([atom("flex_row"), atom("gap_md"), atom("flex_wrap")])}
                      >
                        {labelValues
                        ->Array.map(labelValue => {
                          let disabled =
                            isSelfLabel &&
                            SdkModeration.flags(
                              SdkModeration.labels->Dict.getUnsafe(labelValue),
                            )->Array.includes("no-self")
                          <RadioOption
                            key=labelValue
                            name=labelValue
                            label={(labelStrings->Dict.getUnsafe(labelValue)).name}
                            caption=labelValue
                            disabled
                            style=?{if disabled {
                              Some(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}))
                            } else {
                              None
                            }}
                          />
                        })
                        ->React.array}
                        <RadioOption
                          name="custom"
                          label="Custom label"
                          disabled=isSelfLabel
                          style=?{if isSelfLabel {
                            Some(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}))
                          } else {
                            None
                          }}
                        />
                      </NativeView>
                    </ToggleGroup>
                    {if currentLabel === "custom" {
                      <CustomLabelForm def=customLabelDef setDef=setCustomLabelDef />
                    } else {
                      <>
                        <NativeView style={height(10.)} />
                        <Divider />
                      </>
                    }}
                    <NativeView style={height(10.)} />
                    <SmallToggler label="Advanced">
                      <>
                        <ToggleGroup
                          label="Toggle"
                          kind=#checkbox
                          values=scenarioSwitches
                          onChange={values => setScenarioSwitches(_ => values)}
                        >
                          <NativeView
                            style={Style.Array([
                              atom("gap_md"),
                              atom("flex_row"),
                              atom("flex_wrap"),
                              atom("pt_md"),
                            ])}
                          >
                            <CheckboxOption name="targetMe" label="Target is me" />
                            <CheckboxOption name="following" label="Following target" />
                            <CheckboxOption name="selfLabel" label="Self label" />
                            <CheckboxOption name="noAdult" label="Adult disabled" />
                            <CheckboxOption name="loggedOut" label="Signed out" />
                          </NativeView>
                        </ToggleGroup>
                        {if (
                          SdkModeration.labels
                          ->Dict.get(currentLabel)
                          ->Option.map(SdkModeration.configurable) !== Some(false)
                        ) {
                          <NativeView style={Style.Array([atom("mt_md")])}>
                            <Typography.TextView style=preferenceHeader>
                              {React.string("Preference")}
                            </Typography.TextView>
                            <ToggleGroup
                              label="Preference"
                              kind=#radio
                              values={visibilityValues}
                              onChange={values => setRadio(setVisibility, parseVisibility, values)}
                            >
                              <NativeView
                                style={Style.Array([
                                  atom("flex_row"),
                                  atom("gap_md"),
                                  atom("flex_wrap"),
                                  atom("align_center"),
                                ])}
                              >
                                <RadioOption name="hide" label="Hide" />
                                <RadioOption name="warn" label="Warn" />
                                <RadioOption name="ignore" label="Ignore" />
                              </NativeView>
                            </ToggleGroup>
                          </NativeView>
                        } else {
                          React.null
                        }}
                      </>
                    </SmallToggler>
                  </NativeView>
                  <NativeView
                    style={Style.Array([atom("flex_row"), atom("flex_wrap"), atom("gap_md")])}
                  >
                    <NativeView>
                      <Typography.TextView style=targetHeader>
                        {React.string("Target")}
                      </Typography.TextView>
                      <NativeView style=targetPanel>
                        <ToggleGroup
                          label="Target"
                          kind=#radio
                          values={targetValues}
                          onChange={values => setRadio(setTarget, parseTarget, values)}
                        >
                          <NativeView
                            style={Style.Array([
                              atom("flex_row"),
                              atom("gap_md"),
                              atom("flex_wrap"),
                            ])}
                          >
                            <RadioOption name="account" label="Account" />
                            <RadioOption name="profile" label="Profile" />
                            <RadioOption name="post" label="Post" />
                            <RadioOption name="embed" label="Embed" />
                          </NativeView>
                        </ToggleGroup>
                      </NativeView>
                    </NativeView>
                  </NativeView>
                </>
              } else {
                React.null
              }}
              <NativeView style={height(30.)} />
              <Heading title="" subtitle="Results" />
              <ToggleButton.GroupView
                label="Results"
                values={viewValues}
                onChange={values => setRadio(setView, parseView, values)}
              >
                <ToggleButton.ButtonView name="post" label="Post">
                  <ToggleButton.TextView>{React.string("Post")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
                <ToggleButton.ButtonView name="notifications" label="Notifications">
                  <ToggleButton.TextView>{React.string("Notifications")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
                <ToggleButton.ButtonView name="account" label="Account">
                  <ToggleButton.TextView>{React.string("Account")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
                <ToggleButton.ButtonView name="data" label="Data">
                  <ToggleButton.TextView>{React.string("Data")}</ToggleButton.TextView>
                </ToggleButton.ButtonView>
              </ToggleButton.GroupView>
              <NativeView
                style={Style.Array([
                  atom("border"),
                  atom("rounded_sm"),
                  atom("mt_lg"),
                  atom("p_md"),
                  Style.Object(theme.atoms.border_contrast_medium),
                ])}
              >
                {switch currentView {
                | #post =>
                  <>
                    <Heading title="Post" subtitle="in feed" />
                    <MockPostFeedItem post moderation=postModeration />
                    <Heading title="Post" subtitle="viewed directly" />
                    <MockPostThreadItem post moderationOpts=modOpts />
                    <Heading title="Post" subtitle="reply in thread" />
                    <MockPostThreadItem post moderationOpts=modOpts isReply=true />
                  </>
                | #notifications =>
                  <>
                    <Heading title="Notifications" subtitle="every kind" />
                    <GroupedNotifications
                      profile
                      post
                      moderationOpts=modOpts
                      labelTarget={currentScenario === #label ? Some(currentTarget) : None}
                      label=currentLabel
                      isSelfLabel
                    />
                  </>
                | #account =>
                  <>
                    <Heading title="Account" subtitle="in listing" />
                    <MockAccountCard profile moderation=profileModeration />
                    <Heading title="Account" subtitle="viewing directly" />
                    <MockAccountScreen
                      profile moderation=profileModeration moderationOpts=modOpts
                    />
                  </>
                | #data =>
                  <>
                    <ModerationUIView label="Profile Moderation UI" mod=profileModeration />
                    <ModerationUIView label="Post Moderation UI" mod=postModeration />
                    <DataView
                      label=currentLabel data={SdkModeration.labels->Dict.get(currentLabel)}
                    />
                    <DataView label="Profile Moderation Data" data=profileModeration />
                    <DataView label="Post Moderation Data" data=postModeration />
                  </>
                }}
              </NativeView>
              <NativeView style={height(400.)} />
            </Views.Centered>
          </Views.ScrollViewComponent>,
        },
      )}
    </PagerHeaderContext>
  </Layout.ScreenView>
}

let \"DebugModScreen" = make
