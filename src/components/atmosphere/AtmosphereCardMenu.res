module Menu = ConvoUi
type kind = [#article | #photo | #publication]

// Every SDK view supplied here has this shared external URL/ref shape.
type item = {
  uri: string,
  associatedRefs: Nullable.t<array<PublicationUtils.strongRef>>,
  providerId?: string,
}

type linkOptions = {preferNativeApp: bool}

@module("#/lib/hooks/useOpenLink")
external useOpenLink: linkOptions => string => promise<unknown> = "useOpenLink"

type profileParams = {name: string}

type parsedSubject
type reportTarget = {subject: PublicationUtils.strongRef, parsedSubject: parsedSubject}
@get @return(nullable) external nsid: parsedSubject => option<string> = "nsid"

@module("#/components/moderation/ReportDialog")
external getAssociatedReportSubjects: Nullable.t<array<PublicationUtils.strongRef>> => array<
  reportTarget,
> = "getAssociatedReportSubjects"

type reportCopy = {title: string, subtitle: string}

@module("#/components/moderation/ReportDialog")
external useGetCopyForSubject: unit => parsedSubject => reportCopy = "useGetCopyForSubject"

type submitted = {reason?: string}
type reportParams = {subject: PublicationUtils.strongRef, onAfterSubmit?: submitted => unit}
@send external openReport: (LiveViewerUi.reportControl, reportParams) => unit = "open"

type labels = {trigger: string, view: string, report: string}

@inline(never)
let readArticle = (l, provider: AtmosphereProviders.provider) =>
  l(
    Lingui.msg({
      message: `Read on ${provider.name}`,
      comment: "Menu item that opens an article on the platform it was published with, e.g. “Read on Leaflet”",
    }),
  )

@inline(never)
let viewPhoto = (l, provider: AtmosphereProviders.provider) =>
  l(
    Lingui.msg({
      message: `View on ${provider.name}`,
      comment: "Menu item that opens a photo gallery in the app it was posted with, e.g. “View on Grain”",
    }),
  )

let labelsFor = (l, kind, item: item): labels =>
  switch kind {
  | #article =>
    let provider = AtmosphereProviders.getAtmosphereProvider(item.providerId)
    {
      trigger: l(Lingui.msgTag`Article options`),
      view: switch provider {
      | Some(provider) => readArticle(l, provider)
      | None => l(Lingui.msgTag`View article`)
      },
      report: l(Lingui.msgTag`Report article`),
    }
  | #photo =>
    let provider = AtmosphereProviders.getAtmosphereProvider(item.providerId)
    {
      trigger: l(Lingui.msgTag`Photo options`),
      view: switch provider {
      | Some(provider) => viewPhoto(l, provider)
      | None => l(Lingui.msgTag`View photo`)
      },
      report: l(Lingui.msgTag`Report photo`),
    }
  | #publication => {
      trigger: l(Lingui.msgTag`Publication options`),
      view: l(Lingui.msgTag`View publication`),
      report: l(Lingui.msgTag`Report publication`),
    }
  }

let copyUriLabel = (l, collection) =>
  switch collection {
  | "site.standard.document" => l(Lingui.msgTag`Copy article AT URI`)
  | "site.standard.publication" => l(Lingui.msgTag`Copy publication AT URI`)
  | _ => l(Lingui.msgTag`Copy gallery AT URI`)
  }

let articleDevTypes = [
  AtmosphereRecordIdentity.collectionForKind(#article),
  AtmosphereRecordIdentity.collectionForKind(#publication),
]

let photoDevTypes = [AtmosphereRecordIdentity.collectionForKind(#gallery)]
let publicationDevTypes = [AtmosphereRecordIdentity.collectionForKind(#publication)]

let devTypes = kind =>
  switch kind {
  | #article => articleDevTypes
  | #photo => photoDevTypes
  | #publication => publicationDevTypes
  }

type devRecord = {uri: string, collection: string}

let devRecords = (enabled, kind, refs) =>
  if enabled {
    refs
    ->Nullable.toOption
    ->Option.getOr([])
    ->Array.filterMap(({uri}: PublicationUtils.strongRef) =>
      switch RescriptAtproto.AtUri.parseAtUriString(uri) {
      | Parsed({value: {collection: ?Some(collection)}})
        if Array.includes(devTypes(kind), collection) =>
        Some({uri, collection})
      | _ => None
      }
    )
  } else {
    []
  }

type props = {
  @as("type") kind: kind,
  item: item,
  reportableTypes: array<string>,
  author?: ProfileModeration.view,
  variant?: ActionButton.variant,
  includeSharing?: bool,
  children?: React.element,
}

@react.componentWithProps
let make = (
  {kind, item, reportableTypes, ?author, ?variant, ?includeSharing, ?children}: props,
) => {
  let variant = variant->Option.getOr(#filled)
  let includeSharing = includeSharing->Option.getOr(kind === #publication)
  let {translate: l} = Lingui.useLingui()
  let navigation = ReactNavigation.useNavigation()
  let openLink = useOpenLink({preferNativeApp: kind === #photo})
  let {hasSession} = BadgeUi.useSession()
  let analytics = PostUi.useAnalytics()
  let logProfilePress = AtmosphereMetricsContext.useLogProfilePress(#cardMenu)
  let content = AtmosphereMetricsContext.useAtmosphereContentContext()
  let sendFeedback = AtmosphereFeedback.useAtmosphereFeedback()
  let logAction = (action, reportCollection) =>
    AtmosphereMenuMetrics.logOptions(analytics, content, action, reportCollection)
  let menuControl = PostMenuAnchor.useMenuControl()
  let control = AtmosphereMenuMetrics.loggedControl(menuControl, analytics, content, #options)
  let reportDialogControl = LiveViewerUi.useGlobalReportDialogControl()
  let getReportCopy = useGetCopyForSubject()
  let (devModeEnabled, _) = LiveEventContextUi.useDevMode()
  let sharing = AtmosphereShareMenu.useAtmosphereShareMenu({uri: item.uri}, #options)
  let labels = labelsFor(l, kind, item)
  let reportTargets =
    getAssociatedReportSubjects(item.associatedRefs)->Array.filter(({parsedSubject}) =>
      nsid(parsedSubject)->Option.mapOr(false, id => Array.includes(reportableTypes, id))
    )
  let devRecords = devRecords(devModeEnabled, kind, item.associatedRefs)
  <NativeView>
    <PostMenuAnchor.Root control>
      <Menu.Trigger label=labels.trigger>
        {({props}) =>
          AtmosphereShareMenu.trigger(
            props,
            labels.trigger,
            "atmosphereCardMenuTrigger",
            Some(variant),
            <ActionButton.IconView icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} />,
          )}
      </Menu.Trigger>
      <AppThemeProvider>
        <Menu.Outer>
          {includeSharing
            ? <>
                {sharing.items}
                <Menu.Divider />
              </>
            : ReactElements.falseNode}
          {switch sendFeedback {
          | Some(feedback) if hasSession =>
            <>
              <Menu.Group>
                <Menu.Item
                  testID="atmosphereCardShowMore"
                  label={l(Lingui.msgTag`Show more like this`)}
                  onPress={() => {
                    logAction(#showMore, None)
                    AtmosphereFeedback.sendEvent(feedback, None, "app.bsky.feed.defs#requestMore")
                    RescriptUi.Toast.showDefault(
                      React.string(
                        l(
                          Lingui.msg({message: "Feedback sent to feed operator", context: "toast"}),
                        ),
                      ),
                    )
                  }}
                >
                  <Menu.ItemText>
                    {React.string(l(Lingui.msgTag`Show more like this`))}
                  </Menu.ItemText>
                  <ShareMenuItemsUi.ItemIcon
                    icon={SvgIconEmoji.\"EmojiSmile_Stroke2_Corner0_Rounded"} position=#right
                  />
                </Menu.Item>
                <Menu.Item
                  testID="atmosphereCardShowLess"
                  label={l(Lingui.msgTag`Show less like this`)}
                  onPress={() => {
                    logAction(#showLess, None)
                    AtmosphereFeedback.sendEvent(feedback, None, "app.bsky.feed.defs#requestLess")
                    RescriptUi.Toast.showDefault(
                      React.string(
                        l(
                          Lingui.msg({message: "Feedback sent to feed operator", context: "toast"}),
                        ),
                      ),
                    )
                  }}
                >
                  <Menu.ItemText>
                    {React.string(l(Lingui.msgTag`Show less like this`))}
                  </Menu.ItemText>
                  <ShareMenuItemsUi.ItemIcon
                    icon={SvgIconEmoji.\"EmojiSad_Stroke2_Corner0_Rounded"} position=#right
                  />
                </Menu.Item>
              </Menu.Group>
              <Menu.Divider />
            </>
          | _ => ReactElements.falseNode
          }}
          <Menu.Group>
            <Menu.Item
              label=labels.view
              onPress={() => {
                logAction(#viewExternal, None)
                AtmosphereShareMenu.feedback(sendFeedback, "app.bsky.feed.defs#clickthroughItem")
                openLink(item.uri)->ignore
              }}
            >
              <Menu.ItemText>{React.string(labels.view)}</Menu.ItemText>
              <ShareMenuItemsUi.ItemIcon
                icon={SvgIconSquare.\"SquareArrowTopRight_Stroke2_Corner0_Rounded"} position=#right
              />
            </Menu.Item>
            {switch author {
            | Some(author) =>
              <Menu.Item
                label={l(Lingui.msgTag`View author profile`)}
                onPress={() => {
                  logAction(#viewProfile, None)
                  AtmosphereShareMenu.feedback(
                    sendFeedback,
                    "app.bsky.feed.defs#clickthroughAuthor",
                  )
                  let did = ProfileModeration.did(author)
                  logProfilePress(did)
                  ReactNavigation.navigateWithParams(navigation, "Profile", {name: did})->ignore
                }}
              >
                <Menu.ItemText>{React.string(l(Lingui.msgTag`View author profile`))}</Menu.ItemText>
                <ShareMenuItemsUi.ItemIcon
                  icon={SvgIconPerson.\"Person_Stroke2_Corner0_Rounded"} position=#right
                />
              </Menu.Item>
            | None => ReactElements.undefined
            }}
            {children->Option.getOr(ReactElements.undefined)}
          </Menu.Group>
          <Menu.Divider />
          <Menu.Group>
            {if Array.length(reportTargets) > 0 {
              reportTargets
              ->Array.map(({subject, parsedSubject}) => {
                let {title} = getReportCopy(parsedSubject)
                <Menu.Item
                  key=subject.uri
                  label=title
                  onPress={() => {
                    logAction(#report, nsid(parsedSubject))
                    let params = switch sendFeedback {
                    | Some(feedback) => {
                        subject,
                        onAfterSubmit: ({?reason}) =>
                          feedback(
                            "app.bsky.feed.defs#interactionUnspecced",
                            Some(FeedFeedback.Report({reason: ?reason})),
                          ),
                      }
                    | None => {subject: subject}
                    }
                    openReport(reportDialogControl, params)
                  }}
                >
                  <Menu.ItemText>{React.string(title)}</Menu.ItemText>
                  <ShareMenuItemsUi.ItemIcon
                    icon={SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"} position=#right
                  />
                </Menu.Item>
              })
              ->React.array
            } else {
              <Menu.Item label=labels.report disabled=true onPress={() => ()}>
                <Menu.ItemText>{React.string(labels.report)}</Menu.ItemText>
                <ShareMenuItemsUi.ItemIcon
                  icon={SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"} position=#right
                />
              </Menu.Item>
            }}
          </Menu.Group>
          {if Array.length(devRecords) > 0 {
            <>
              <Menu.Divider />
              <Menu.Group>
                {devRecords
                ->Array.map(({uri, collection}) => {
                  let copyLabel = copyUriLabel(l, collection)
                  <Menu.Item
                    key=uri
                    testID="atmosphereCardCopyUri"
                    label=copyLabel
                    onPress={() => {
                      ExpoClipboard.setStringAsync(uri)->ignore
                      RescriptUi.Toast.showRaw(
                        JsValue.toUnknown(l(Lingui.msgTag`Copied to clipboard`)),
                        {kind: #success},
                      )
                    }}
                  >
                    <Menu.ItemText>{React.string(copyLabel)}</Menu.ItemText>
                    <ShareMenuItemsUi.ItemIcon
                      icon={SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded"} position=#right
                    />
                  </Menu.Item>
                })
                ->React.array}
              </Menu.Group>
            </>
          } else {
            ReactElements.falseNode
          }}
        </Menu.Outer>
        {includeSharing ? sharing.dialog : ReactElements.falseNode}
      </AppThemeProvider>
    </PostMenuAnchor.Root>
  </NativeView>
}

let \"AtmosphereCardMenu" = make
