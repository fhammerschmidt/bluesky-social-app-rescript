type links = array<ProfileLinkTypes.profileLink>
type writeProfileLinks = (string, links, links) => promise<ProfileLinksState.writeResult>
type setOwnProfileLinksCache = (string, links, array<Record.recordRef>) => unit

type saveArgs = {
  isSavingRef: React.ref<bool>,
  setIsSaving: bool => unit,
  setImageError: string => unit,
  linksDirty: bool,
  editedLinks: option<links>,
  storedLinks: Nullable.t<links>,
  writeProfileLinks: writeProfileLinks,
  updateProfileMutation: ProfileUpdate.params => promise<unit>,
  profile: ProfileModeration.view,
  displayName: string,
  description: string,
  pronouns: string,
  initialPronouns: string,
  newUserAvatar: SelectDialogImage.image,
  newUserBanner: SelectDialogImage.image,
  ax: PostUi.analytics,
  setOwnProfileLinksCache: setOwnProfileLinksCache,
  control: DialogTypes.context,
  onUpdate: option<unit => unit>,
  l: Lingui.descriptor => string,
  i18n: Lingui.i18n,
}

type log = {message: string}
@module("#/logger") @scope("logger") external logError: (string, log) => unit = "error"

@send
external logPronounChange: (PostUi.analytics, string, PronounSuggestions.change) => unit = "metric"

let saveProfile = (args: saveArgs) =>
  NativeControl.tryCatchSync(
    () => {
      if args.isSavingRef.current {
        Promise.resolve()
      } else {
        args.isSavingRef.current = true
        args.setIsSaving(true)
        args.setImageError("")
        let run = async () => {
          let did = ProfileModeration.did(args.profile)
          let existing = args.storedLinks->Nullable.toOption->Option.getOr([])
          let nextLinks = args.linksDirty ? args.editedLinks : None
          // The profile can only refer to the link records once they have been saved.
          let written = switch nextLinks {
          | Some(links) => Some(await args.writeProfileLinks(did, links, existing))
          | None => None
          }
          let updates: BskyProfile.record = {
            displayName: String.trimEnd(args.displayName),
            description: String.trimEnd(args.description),
          }

          // Presence is part of ProfileUpdate's typed patch contract.
          if args.pronouns !== args.initialPronouns {
            updates.pronouns = Some(String.trim(args.pronouns))
          }
          switch written {
          | Some(written) =>
            updates.links = written.refs->Array.length > 0
              ? Some(written.refs :> array<BskyProfile.strongRef>)
              : None
          | None => ()
          }
          await args.updateProfileMutation({
            profile: args.profile,
            updates: ProfileUpdate.Values(updates),
            newUserAvatar: ?ReactElements.optionalNullProp(args.newUserAvatar),
            newUserBanner: ?ReactElements.optionalNullProp(args.newUserBanner),
          })
          let suggestions =
            PronounsDialog.\"PRONOUN_SUGGESTIONS"->Array.map(s => Lingui.translate(args.i18n, s))
          switch PronounSuggestions.describePronounsChange(
            args.initialPronouns,
            args.pronouns,
            suggestions,
          ) {
          | Some(change) => logPronounChange(args.ax, "profile:pronouns:save", change)
          | None => ()
          }
          switch (nextLinks, written) {
          | (Some(nextLinks), Some(written)) =>
            Metrics.logProfileLinkChanges(
              args.ax,
              existing,
              nextLinks->Array.mapWithIndex((link, index) => {
                let reference = written.refs->Array.getUnsafe(index)
                {...link, uri: reference.uri}
              }),
            )
            args.setOwnProfileLinksCache(did, nextLinks, written.refs)
            await written.deleteRemoved()
          | _ => ()
          }
          args.control.close(Some(() => args.onUpdate->Option.forEach(f => f())))
          RescriptUi.Toast.showDefault(
            React.string(args.l(Lingui.msg({message: "Profile updated", context: "toast"}))),
          )
        }
        run()->JsPromise.catchMap(reason => {
          logError("Failed to update user profile", {message: JsValue.toString(reason)})

          // The successful transaction stays locked while the dialog closes.
          args.isSavingRef.current = false
          args.setIsSaving(false)
        })
      }
    },
    reason => JsPromise.makeRaw((_resolve, reject) => reject(reason)),
  )
