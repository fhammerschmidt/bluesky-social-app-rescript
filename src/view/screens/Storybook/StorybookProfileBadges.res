module Style = NativeStyle
module Ui = RescriptUi

type names = [#caps | #real]
type specimenTheme = [#light | #dim]
type label = {src: string, uri: string, @as("val") value: string, cts: string}

type profile = {
  did: string,
  handle: string,
  labels: array<label>,
  verification: option<ProfileModeration.verification>,
  displayName?: string,
}

// Synthetic SDK view records for this offline alignment lab only. No account
// lookup or production response is reconstructed by this typed boundary.
external profileView: profile => ProfileModeration.view = "%identity"

let createProfile = (~verified=false, ~verifier=false, ~bot=false, slug) => {
  let did = `did:plc:storybookbadges${slug}`
  {
    did,
    handle: `${slug}.test`,
    labels: bot
      ? [
          {
            src: did,
            uri: `at://${did}/app.bsky.actor.profile/self`,
            value: "bot",
            cts: "2026-01-01T00:00:00.000Z",
          },
        ]
      : [],
    verification: verified || verifier
      ? Some({
          verifications: [],
          verifiedStatus: verified ? "valid" : "none",
          trustedVerifierStatus: verifier ? "valid" : "none",
        })
      : None,
  }
}

let verified = createProfile(~verified=true, "verified")
let verifier = createProfile(~verifier=true, "verifier")
let bot = createProfile(~bot=true, "bot")
let verifiedBot = createProfile(~verified=true, ~bot=true, "verifiedbot")

// Caps-only names have no ascenders or descenders, making the optical
// centre of the text measurable in screenshots.
type nameSamples = {short: string, long: string, rest: string}

let caps: nameSamples = {
  short: "HEXHOLM",
  long: "HEXHOLM THE EXTREMELY VERBOSE AND LENGTHY NAME",
  rest: " FOLLOWED YOU",
}

let real: nameSamples = {
  short: "Paul Frazee",
  long: "Paul Frazee the extremely verbose and lengthy display name",
  rest: " followed you back!",
}

let wrapWidth = 280.

type rowCase = {
  id: string,
  source: string,
  size: ProfileBadges.size,
  text: Style.t,
  interactive?: bool,
  profile?: profile,
}

// Text styles and badge sizes paired together beside a name in real app rows.
let rowCases: array<rowCase> = [
  {
    id: "R1",
    source: "SearchHistory, RecentChats",
    size: #xs,
    text: Style.Array([Ui.textXs, Ui.leadingSnug]),
  },
  {id: "R2", source: "ChatInvite Card", size: #sm, text: Style.Array([Ui.textSm, Ui.fontMedium])},
  {
    id: "R3",
    source: "Notifications rows, ChatStatusInfo, ComposerReplyTo",
    size: #sm,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
  },
  {
    id: "R4",
    source: "PostMeta",
    size: #sm,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingTight]),
  },
  {
    id: "R5",
    source: "ProfileCard, SearchablePeopleList",
    size: #md,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
  },
  {
    id: "R6",
    source: "ThreadItemAnchor",
    size: #md,
    text: Style.Array([Ui.textLg, Ui.fontSemiBold, Ui.leadingSnug]),
    interactive: true,
  },
  {
    id: "R7",
    source: "Drawer",
    size: #lg,
    text: Style.Array([Ui.textXl, Ui.fontBold, Ui.leadingTight]),
  },
  {
    id: "R8",
    source: "MessagesListInfoPanel",
    size: #lg,
    text: Style.Array([Ui.text2xl, Ui.fontBold]),
  },
  {
    id: "R9",
    source: "Settings (without its offsets)",
    size: #xl,
    text: Style.Array([Ui.text3xl, Ui.fontBold]),
    interactive: true,
  },
]

let comboCases: array<rowCase> = [
  {
    id: "C1",
    source: "verifier",
    size: #sm,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
    profile: verifier,
  },
  {
    id: "C2",
    source: "verified + bot",
    size: #sm,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
    profile: verifiedBot,
  },
  {
    id: "C3",
    source: "bot only",
    size: #sm,
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
    profile: bot,
  },
  {
    id: "C4",
    source: "verified + bot, interactive",
    size: #md,
    text: Style.Array([Ui.textLg, Ui.fontSemiBold, Ui.leadingSnug]),
    profile: verifiedBot,
    interactive: true,
  },
  {
    id: "C5",
    source: "verified + bot, interactive",
    size: #lg,
    text: Style.Array([Ui.text3xl, Ui.fontBold, Ui.leadingTight]),
    profile: verifiedBot,
    interactive: true,
  },
]

type callSiteCase = {
  id: string,
  source: string,
  size: ProfileBadges.size,
  row: Style.t,
  text: Style.t,
  badge?: Style.t,
  interactive?: bool,
}

// Mirror the call sites with their own layout around the badges.
let callSiteCases: array<callSiteCase> = [
  {
    id: "S1",
    source: "AccountList",
    size: #sm,
    row: Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs]),
    text: Style.Array([Ui.fontMedium, Ui.leadingTight, Ui.textMd]),
  },
  {
    id: "S2",
    source: "Autocomplete",
    size: #sm,
    row: Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs]),
    text: Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug]),
  },
  {
    id: "S3",
    source: "ProfileHoverCard",
    size: #md,
    row: Style.Array([Ui.flexRow, Ui.alignCenter, Ui.ptMd, Ui.pbXs]),
    text: Style.Array([Ui.textLg, Ui.leadingSnug, Ui.fontSemiBold, Ui.selfStart]),
    badge: Style.Array([Ui.plXs]),
  },
  {
    id: "S4",
    source: "ProfileCard name",
    size: #md,
    row: Style.Array([Ui.flexRow, Ui.alignEnd, Ui.flexShrink]),
    text: Style.Array([Ui.fontSemiBold, Ui.leadingTight, Ui.flexShrink0]),
    badge: Style.Array([Ui.pl2xs, Ui.selfCenter]),
  },
  {
    id: "S5",
    source: "GroupChatJoinDialog",
    size: #sm,
    row: Style.Array([Ui.flexRow, Ui.gapXs, Ui.alignCenter, Ui.justifyCenter]),
    text: Style.Array([Ui.flexShrink, Ui.textSm, Ui.leadingSnug, Ui.fontSemiBold]),
  },
  {
    id: "S6",
    source: "JoinRequest",
    size: #sm,
    row: Style.Array([Ui.flexRow, Ui.gapXs, Ui.alignCenter, Ui.justifyCenter, Ui.mbXs]),
    text: Style.Array([Ui.textSm, Ui.leadingSnug, Ui.fontSemiBold]),
  },
  {
    id: "S7",
    source: "Settings",
    size: #xl,
    row: Style.Array([Ui.flexRow, Ui.gapXs, Ui.alignCenter, Ui.justifyCenter, Ui.ptSm]),
    text: Style.Array([Ui.text3xl, Ui.fontBold]),
    interactive: true,
  },
]

// Screenshot marker order. Each green square identifies a specimen position.
let specimenOrder = Array.concatAll([
  rowCases->Array.map(c => c.id),
  ["I1", "I2", "I3", "I4", "I5", "I6"],
  comboCases->Array.map(c => c.id),
  ["T1"],
  callSiteCases->Array.map(c => c.id),
])

let describeTextStyle = style =>
  NativeApi.StyleSheet.flatten(style)
  ->Option.getOr(dict{})
  ->JsObject.entries
  ->Array.map(((key, value)) => `${key}:${JsValue.toString(value)}`)
  ->Array.join(" ")

module Controls = {
  type props<'a> = {options: array<'a>, value: 'a, onChange: 'a => unit, testIDPrefix: string}

  @react.componentWithProps
  let make = ({options, value, onChange, testIDPrefix}: props<'a>) =>
    <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])}>
      {React.array(
        options->Array.map(option => {
          let label = JsValue.toString(option)
          <Button
            key=label
            label
            size=#small
            color={value === option ? #primary : #secondary}
            testID={`${testIDPrefix}-${label}`}
            onPress={_ => onChange(option)}
          >
            <Button.Text>{React.string(label)}</Button.Text>
          </Button>
        }),
      )}
    </NativeView>
}

module SpecimenMarker = {
  @react.component
  let make = (~index) =>
    <NativeView style={Style.Array([Ui.flexRow, Style.Object(dict{"gap": JsValue.toUnknown(2.)})])}>
      {React.array(
        JsArray.fromLengthWithIndex({length: Int.toFloat(index)}, (_, i) =>
          <NativeView
            key={Int.toString(i)}
            style={Style.Object(
              dict{
                "width": JsValue.toUnknown(4.),
                "height": JsValue.toUnknown(4.),
                "backgroundColor": JsValue.toUnknown("#00c000"),
              },
            )}
          />
        ),
      )}
    </NativeView>
}

module Specimen = {
  @react.component
  let make = (~id, ~source, ~size: ProfileBadges.size, ~text, ~children) => {
    let theme = Ui.useTheme()
    <NativeView testID={`profileBadgesSpecimen-${id}`} style={Style.Array([Ui.gapXs])}>
      <SpecimenMarker index={specimenOrder->Array.indexOf(id) + 1} />
      {/* Labels are red so screenshot analysis can ignore them. */}
      <Typography.TextView
        style={Style.Array([
          Ui.text2Xs,
          Style.Object(dict{"color": JsValue.toUnknown(theme.palette.negative_500)}),
        ])}
      >
        {React.string(`${id} · ${(size :> string)} · ${text} · ${source}`)}
      </Typography.TextView>
      {children}
    </NativeView>
  }
}

module RowSpecimen = {
  @react.component
  let make = (~specimen: rowCase, ~name) => {
    let theme = Ui.useTheme()
    let {id, source, size, text, ?profile, ?interactive} = specimen
    <Specimen
      id
      source={interactive === Some(true) ? `${source} (interactive)` : source}
      size
      text={describeTextStyle(text)}
    >
      <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
        <Typography.TextView
          emoji=true
          numberOfLines=1.
          style={Style.Array([Ui.flexShrink, Style.Object(theme.atoms.text), text])}
        >
          {React.string(name)}
        </Typography.TextView>
        <ProfileBadges
          profile={profileView(profile->Option.getOr(verified))}
          size
          ?interactive
          style={Style.Array([Ui.plXs])}
        />
      </NativeView>
    </Specimen>
  }
}

module CallSites = {
  @react.component
  let make = (~name) => {
    let theme = Ui.useTheme()
    <>
      {React.jsx(Typography.\"H3", {children: React.string("Call sites")})}
      {React.array(
        callSiteCases->Array.map(c =>
          <Specimen key=c.id id=c.id source=c.source size=c.size text={describeTextStyle(c.text)}>
            <NativeView style=c.row>
              <Typography.TextView
                emoji=true
                numberOfLines=1.
                style={Style.Array([Style.Object(theme.atoms.text), c.text])}
              >
                {React.string(name)}
              </Typography.TextView>
              <ProfileBadges
                profile={profileView(verified)}
                size=c.size
                interactive=?c.interactive
                style=?c.badge
              />
            </NativeView>
          </Specimen>
        ),
      )}
    </>
  }
}

module NotificationNameSpecimen = {
  @react.component
  let make = (~name, ~rest) => {
    let theme = Ui.useTheme()
    <Typography.TextView
      emoji=true style={Style.Array([Ui.textMd, Ui.leadingSnug, Style.Object(theme.atoms.text)])}
    >
      <Typography.TextView
        emoji=true
        style={Style.Array([
          Ui.textMd,
          Ui.leadingSnug,
          Ui.fontSemiBold,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(name)}
        <ProfileBadges profile={profileView(verified)} size=#sm inline=true />
      </Typography.TextView>
      {React.string(rest)}
    </Typography.TextView>
  }
}

module ProfileHeaderSpecimen = {
  @react.component
  let make = (~name) => {
    let theme = Ui.useTheme()
    <Typography.TextView
      emoji=true
      style={Style.Array([
        Style.Object(theme.atoms.text),
        Ui.text3xl,
        Ui.selfStart,
        Ui.fontBold,
        Ui.leadingTight,
      ])}
    >
      {React.string(name)}
      <ProfileBadges
        profile={profileView(verified)}
        size=#lg
        interactive=true
        inline=true
        style={Style.Array([Ui.plXs])}
      />
      {React.string(" ")}
    </Typography.TextView>
  }
}

module Specimens = {
  @react.component
  let make = (~names: names) => {
    let theme = Ui.useTheme()
    let name = switch names {
    | #caps => caps
    | #real => real
    }
    let narrowStyle = Style.Object(dict{"maxWidth": JsValue.toUnknown(wrapWidth)})
    <NativeView
      testID="profileBadgesSpecimens"
      style={Style.Array([Ui.gapXl, Ui.pLg, Ui.roundedMd, Style.Object(theme.atoms.bg)])}
    >
      {React.jsx(Typography.\"H3", {children: React.string("Beside the name")})}
      {React.array(rowCases->Array.map(c => <RowSpecimen key=c.id specimen=c name=name.short />))}
      {React.jsx(Typography.\"H3", {children: React.string("Inline in text")})}
      <Specimen id="I1" source="Notifications Name" size=#sm text="text_md semibold">
        <NotificationNameSpecimen name=name.short rest=name.rest />
      </Specimen>
      <Specimen
        id="I2" source="Notifications Name, badge on line 2" size=#sm text="text_md semibold"
      >
        <NativeView style=narrowStyle>
          <NotificationNameSpecimen name=name.long rest=name.rest />
        </NativeView>
      </Specimen>
      <Specimen id="I3" source="Profile header DisplayName" size=#lg text="text_3xl bold tight">
        <ProfileHeaderSpecimen name=name.short />
      </Specimen>
      <Specimen
        id="I4" source="Profile header DisplayName, wrapped" size=#lg text="text_3xl bold tight"
      >
        <NativeView style=narrowStyle>
          <ProfileHeaderSpecimen name=name.long />
        </NativeView>
      </Specimen>
      <Specimen id="I5" source="Real Item.PrimaryText + Item.Name" size=#sm text="text_md semibold">
        <NotificationText.Primary>
          <NotificationText.NameLink
            profile={profileView({...verified, displayName: name.short})}
          />
          {React.string(name.rest)}
        </NotificationText.Primary>
      </Specimen>
      <Specimen
        id="I6" source="Real Item.PrimaryText + Item.Name, wrapped" size=#sm text="text_md semibold"
      >
        <NativeView style=narrowStyle>
          <NotificationText.Primary>
            <NotificationText.NameLink
              profile={profileView({...verified, displayName: name.long})}
            />
            {React.string(name.rest)}
          </NotificationText.Primary>
        </NativeView>
      </Specimen>
      {React.jsx(Typography.\"H3", {children: React.string("Combinations")})}
      {React.array(comboCases->Array.map(c => <RowSpecimen key=c.id specimen=c name=name.short />))}
      {React.jsx(Typography.\"H3", {children: React.string("Truncated")})}
      <Specimen id="T1" source="numberOfLines=1, narrow" size=#sm text="text_md semibold snug">
        <NativeView
          style={Style.Array([
            Ui.flexRow,
            Ui.alignCenter,
            Style.Object(dict{"maxWidth": JsValue.toUnknown(200.)}),
          ])}
        >
          <Typography.TextView
            emoji=true
            numberOfLines=1.
            style={Style.Array([
              Ui.flexShrink,
              Ui.textMd,
              Ui.fontSemiBold,
              Ui.leadingSnug,
              Style.Object(theme.atoms.text),
            ])}
          >
            {React.string(name.long)}
          </Typography.TextView>
          <ProfileBadges profile={profileView(verified)} size=#sm style={Style.Array([Ui.pl2xs])} />
        </NativeView>
      </Specimen>
      <CallSites name=name.short />
    </NativeView>
  }
}

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let {fonts} = Alf.useAlf()
  let (names, setNames) = ReactState.useVariantState((#caps: names))
  let (specimenTheme, setSpecimenTheme) = ReactState.useVariantState((#light: specimenTheme))
  <NativeView style={Style.Array([Ui.gapMd])}>
    {React.jsx(Typography.\"H1", {children: React.string("Profile badges")})}
    <Typography.TextView
      style={Style.Array([Ui.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
    >
      {React.string(
        `Font family: ${(fonts.family :> string)}, in-app scale: ${JsValue.toString(
            fonts.scale,
          )} (x${JsValue.toString(fonts.scaleMultiplier)})`,
      )}
    </Typography.TextView>
    <Controls
      options={[#system, #theme]}
      value=fonts.family
      onChange=fonts.setFontFamily
      testIDPrefix="badgesFontFamily"
    />
    <Controls
      options={[StorageKeys.Smaller, Default, Larger]}
      value=fonts.scale
      onChange=fonts.setFontScale
      testIDPrefix="badgesFontScale"
    />
    <Controls options={[#caps, #real]} value=names onChange=setNames testIDPrefix="badgesNames" />
    <Controls
      options={[#light, #dim]}
      value=specimenTheme
      onChange=setSpecimenTheme
      testIDPrefix="badgesTheme"
    />
    {
      /* The nested ThemeProvider reads font settings at mount; the key ensures */
      /* changes remount the specimens as before. */
    }
    <Ui.ThemeProvider
      key={`${(fonts.family :> string)}:${JsValue.toString(fonts.scale)}`}
      theme={specimenTheme :> AlfSdk.themeName}
    >
      <Specimens names />
    </Ui.ThemeProvider>
  </NativeView>
}

let \"ProfileBadges" = make
