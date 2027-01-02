type props = {tag: string, display: string, authorHandle?: string, textStyle: NativeStyle.t}

@react.componentWithProps
let make = ({tag, display, ?authorHandle, textStyle}: props) => {
  let translate = Lingui.useLingui().translate
  let preferencesQuery = PreferenceQueries.usePreferencesQuery()
  let isPreferencesLoading = ReactQuery.fullLoadingObserved(preferencesQuery)
  let preferences = ReactQuery.fullData(preferencesQuery)
  let upsert = PreferenceMutations.useUpsertMutedWordsMutation()
  let remove = PreferenceMutations.useRemoveMutedWordsMutation()
  let navigation = ReactNavigation.useNavigation()
  let {openComposer} = UseOpenComposer.useOpenComposer()
  let isCashtag = tag->String.startsWith("$")
  let label = isCashtag
    ? translate(Lingui.msgTag`Cashtag ${Text(tag)}`)
    : translate(Lingui.msgTag`Hashtag ${Text(tag)}`)
  let hint = AppEnv.isNative
    ? translate(Lingui.msgTag`Long press to open tag menu for ${Text(isCashtag ? tag : `#${tag}`)}`)
    : translate(Lingui.msgTag`Click to open tag menu for ${Text(isCashtag ? tag : `#${tag}`)}`)
  let postWithTagLabel = translate(Lingui.msgTag`Post with ${Text(display)}`)
  let copyTagLabel = translate(Lingui.msgTag`Copy ${Text(display)}`)
  let mutedWords =
    preferences->Option.flatMap(prefs => SdkModerationTypes.mutedWords(prefs.moderationPrefs))
  let matchesTag = (word: SdkModerationTypes.mutedWord) =>
    word.value == tag && word.targets->Array.includes("tag")
  let matched = switch mutedWords->Option.flatMap(words => words->Array.find(matchesTag)) {
  | Some(_) => true
  | None =>
    upsert.variables
    ->Nullable.toOption
    ->Option.flatMap(words => words->Array.find(matchesTag))
    ->Option.isSome
  }
  let isMuted =
    matched &&
    !(
      remove.variables
      ->Nullable.toOption
      ->Option.map(words => words->Array.some(word => JsValue.isTruthy(word) && word.value == tag))
      ->Option.getOr(false)
    )
  let removeableMuteWords = React.useMemo2(() =>
    mutedWords
    ->Option.map(words => words->Array.filter(word => word.value == tag))
    ->Option.getOr([])
  , (tag, mutedWords))
  let to = LinkBehavior.Route({screen: "Hashtag", params: dict{"tag": Url.encodeURIComponent(tag)}})
  let muteLabel = isMuted
    ? translate(Lingui.msgTag`Unmute ${Text(isCashtag ? tag : `#${tag}`)}`)
    : translate(Lingui.msgTag`Mute ${Text(isCashtag ? tag : `#${tag}`)}`)
  <Menu.RootView>
    <Menu.TriggerView label hint>
      {child => {
        switch child {
        | MenuTypes.Native({props: menuProps}) =>
          let onPress = _event => NativeEvents.Void
          let onLongPress = Link.createStaticClick(event => {
            menuProps.onPress(event)
            NativeEvents.Void
          }).onPress
          React.jsx(
            Link.InlineText.make,
            Link.withTagTriggerProps(
              {to: to},
              menuProps,
              {
                onPress,
                onLongPress,
                accessibilityHint: hint,
                label,
                style: textStyle,
                emoji: true,
                children: React.string(display),
              },
            ),
          )
        | Web({props: menuProps}) =>
          let onPress = event => {
            if AppEnv.isWeb {
              Link.createStaticClickIfUnmodified(_ => {
                if !AppEnv.isNative {
                  menuProps.onPress()
                }
                NativeEvents.Void
              })["onPress"](event)
            } else {
              NativeEvents.Void
            }
          }
          let onLongPress = Link.createStaticClick(_ => {
            menuProps.onPress()
            NativeEvents.Void
          }).onPress
          React.jsx(
            Link.InlineText.make,
            Link.withTagTriggerProps(
              {to: to},
              menuProps,
              {
                onPress,
                onLongPress,
                accessibilityHint: hint,
                label,
                style: textStyle,
                emoji: true,
                children: <NativeControls.MenuAnchorText ref={menuProps.ref}>
                  {React.string(display)}
                </NativeControls.MenuAnchorText>,
              },
            ),
          )
        }
      }}
    </Menu.TriggerView>
    <Menu.OuterView>
      <Menu.GroupView>
        <Menu.ItemView
          label={translate(Lingui.msgTag`See ${Text(isCashtag ? tag : `#${tag}`)} posts`)}
          onPress={_ =>
            navigation->ReactNavigation.push("Hashtag", {"tag": Url.encodeURIComponent(tag)})}
        >
          <Menu.ItemTextView>
            {isCashtag
              ? Lingui.trans(Lingui.msgTag`See ${Text(tag)} posts`)
              : Lingui.trans(Lingui.msgTag`See #${Text(tag)} posts`)}
          </Menu.ItemTextView>
          <Menu.ItemIconView
            icon={SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"}
          />
        </Menu.ItemView>
        {switch authorHandle {
        | Some(author) if author != "" && !Handles.isInvalidHandle(author) =>
          <Menu.ItemView
            label={translate(Lingui.msgTag`See ${Text(isCashtag ? tag : `#${tag}`)} posts by user`)}
            onPress={_ =>
              navigation->ReactNavigation.push(
                "Hashtag",
                {"tag": Url.encodeURIComponent(tag), "author": author},
              )}
          >
            <Menu.ItemTextView>
              {isCashtag
                ? Lingui.trans(Lingui.msgTag`See ${Text(tag)} posts by user`)
                : Lingui.trans(Lingui.msgTag`See #${Text(tag)} posts by user`)}
            </Menu.ItemTextView>
            <Menu.ItemIconView icon={SvgIconPerson.\"Person_Stroke2_Corner0_Rounded"} />
          </Menu.ItemView>
        | _ => React.null
        }}
      </Menu.GroupView>
      <Menu.DividerView />
      <Menu.GroupView>
        <Menu.ItemView
          label=postWithTagLabel
          onPress={_ => openComposer({text: `${display} `, logContext: #Hashtag})}
        >
          <Menu.ItemTextView>{React.string(postWithTagLabel)}</Menu.ItemTextView>
          <Menu.ItemIconView icon={SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded"} />
        </Menu.ItemView>
      </Menu.GroupView>
      <Menu.DividerView />
      <Menu.GroupView>
        <Menu.ItemView
          label=copyTagLabel
          onPress={_ => {
            ExpoClipboard.setStringAsync(display)->ignore
            RescriptUi.Toast.showText(
              translate(Lingui.msgTag`Copied to clipboard`),
              {kind: #success},
            )
          }}
        >
          <Menu.ItemTextView>{React.string(copyTagLabel)}</Menu.ItemTextView>
          <Menu.ItemIconView icon={SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded"} />
        </Menu.ItemView>
      </Menu.GroupView>
      <Menu.DividerView />
      <Menu.ItemView
        label=muteLabel
        onPress={_ => {
          if isMuted {
            ReactQuery.resetMutation(upsert)
            remove.mutateAsync(removeableMuteWords)->ignore
          } else {
            ReactQuery.resetMutation(remove)
            upsert.mutateAsync([{value: tag, targets: ["tag"], actorTarget: "all"}])->ignore
          }
        }}
      >
        <Menu.ItemTextView>{React.string(muteLabel)}</Menu.ItemTextView>
        <Menu.ItemIconView
          icon={isPreferencesLoading ? Loader.make : SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"}
        />
      </Menu.ItemView>
    </Menu.OuterView>
  </Menu.RootView>
}

let \"RichTextTag" = make
