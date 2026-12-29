@tag("kind")
type subject =
  | @as("recommend") Recommend({view: AtmosphereContent.articleView})
  | @as("favorite") Favorite({view: AtmosphereContent.galleryView})
  | @as("subscribe") Subscribe({view: AtmosphereContent.publicationView})

type statefulControl = {
  control: BadgeUi.dialogControl,
  @as("open") open_: subject => unit,
  value: option<subject>,
}

type dialogContext = {atmosphereFirstActionWelcomeDialogControl: statefulControl}

@module("#/components/dialogs/Context")
external useGlobalDialogsControlContext: unit => dialogContext = "useGlobalDialogsControlContext"

let shownTo = Set.make()
let id = NuxQueries.\"Nux"->Dict.getUnsafe("AtmosphereFirstActionWelcomeDialog")
type result = {onCreate: subject => unit}

// Keep the global one-shot scheduling separate from the preview components,
// so cards and the welcome dialog do not form a ReScript module cycle.
let useAtmosphereFirstActionWelcome = (): result => {
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let status = NuxQueries.useNux(id)
  let {mutate: saveNux} = NuxQueries.useSaveNux()
  let {atmosphereFirstActionWelcomeDialogControl: welcome} = useGlobalDialogsControlContext()
  let timeout = React.useRef(None)
  React.useEffect0(() => Some(() => Timer.clearOptionalTimeout(timeout.current)))
  let onCreate = subject =>
    switch (currentAccount, status) {
    | (Some({did}), NuxQueries.Resolved({nux}))
      if !(nux->Option.mapOr(false, nux => nux.completed) && !AppEnv.isDev) &&
      !(shownTo->Set.has(did)) &&
      Option.isNone(timeout.current) =>
      timeout.current = Some(Timer.setTimeout(() => {
          timeout.current = None
          if !(shownTo->Set.has(did)) {
            shownTo->Set.add(did)
            saveNux({id, completed: true, data: None})
            welcome.open_(subject)
          }
        }, 500.0))
    | _ => ()
    }
  {onCreate: onCreate}
}
