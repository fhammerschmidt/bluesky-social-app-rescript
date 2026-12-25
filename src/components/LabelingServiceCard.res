module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type outerProps = {children?: React.element, style?: Style.t}
type avatarProps = {avatar: Nullable.t<string>}
type titleProps = {value: string}
type descriptionProps = {value?: string, handle: string}
type likeProps = {likeCount: float}
type childrenProps = {children?: React.element}
type defaultProps = {labeler: Profile.labeler, style?: Style.t}

type linkProps = {
  labeler: Profile.labeler,
  children: Bindings.ReactElements.RenderChild.t<RescriptUi.interaction>,
}

type emptyProps = {}
type errorProps = {error: string}
type labelerProps = {labeler: Profile.labeler}

type loaderProps = {
  did: string,
  loading?: React.component<emptyProps>,
  error?: React.component<errorProps>,
  component: React.component<labelerProps>,
}

@get external rawStyle: outerProps => Style.t = "style"

module UserAvatar = {
  type props = {@as("type") kind: [#labeler], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module RichText = {
  type props = {value: string}
  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module InternalLink = {
  type route = {screen: [#Profile], params: {"name": string}}

  type props = {
    to: route,
    label: string,
    children: Bindings.ReactElements.RenderChild.t<RescriptUi.interaction>,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type queryError = {message?: string}

type labelerQuery = {
  isLoading: bool,
  data: Nullable.t<Profile.labeler>,
  error: Nullable.t<queryError>,
}

@module("#/state/queries/labeler")
external useLabelerInfoQuery: {"did": string} => labelerQuery = "useLabelerInfoQuery"

module Outer = {
  let make = React.component((props: outerProps) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.gapMd,
        RescriptUi.wFull,
        RescriptUi.pLg,
        RescriptUi.prMd,
        RescriptUi.overflowHidden,
        rawStyle(props),
      ])}
    >
      {props.children->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativeView>
  )
}

let \"Outer" = Outer.make

module Avatar = {
  let make = React.component(({avatar}: avatarProps) =>
    <UserAvatar kind=#labeler size=40.0 avatar />
  )
}

let \"Avatar" = Avatar.make

module Title = {
  let make = React.component(({value}: titleProps) =>
    <RescriptUi.Text
      emoji=true
      style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold, RescriptUi.leadingTight])}
    >
      {React.string(value)}
    </RescriptUi.Text>
  )
}

let \"Title" = Title.make

module Description = {
  let make = React.component(({?value, handle}: descriptionProps) => {
    let {translate: l} = Lingui.useLingui()
    switch value {
    | Some(value) if JsValue.isTruthy(value) =>
      <RescriptUi.Text numberOfLines=2.0>
        <RichText value />
      </RescriptUi.Text>
    | _ =>
      <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.leadingSnug])}>
        {React.string(
          l(Lingui.msgTag`By ${Lingui.Text(Handles.sanitizeHandle(handle, Some("@"), None))}`),
        )}
      </RescriptUi.Text>
    }
  })
}

let \"Description" = Description.make

let \"RegionalNotice" = React.component((_props: emptyProps) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapXs,
      RescriptUi.pt2xs,
      Style.Object(dict{"marginLeft": JsValue.toUnknown(-2)}),
    ])}
  >
    {React.jsx(
      SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded",
      dict{
        "fill": JsValue.toUnknown(RescriptUi.color(RescriptUi.textContrastLow(t.atoms))),
        "size": JsValue.toUnknown("sm"),
      },
    )}
    <RescriptUi.Text style={Style.Array([RescriptUi.italic, RescriptUi.leadingSnug])}>
      {Lingui.trans(Lingui.msgTag`Required in your region`)}
    </RescriptUi.Text>
  </Bindings.NativeView>
})

module LikeCount = {
  let make = React.component(({likeCount}: likeProps) => {
    let t = RescriptUi.useTheme()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.mtSm,
        RescriptUi.textSm,
        Style.Object(t.atoms.text_contrast_medium),
        Style.Object(dict{"fontWeight": JsValue.toUnknown("600")}),
      ])}
    >
      {Lingui.trans(
        Lingui.msgTag`Liked by ${Lingui.Text(
          Lingui.pluralText(likeCount, {one: "# user", other: "# users"}),
        )}`,
      )}
    </RescriptUi.Text>
  })
}

let \"LikeCount" = LikeCount.make

module Content = {
  let make = React.component((props: childrenProps) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexRow,
        RescriptUi.gapMd,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs, RescriptUi.flex1])}>
        {props.children->Option.getOr(Bindings.ReactElements.undefined)}
      </Bindings.NativeView>
      {React.jsx(
        SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("md"),
          "style": JsValue.toUnknown([
            RescriptUi.z10,
            Style.Object(RescriptUi.textContrastLow(t.atoms)),
          ]),
        },
      )}
    </Bindings.NativeView>
  })
}

let \"Content" = Content.make

let \"Default" = React.component(({labeler, ?style}: defaultProps) => {
  let creator = Profile.labelerCreator(labeler)
  <Outer style=?style>
    <Avatar avatar={Profile.avatar(creator)} />
    <Content>
      <Title
        value={Moderation.getLabelingServiceTitle({
          displayName: Profile.displayName(creator)->Nullable.fromOption,
          handle: Profile.handle(creator),
        })}
      />
      <Description value=?{Profile.description(creator)} handle={Profile.handle(creator)} />
      {switch Profile.labelerLikeCount(labeler) {
      | Nullable.Value(likeCount) if JsValue.isTruthy(likeCount) => <LikeCount likeCount />
      | _ => React.null
      }}
    </Content>
  </Outer>
})

let \"Link" = React.component(({children, labeler}: linkProps) => {
  let {translate: l} = Lingui.useLingui()
  let creator = Profile.labelerCreator(labeler)
  <InternalLink
    to={{screen: #Profile, params: {"name": Profile.did(creator)}}}
    label={l(
      Lingui.msgTag`View the labeling service provided by @${Lingui.Text(Profile.handle(creator))}`,
    )}
  >
    {children}
  </InternalLink>
})

let \"DefaultSkeleton" = React.component((_props: emptyProps) =>
  <Bindings.NativeView>
    <RescriptUi.Text>{React.string("Loading")}</RescriptUi.Text>
  </Bindings.NativeView>
)

let \"Loader" = React.component(({did, ?loading, ?error, component}: loaderProps) => {
  let loading = loading->Option.getOr(\"DefaultSkeleton")
  let {isLoading, data, error: queryError} = useLabelerInfoQuery({"did": did})
  if isLoading {
    JsValue.isTruthy(loading) ? React.jsx(loading, {}) : React.null
  } else if JsValue.isTruthy(queryError) || !JsValue.isTruthy(data) {
    switch error {
    | Some(component) if JsValue.isTruthy(component) =>
      React.jsx(
        component,
        {
          error: queryError
          ->Nullable.toOption
          ->Option.flatMap(error => error.message)
          ->Option.filter(JsValue.isTruthy)
          ->Option.getOr("Unknown error"),
        },
      )
    | _ => React.null
    }
  } else {
    switch data {
    | Nullable.Value(labeler) => React.jsx(component, {labeler: labeler})
    | _ => React.null
    }
  }
})
