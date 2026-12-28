module Style = NativeStyle

type kind = Group | Reaction | Alert | Follow | Reply | Mention
let mixedKinds = [Group, Reply, Follow, Reaction, Group, Mention, Follow]

let kinds = feed =>
  switch feed {
  | #all | #"people-i-follow" => mixedKinds
  | #conversations => [Reply, Reply, Mention]
  | #activity => [Alert]
  | #followers => []
  }

@unboxed type width = Pixels(float) | Percent(string)
let widthStyle = (width: width) => Style.Object(dict{"width": JsValue.toUnknown(width)})

let dimensions = (width, height) => Style.Object(
  dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(height)},
)

let even = index => Int.mod(index, 2) === 0

module HeadlineWithButton = {
  type props = {button: React.element, children: React.element}
  @module("./Item/profile") external make: React.component<props> = "HeadlineWithButton"
}

module PostControlsSkeleton = {
  let make = PostControls.\"PostControlsSkeleton"
}

module Row = {
  @react.component
  let make = (~style=?, ~children) =>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignStart,
        RescriptUi.pyMd,
        Style.Object(
          dict{
            "gap": JsValue.toUnknown(Root.rowGap),
            "paddingHorizontal": JsValue.toUnknown(Root.rowGutter),
          },
        ),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </NativeView>
}

module Lines = {
  @react.component
  let make = (~widths: array<width>, ~blend=?, ~style) =>
    <NativeView>
      {widths
      ->Array.mapWithIndex((width, index) =>
        <Skeleton.TextLine
          key={Int.toString(index)} blend=?blend style={Style.Array([style, widthStyle(width)])}
        />
      )
      ->React.array}
    </NativeView>
}

module TimestampSkeleton = {
  @react.component
  let make = () => <Lines blend=true style=RescriptUi.textSm widths={[Pixels(48.0)]} />
}

module AvatarRowSkeleton = {
  @react.component
  let make = (~count, ~overflow) =>
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}>
      {Array.fromInitializer(~length=count, index =>
        <Skeleton.Round key={Int.toString(index)} size=AvatarRow.previewAvatarSize />
      )->React.array}
      {overflow
        ? <Skeleton.Box blend=true style={dimensions(24.0, 12.0)} />
        : ReactElements.falseNode}
    </NativeView>
}

module ThumbnailSkeleton = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.roundedMd,
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        dimensions(60.0, 60.0),
      ])}
    />
  }
}

module FollowButtonSkeleton = {
  @react.component
  let make = () => <Skeleton.RoundedPill blend=true size=24.0 style={widthStyle(Pixels(80.0))} />
}

module GroupSkeleton = {
  @react.component
  let make = (~index) => {
    let isEven = even(index)
    <Row>
      <Avatar.IconPlaceholder />
      <Root.ContentView>
        <AvatarRowSkeleton count={isEven ? 4 : 2} overflow=isEven />
        <Lines
          style=RescriptUi.textMd
          widths={isEven ? [Percent("100%"), Percent("30%")] : [Percent("85%")]}
        />
        <Lines
          blend=true
          style=RescriptUi.textSm
          widths={isEven ? [Percent("90%")] : [Percent("100%"), Percent("55%")]}
        />
        <TimestampSkeleton />
      </Root.ContentView>
    </Row>
  }
}

module ReactionSkeleton = {
  @react.component
  let make = (~index, ~isAlert) => {
    let isEven = even(index)
    <Row>
      {isAlert ? <Avatar.AvatarPlaceholder /> : <Avatar.IconPlaceholder />}
      <Root.ContentView>
        {!isAlert ? <AvatarRowSkeleton count=1 overflow=false /> : ReactElements.falseNode}
        <Lines style=RescriptUi.textMd widths={[Percent(isEven ? "75%" : "65%")]} />
        <Lines
          blend=true
          style=RescriptUi.textSm
          widths={isEven ? [Percent("100%"), Percent("40%")] : [Percent("80%")]}
        />
        <TimestampSkeleton />
      </Root.ContentView>
      {isEven
        ? <Root.TrailingView>
            <ThumbnailSkeleton />
          </Root.TrailingView>
        : ReactElements.falseNode}
    </Row>
  }
}

module FollowSkeleton = {
  @react.component
  let make = (~index) => {
    let isEven = even(index)
    <Row>
      <Avatar.AvatarPlaceholder />
      <Root.ContentView>
        <HeadlineWithButton button={<FollowButtonSkeleton />}>
          <Lines style=RescriptUi.textMd widths={[Percent(isEven ? "60%" : "50%")]} />
        </HeadlineWithButton>
        <Lines blend=true style=RescriptUi.textSm widths={[Percent(isEven ? "45%" : "55%")]} />
        <TimestampSkeleton />
      </Root.ContentView>
    </Row>
  }
}

module PostSkeleton = {
  @react.component
  let make = (~index, ~isReply) => {
    let isEven = even(index)
    <Row>
      <Avatar.AvatarPlaceholder />
      <Root.ContentView style={Style.Array([RescriptUi.gapSm])}>
        <NativeView style={Style.Array([RescriptUi.gapXs])}>
          <Skeleton.RowView style={Style.Array([RescriptUi.gapXs])}>
            <Skeleton.TextLine
              style={Style.Array([RescriptUi.textMd, widthStyle(Percent(isEven ? "25%" : "35%"))])}
            />
            <Skeleton.TextLine
              blend=true
              style={Style.Array([RescriptUi.textMd, widthStyle(Percent(isEven ? "35%" : "30%"))])}
            />
          </Skeleton.RowView>
          {isReply
            ? <Lines
                blend=true style=RescriptUi.textMd widths={[Percent(isEven ? "65%" : "75%")]}
              />
            : ReactElements.falseNode}
          <Lines
            blend=true
            style=RescriptUi.textMd
            widths={isEven ? [Percent("100%"), Percent("60%")] : [Percent("80%")]}
          />
          <TimestampSkeleton />
        </NativeView>
        <PostControlsSkeleton style={Style.Object(dict{"marginTop": JsValue.toUnknown(-4.0)})} />
      </Root.ContentView>
    </Row>
  }
}

module FollowerSkeleton = {
  @react.component
  let make = (~index) => {
    let isEven = even(index)
    <Row style={Style.Array([RescriptUi.alignCenter, RescriptUi.pySm])}>
      <Skeleton.Round size=Avatar.avatarSize />
      <Root.ContentView style={Style.Array([RescriptUi.gap0])}>
        <Lines style=RescriptUi.textMd widths={[Percent(isEven ? "40%" : "55%")]} />
        <Lines blend=true style=RescriptUi.textSm widths={[Percent(isEven ? "50%" : "35%")]} />
      </Root.ContentView>
      <Root.TrailingView>
        <FollowButtonSkeleton />
      </Root.TrailingView>
    </Row>
  }
}

module FollowersSkeleton = {
  @react.component
  let make = () => <>
    <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.pyMd])}>
      <Skeleton.TextLine style={Style.Array([RescriptUi.textMd, widthStyle(Pixels(96.0))])} />
    </NativeView>
    {Array.fromInitializer(~length=20, index =>
      <FollowerSkeleton key={Int.toString(index)} index />
    )->React.array}
  </>
}

module TodayHeaderSkeleton = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.pxLg,
        RescriptUi.pySm,
        RowBorders.showRowBorders
          ? Style.Array([RescriptUi.borderB, Style.Object(theme.atoms.border_contrast_low)])
          : Style.False,
      ])}
    >
      <Skeleton.TextLine
        style={Style.Array([RescriptUi.textMd, RescriptUi.fontBold, widthStyle(Pixels(48.0))])}
      />
    </NativeView>
  }
}

module RowSkeleton = {
  @react.component
  let make = (~kind, ~index) =>
    switch kind {
    | Group => <GroupSkeleton index />
    | Reaction => <ReactionSkeleton index isAlert=false />
    | Alert => <ReactionSkeleton index isAlert=true />
    | Follow => <FollowSkeleton index />
    | Reply => <PostSkeleton index isReply=true />
    | Mention => <PostSkeleton index isReply=false />
    }
}

@react.component
let make = (~feed: GroupedNotificationTypes.feed) => {
  let theme = RescriptUi.useTheme()
  switch feed {
  | #followers => <FollowersSkeleton />
  | #all | #"people-i-follow" | #conversations | #activity =>
    let kinds = kinds(feed)
    let counts = Map.make()
    let rows = Array.fromInitializer(~length=12, index => {
      let kind = kinds[Int.mod(index, Array.length(kinds))]->Option.getOrThrow
      let count = counts->Map.get(kind)->Option.getOr(0)
      counts->Map.set(kind, count + 1)->ignore
      <NativeView
        key={Int.toString(index)}
        style={Style.Array([
          index > 0 && RowBorders.showRowBorders
            ? Style.Array([RescriptUi.borderT, Style.Object(theme.atoms.border_contrast_low)])
            : Style.False,
        ])}
      >
        <RowSkeleton kind index=count />
      </NativeView>
    })
    <>
      <TodayHeaderSkeleton />
      {React.array(rows)}
    </>
  }
}

let \"LoadingSkeleton" = make
