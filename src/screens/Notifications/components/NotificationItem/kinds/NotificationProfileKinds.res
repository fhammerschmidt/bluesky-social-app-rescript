module Style = NativeStyle
module Types = GroupedNotificationTypes

let useCacheProfile = profile => {
  let queryClient = ReactQuery.useQueryClient()
  () => UnstableProfileCache.unstableCacheProfileView(queryClient, profile)
}

let named = (descriptor, actor) =>
  Lingui.transWithComponents(descriptor, dict{"0": <NotificationText.NameLink profile=actor />})

let followIcon = SvgIconNotification.\"NotificationFollowSmall_Filled_Corner0_Rounded"
let verifyIcon = SvgIconNotification.\"NotificationVerifiedSmall_Filled_Corner0_Rounded"
let packIcon = SvgIconNotification.\"NotificationStarterPackSmall_Filled_Corner0_Rounded"

module SingleFollow = {
  @react.component
  let make = (~actor, ~starterPack, ~id, ~isRead, ~indexedAt) => {
    let cacheProfile = useCacheProfile(actor)
    <Root
      href={PostUi.makeProfileLink(actor, [])}
      isRead
      accessible=false
      onBeforePress=cacheProfile
      testID={"notification-follow-" ++ id}
    >
      <Avatar profile=actor icon=followIcon tone=#follow />
      <Root.ContentView>
        <NativeView style={Style.Array([RescriptUi.gapXs])}>
          <NotificationProfile.Headline
            button={<NotificationProfile.FollowButtonView
              profile=actor logContext=#NotificationFollowRow
            />}
          >
            <NotificationText.Primary>
              {named(Lingui.msg({message: "<0/> followed you"}), actor)}
            </NotificationText.Primary>
          </NotificationProfile.Headline>
          {switch starterPack {
          | Some(starterPack)
            if NotificationProfile.getStarterPackName(starterPack)->Option.mapOr(false, name =>
              name !== ""
            ) =>
            <NotificationProfile.ViaStarterPackView starterPack />
          | _ => <NotificationProfile.SocialProofView profile=actor variant=#long />
          }}
        </NativeView>
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Root>
  }
}

@module("#/lib/routes/links") @variadic
external makeAccountLink: (SessionAccount.t, array<string>) => string = "makeProfileLink"

@inline(never)
let groupPair = (translate, name, secondName) =>
  translate(Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} followed you`)

@inline(never)
let groupOther = (translate, name, others) =>
  translate(
    Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
      Lingui.pluralText(others, {one: "# other", other: "# others"}),
    )} followed you`,
  )

@inline(never)
let richOthers = (actor, others) =>
  Lingui.transWithComponents(
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> followed you`,
    }),
    dict{
      "0": <NotificationText.NameLink profile=actor />,
      "1": <NotificationText.StrongText>{React.null}</NotificationText.StrongText>,
    },
  )

module GroupedFollow = {
  @react.component
  let make = (~notification: Types.groupNotification, ~id, ~indexedAt) => {
    let {translate} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let navigation = ReactNavigation.useNavigation()
    let names = Group.useAudience(notification)
    let (actor, label, rich) = switch names {
    | Pair({actor, name, second, secondName}) => (
        actor,
        groupPair(translate, name, secondName),
        Lingui.transWithComponents(
          Lingui.msg({message: "<0/> and <1/> followed you"}),
          dict{
            "0": <NotificationText.NameLink profile=actor />,
            "1": <NotificationText.NameLink profile=second />,
          },
        ),
      )
    | Others({actor, name, others}) => (
        actor,
        groupOther(translate, name, others),
        richOthers(actor, others),
      )
    | Single({actor, name}) => (actor, groupOther(translate, name, 0.0), richOthers(actor, 0.0))
    }
    let href = switch currentAccount {
    | Some(account) => makeAccountLink(account, ["followers"])
    | None => PostUi.makeProfileLink(actor, [])
    }
    let accessibilityActions =
      currentAccount->Option.map((_): array<NativeEvents.accessibilityActionInfo> => [
        {name: "viewFollowers", label: translate(Lingui.msgTag`View all followers`)},
      ])
    <Group
      notification
      href
      label
      toggleOnPress=true
      accessibilityActions=?accessibilityActions
      onAccessibilityAction={event => {
        switch (event.nativeEvent["actionName"], currentAccount) {
        | ("viewFollowers", Some(account)) =>
          ReactNavigation.push(navigation, "ProfileFollowers", {"name": account.did})
        | _ => ()
        }
      }}
      testID={"notification-follow-" ++ id}
    >
      <Avatar.GlyphView glyph=#follow />
      <Root.ContentView>
        <Group.AvatarRowView />
        <NotificationText.Primary>{rich}</NotificationText.Primary>
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Group>
  }
}

module FollowRow = {
  @react.component
  let make = (~notification: Types.groupNotification) =>
    switch notification {
    | GroupFollow({id, isRead, indexedAt, count, actors, ?starterPack}) =>
      if count > 1.0 {
        <GroupedFollow notification id indexedAt />
      } else {
        let actor = Types.asArray(actors)[0]->Option.getOrThrow
        <SingleFollow actor starterPack id isRead indexedAt />
      }
    | _ => React.null
    }
}

@inline(never)
let followBackLabel = (translate, name, starterPackName) =>
  switch starterPackName {
  | Some(starterPackName) if starterPackName !== "" =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} followed you back via starter pack ${Lingui.Text(
        starterPackName,
      )}`,
    )
  | _ => translate(Lingui.msgTag`${Lingui.Text(name)} followed you back`)
  }

module FollowBackRow = {
  @react.component
  let make = (~actor, ~starterPack, ~id, ~isRead, ~indexedAt) => {
    let {translate} = Lingui.useLingui()
    let name = NotificationText.useDisplayName(actor)
    let cacheProfile = useCacheProfile(actor)
    let starterPackName = starterPack->Option.flatMap(NotificationProfile.getStarterPackName)
    <Root
      href={PostUi.makeProfileLink(actor, [])}
      isRead
      label={followBackLabel(translate, name, starterPackName)}
      onBeforePress=cacheProfile
      style=RescriptUi.alignCenter
      testID={"notification-followBack-" ++ id}
    >
      <Avatar profile=actor icon=followIcon tone=#follow />
      <Root.ContentView style=RescriptUi.gap2xs>
        <NotificationText.Primary>
          {named(Lingui.msg({message: "<0/> followed you back! 🎉"}), actor)}
        </NotificationText.Primary>
        {switch starterPack {
        | Some(starterPack) => <NotificationProfile.ViaStarterPackView starterPack />
        | None => ReactElements.falseNode
        }}
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Root>
  }
}

type verification = Verified | Unverified

@inline(never)
let verificationLabel = (mode, translate, name) =>
  switch mode {
  | Verified => translate(Lingui.msgTag`${Lingui.Text(name)} verified you`)
  | Unverified =>
    translate(Lingui.msgTag`${Lingui.Text(name)} removed their verification from your account`)
  }

module VerificationRow = {
  @react.component
  let make = (~mode, ~actor, ~id, ~isRead, ~indexedAt) => {
    let {translate} = Lingui.useLingui()
    let name = NotificationText.useDisplayName(actor)
    let cacheProfile = useCacheProfile(actor)
    let (tag, tone, message) = switch mode {
    | Verified => ("verified", #follow, Lingui.msg({message: "<0/> verified you"}))
    | Unverified => (
        "unverified",
        #neutral,
        Lingui.msg({message: "<0/> removed their verification from your account"}),
      )
    }
    <Root
      href={PostUi.makeProfileLink(actor, [])}
      isRead
      label={verificationLabel(mode, translate, name)}
      onBeforePress=cacheProfile
      style=RescriptUi.alignCenter
      testID={"notification-" ++ tag ++ "-" ++ id}
    >
      <Avatar profile=actor icon=verifyIcon tone />
      <Root.ContentView>
        <NotificationText.Primary>{named(message, actor)}</NotificationText.Primary>
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Root>
  }
}

module StarterPackJoinedRow = {
  @react.component
  let make = (~actor, ~starterPack, ~id, ~isRead, ~indexedAt) => {
    let cacheProfile = useCacheProfile(actor)
    <Root
      href={PostUi.makeProfileLink(actor, [])}
      isRead
      accessible=false
      onBeforePress=cacheProfile
      testID={"notification-starterPackJoined-" ++ id}
    >
      <Avatar profile=actor icon=packIcon tone=#follow />
      <Root.ContentView style=RescriptUi.gapSm>
        <NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignStart, RescriptUi.gap2xl])}
        >
          <NotificationText.Primary style=RescriptUi.flex1>
            {named(Lingui.msg({message: "<0/> signed up with your starter pack"}), actor)}
          </NotificationText.Primary>
          <NotificationProfile.SayHelloView profile=actor />
        </NativeView>
        <NotificationProfile.StarterPackCardView starterPack />
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Root>
  }
}

module ContactMatchRow = {
  @react.component
  let make = (~actor, ~id, ~isRead, ~indexedAt) => {
    let cacheProfile = useCacheProfile(actor)
    <Root
      href={PostUi.makeProfileLink(actor, [])}
      isRead
      accessible=false
      onBeforePress=cacheProfile
      style=RescriptUi.alignCenter
      testID={"notification-contactMatch-" ++ id}
    >
      <Avatar profile=actor icon=SvgIconContacts.\"Contacts_Filled_Corner2_Rounded" tone=#follow />
      <Root.ContentView>
        <NotificationProfile.Headline
          button={<NotificationProfile.FollowButtonView
            profile=actor logContext=#NotificationContactMatchRow
          />}
        >
          <NotificationText.Primary>
            {named(Lingui.msg({message: "Your contact <0/> is on Bluesky"}), actor)}
          </NotificationText.Primary>
        </NotificationProfile.Headline>
        <NotificationText.TimestampText date=indexedAt />
      </Root.ContentView>
    </Root>
  }
}
