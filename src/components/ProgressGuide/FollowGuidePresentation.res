module Style = NativeStyle

module HeaderTop = {
  type props = {guide?: ProgressGuide.guide}

  @react.componentWithProps
  let make = ({?guide}: props) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let control = BadgeUi.useDialogContext()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.pxLg,
        RescriptUi.relative,
        RescriptUi.flexRow,
        RescriptUi.justifyBetween,
        RescriptUi.alignCenter,
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.z10,
          RescriptUi.textLg,
          RescriptUi.fontBold,
          RescriptUi.leadingTight,
          Style.Object(theme.atoms.text_contrast_high),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Find people to follow`)}
      </RescriptUi.Text>
      {switch guide {
      | Some(guide) =>
        let numFollows = ProgressGuide.numFollows(guide)
        <NativeView.Styled
          style={AppEnv.isWeb
            ? Style.Object(dict{"paddingRight": JsValue.toUnknown(36)})
            : Style.False}
        >
          <Task
            current={numFollows + 1.}
            total=11.
            title={`${Float.toString(numFollows)} / 10`}
            tabularNumsTitle=true
          />
        </NativeView.Styled>
      | None => React.null
      }}
      {if AppEnv.isWeb {
        <FollowGuideUi.Button
          label={translate(Lingui.msgTag`Close`)}
          size=#small
          shape=#round
          variant=#ghost
          color=#secondary
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.z20,
            RescriptUi.web(Style.Object(dict{"right": JsValue.toUnknown(8)})),
            RescriptUi.native(Style.Object(dict{"right": JsValue.toUnknown(0)})),
            RescriptUi.native(
              Style.Object(
                dict{
                  "height": JsValue.toUnknown(32),
                  "width": JsValue.toUnknown(32),
                  "borderRadius": JsValue.toUnknown(16),
                },
              ),
            ),
          ])}
          onPress={() => control->BadgeUi.close}
        >
          <FollowGuideUi.Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#md />
        </FollowGuideUi.Button>
      } else {
        React.null
      }}
    </NativeView.Styled>
  }
}

module Tab = {
  type props = InterestTabsUi.tabProps

  @react.componentWithProps
  let make = ({onSelectTab, interest, active, index, interestsDisplayName, onLayout}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let label = active
      ? translate(
          Lingui.msg({
            message: `Search for "${interestsDisplayName}" (active)`,
            comment: "Accessibility label for a tab that searches for accounts in a category (e.g. Art, Video Games, Sports, etc.) that are suggested for the user to follow. The tab is currently selected.",
          }),
        )
      : translate(
          Lingui.msg({
            message: `Search for "${interestsDisplayName}"`,
            comment: "Accessibility label for a tab that searches for accounts in a category (e.g. Art, Video Games, Sports, etc.) that are suggested for the user to follow. The tab is not currently active and can be selected.",
          }),
        )
    <NativeView.DetailedLayout
      key=interest
      onLayout={event =>
        onLayout(index, event.nativeEvent.layout.x, event.nativeEvent.layout.width)}
    >
      <FollowGuideUi.InteractiveButton label onPress={() => onSelectTab(index)}>
        {({hovered, pressed}: RescriptUi.interaction) => {
          let highlighted = active || hovered || pressed
          <NativeView.Styled
            style={Style.Array([
              RescriptUi.roundedFull,
              RescriptUi.pxLg,
              RescriptUi.pySm,
              RescriptUi.border,
              highlighted
                ? Style.Array([
                    Style.Object(theme.atoms.bg_contrast_25),
                    Style.Object(
                      dict{
                        "borderColor": JsValue.toUnknown(
                          RescriptUi.backgroundColor(theme.atoms.bg_contrast_25),
                        ),
                      },
                    ),
                  ])
                : Style.Array([
                    Style.Object(theme.atoms.bg),
                    Style.Object(theme.atoms.border_contrast_low),
                  ]),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.fontMedium,
                Style.Object(highlighted ? theme.atoms.text : theme.atoms.text_contrast_medium),
              ])}
            >
              {React.string(interestsDisplayName)}
            </RescriptUi.Text>
          </NativeView.Styled>
        }}
      </FollowGuideUi.InteractiveButton>
    </NativeView.DetailedLayout>
  }

  let make = React.memo(make)
}

module CardOuter = {
  type props = {children: React.element, style: Style.t}

  @react.componentWithProps
  let make = ({children, style}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.pyMd,
        RescriptUi.pxLg,
        RescriptUi.borderT,
        Style.Object(theme.atoms.border_contrast_low),
        style,
      ])}
    >
      {children}
    </NativeView.Styled>
  }
}

module FollowProfileCardInner = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: Nullable.t<ProfileModeration.options>,
    onFollow?: unit => unit,
    noBorder?: bool,
    position: int,
    recSource?: [#Search],
    recId?: string,
    isGuide: bool,
  }

  @react.componentWithProps
  let make = (
    {profile, moderationOpts, ?onFollow, ?noBorder, position, ?recSource, ?recId, isGuide}: props,
  ) => {
    let control = BadgeUi.useDialogContext()
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    <FollowGuideUi.CardLink
      profile style={Style.Array([RescriptUi.flex1])} onPress={() => control->BadgeUi.close}
    >
      {({hovered, pressed}: RescriptUi.interaction) =>
        <CardOuter
          style={Style.Array([
            RescriptUi.flex1,
            switch noBorder {
            | Some(true) => RescriptUi.borderT0
            | Some(false) => Style.False
            | None => Style.Undefined
            },
            hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
          ])}
        >
          <ProfileCardUi.Outer>
            <ProfileCardUi.Header>
              <FollowGuideUi.CardAvatar disabledPreview={!AppEnv.isWeb} profile moderationOpts />
              <FollowGuideUi.CardNameAndHandle profile moderationOpts />
              <FollowGuideUi.FollowButton
                profile
                moderationOpts
                logContext=#PostOnboardingFindFollows
                shape=#round
                onPress={() => {
                  analytics->PostUi.metric(
                    "suggestedUser:follow",
                    dict{
                      "logContext": JsValue.toUnknown(
                        isGuide ? "ProgressGuide" : "SeeMoreSuggestedUsers",
                      ),
                      "location": JsValue.toUnknown("Card"),
                      "recSource": JsValue.toUnknown(recSource),
                      "recId": JsValue.toUnknown(recId),
                      "position": JsValue.toUnknown(position),
                      "suggestedDid": JsValue.toUnknown(ProfileModeration.did(profile)),
                      "category": JsValue.toUnknown(Null.null),
                    },
                  )
                  onFollow->Option.forEach(callback => callback())
                }}
                colorInverted=true
              />
            </ProfileCardUi.Header>
            <FollowGuideUi.CardDescription profile numberOfLines=2. />
          </ProfileCardUi.Outer>
        </CardOuter>}
    </FollowGuideUi.CardLink>
  }
}

module FollowProfileCard = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: Nullable.t<ProfileModeration.options>,
    noBorder?: bool,
    position: int,
    recSource?: [#Search],
    recId?: string,
    isGuide: bool,
  }

  @react.componentWithProps
  let make = ({profile, moderationOpts, ?noBorder, position, ?recSource, ?recId, isGuide}: props) =>
    <FollowProfileCardInner profile moderationOpts ?noBorder position ?recSource ?recId isGuide />

  let make = React.memo(make)
}

module SearchInput = {
  type props = {onChangeText: string => unit, onEscape: unit => unit, value: string}

  @react.componentWithProps
  let make = ({onChangeText, onEscape, value}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let {
      state: hovered,
      onIn: onMouseEnter,
      onOut: onMouseLeave,
    } = UseInteractionState.useInteractionState()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let interacted = hovered || focused
    let style = Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapSm,
      RescriptUi.pxLg,
      RescriptUi.pyXs,
    ])
    let content =
      <>
        {React.jsx(
          SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(
              interacted ? theme.palette.primary_500 : RescriptUi.contrast300(theme.palette),
            ),
          },
        )}
        <NativeTextInput.SearchField
          placeholder={translate(Lingui.msgTag`Search by name or interest`)}
          value
          onChangeText
          onFocus
          onBlur
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.pyMd,
            RescriptUi.textMd,
            Style.Object(theme.atoms.text),
          ])}
          placeholderTextColor={RescriptUi.contrast500(theme.palette)}
          keyboardAppearance={RescriptUi.themeName(theme) === "light" ? #light : #dark}
          returnKeyType=#search
          clearButtonMode=#"while-editing"
          maxLength=50.
          onKeyPress={event =>
            if event.nativeEvent["key"] === "Escape" {
              onEscape()
            }}
          autoCorrect=false
          autoComplete=#off
          autoCapitalize=#none
          accessibilityLabel={translate(Lingui.msgTag`Search profiles`)}
          accessibilityHint={translate(Lingui.msgTag`Searches for profiles`)}
        />
      </>
    if AppEnv.isWeb {
      <NativeView.Interactive onMouseEnter onMouseLeave style>{content}</NativeView.Interactive>
    } else {
      <NativeView.Styled style>{content}</NativeView.Styled>
    }
  }
}

module Header = {
  type props = {
    guide?: ProgressGuide.guide,
    listRef: React.ref<Nullable.t<FollowGuideUi.listMethods>>,
    onSelectTab: string => unit,
    searchText: string,
    setHeaderHeight: float => unit,
    setSearchText: string => unit,
    interests: array<string>,
    selectedInterest: string,
    interestsDisplayNames: dict<string>,
  }

  @react.componentWithProps
  let make = (
    {
      ?guide,
      listRef,
      searchText,
      onSelectTab,
      setHeaderHeight,
      setSearchText,
      interests,
      selectedInterest,
      interestsDisplayNames,
    }: props,
  ) => {
    let theme = RescriptUi.useTheme()
    let control = BadgeUi.useDialogContext()
    <NativeView.StyledLayout
      onLayout={event => setHeaderHeight(event.nativeEvent["layout"].height)}
      style={Style.Array([
        RescriptUi.relative,
        RescriptUi.web(RescriptUi.ptLg),
        RescriptUi.native(RescriptUi.pt4xl),
        RescriptUi.pbXs,
        RescriptUi.borderB,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg),
      ])}
    >
      <HeaderTop ?guide />
      <NativeView.Styled style={Style.Array([RescriptUi.web(RescriptUi.ptXs), RescriptUi.pbXs])}>
        <SearchInput
          value=searchText
          onChangeText={text => {
            setSearchText(text)
            listRef.current
            ->Nullable.toOption
            ->Option.forEach(list =>
              list->AddMembersFlowUi.scrollToOffset({offset: 0., animated: false})
            )
          }}
          onEscape={control->BadgeUi.closeCallback}
        />
        <InterestTabs
          onSelectTab
          interests
          selectedInterest
          disabled={JsValue.isTruthy(searchText)}
          interestsDisplayNames
          tabComponent=Tab.make
        />
      </NativeView.Styled>
    </NativeView.StyledLayout>
  }

  let make = React.memo(make)
}

module ProfileCardSkeleton = {
  type props = {}

  @react.componentWithProps
  let make = (_: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.pyMd,
        RescriptUi.pxLg,
        RescriptUi.gapMd,
        RescriptUi.alignCenter,
        RescriptUi.flexRow,
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.roundedFull,
          Style.Object(dict{"width": JsValue.toUnknown(42), "height": JsValue.toUnknown(42)}),
          Style.Object(theme.atoms.bg_contrast_25),
        ])}
      />
      <NativeView.Styled style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
        <NativeView
          style={Style.Array([
            RescriptUi.roundedXs,
            Style.Object(dict{"width": JsValue.toUnknown(80), "height": JsValue.toUnknown(14)}),
            Style.Object(theme.atoms.bg_contrast_25),
          ])}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.roundedXs,
            Style.Object(dict{"width": JsValue.toUnknown(120), "height": JsValue.toUnknown(10)}),
            Style.Object(theme.atoms.bg_contrast_25),
          ])}
        />
      </NativeView.Styled>
    </NativeView.Styled>
  }
}

module Empty = {
  type props = {message: string}

  @react.componentWithProps
  let make = ({message}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.pLg,
        RescriptUi.pyXl,
        RescriptUi.alignCenter,
        RescriptUi.gapMd,
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.italic,
          Style.Object(theme.atoms.text_contrast_high),
        ])}
      >
        {React.string(message)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textXs,
          Style.Object(RescriptUi.textContrastLow(theme.atoms)),
        ])}
      >
        {React.string("(╯°□°)╯︵ ┻━┻")}
      </RescriptUi.Text>
    </NativeView.Styled>
  }
}
