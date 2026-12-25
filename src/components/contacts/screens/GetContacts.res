module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Contact = Bindings.ExpoContacts

let maxUploadCount = 1000

// Import notifications for new accounts need an existing profile. Preserve the
// raw existing profile object and the eager image upload promise.
let createProfileRecord = async (pdsClient, onboardingContext: State.context) => {
  let {imageUri, imageMime} = onboardingContext.state.profileStepResults
  let blobPromise = switch (imageUri, imageMime) {
  | (Some(uri), Some(mime)) if Bindings.JsValue.isTruthy(uri) && Bindings.JsValue.isTruthy(mime) =>
    Some(ContactImportUi.uploadBlob(pdsClient, uri, mime))
  | _ => None
  }
  let _ = await RescriptAtproto.Client.call(
    pdsClient,
    Bindings.BskyProfile.upsertProfile,
    async existing => {
      let next: Bindings.BskyProfile.record = switch existing {
      | Nullable.Value(existing) => existing
      | _ => {}
      }
      switch blobPromise {
      | Some(pending) =>
        let res = await pending
        switch res.blob {
        | Nullable.Value(blob) if Bindings.JsValue.isTruthy(blob) =>
          Bindings.BskyProfile.setAvatar(next, blob)
        | _ => ()
        }
      | None => ()
      }
      next.displayName = Some("")
      if !Bindings.JsValue.isTruthy(next.createdAt) {
        next.createdAt = Some(RescriptAtproto.Syntax.toDatetimeString(Date.make()))
      }
      next
    },
  )
}

let showPermissionDeniedAlert = () =>
  Bindings.NativeApi.Alert.alert(
    Lingui.t`You've denied access to your contacts`,
    Lingui.t`You'll need to go to the System Settings for Bluesky and give permission if you want to use this feature.`,
    [{text: Lingui.t`OK`, style: #default}],
  )

type upload = {
  matches: array<RescriptAtproto.ContactMatch.t<Bindings.ProfileModeration.view>>,
  indexToContactId: Map.t<int, string>,
}

type props = ContactDiscoveryUi.getContactsProps

let \"GetContacts" = React.component(({state, dispatch, context, onCancel}: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let pdsClient = AccountDataDialogsUi.usePdsClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let insets = Bindings.NativeSafeArea.useInsets()
  let gutters = ContactVerificationUi.useGutters((0., #wide))
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let maybeOnboardingContext = React.useContext(State.\"Context")
  let countryCode = () => ContactsFlowState.phoneCountryCode(state)->Option.getOrThrow
  let phoneNumber = () => ContactsFlowState.phoneNumber(state)->Option.getOrThrow
  let {
    mutate: uploadContacts,
    isPending: isUploadPending,
  } = Bindings.ReactQuery.useSuccessErrorMutation({
    mutationFn: Bindings.NativeControl.createOptionalPreparation(
      _ =>
        switch maybeOnboardingContext {
        | Null.Value(onboardingContext)
          if context == #Onboarding && Bindings.JsValue.isTruthy(onboardingContext) =>
          Some(() => createProfileRecord(pdsClient, onboardingContext))
        | _ => None
        },
      reason => ContactImportUi.logDebug("Error creating profile record:", {safeMessage: reason}),
      contacts => {
        let {phoneNumbers, indexToContactId} = Contacts.normalizeContactBook(
          contacts,
          countryCode(),
          PhoneNumber.constructFullPhoneNumber(countryCode(), phoneNumber()),
        )
        if Array.length(phoneNumbers) > 0 {
          Bindings.NativeControl.Await({
            pending: RescriptAtproto.Client.call(
              appviewClient,
              ContactImportUi.importContacts,
              {
                token: ContactsFlowState.token(state)->Option.getOrThrow,
                contacts: phoneNumbers->Array.slice(~start=0, ~end=maxUploadCount),
              },
            ),
            finish: res => {matches: res.matchesAndContactIndexes, indexToContactId},
          })
        } else {
          Immediate({result: {matches: [], indexToContactId}})
        }
      },
    ),
    onSuccess: (result: upload, contacts) => {
      if context == #Onboarding {
        PostUi.metric(ax, "onboarding:contacts:contactsShared", dict{})
      }
      if Array.length(result.matches) > 0 {
        PostUi.metric(
          ax,
          "contacts:import:success",
          dict{
            "contactCount": Bindings.JsValue.toUnknown(Array.length(contacts)),
            "matchCount": Bindings.JsValue.toUnknown(Array.length(result.matches)),
            "entryPoint": Bindings.JsValue.toUnknown(context),
          },
        )
      } else {
        PostUi.metric(
          ax,
          "contacts:import:failure",
          dict{
            "reason": Bindings.JsValue.toUnknown("noValidNumbers"),
            "entryPoint": Bindings.JsValue.toUnknown(context),
          },
        )
      }
      let matches = Contacts.getMatchedContacts(contacts, result.matches, result.indexToContactId)
      let contacts = Contacts.filterMatchedNumbers(
        contacts,
        result.matches,
        result.indexToContactId,
      )
      dispatch(ContactsFlowState.SyncSuccess({payload: {matches, contacts}}))
      Bindings.ReactQuery.invalidateQueries(
        queryClient,
        {queryKey: FindContactsQueries.findContactsStatusQueryKey},
      )->ignore
    },
    onError: Some(
      reason => {
        PostUi.metric(
          ax,
          "contacts:import:failure",
          dict{
            "reason": Bindings.JsValue.toUnknown(
              AccountSecurityUi.isNetworkError(reason) ? "networkError" : "unknown",
            ),
            "entryPoint": Bindings.JsValue.toUnknown(context),
          },
        )
        if AccountSecurityUi.isNetworkError(reason) {
          ProfileListMenuUi.showErrorToast(
            l(Lingui.msgTag`There was a problem with your internet connection, please try again`),
            {kind: #error},
          )
        } else {
          switch AccountSecurityUi.matchError(reason, ContactImportUi.importContacts) {
          | Some("TooManyContacts") =>
            ProfileListMenuUi.showErrorToast(
              l(
                Lingui.msgTag`Too many contacts - you've exceeded the number of contacts you can import to find your friends`,
              ),
              {kind: #error},
            )
          | Some("InvalidToken") =>
            ProfileListMenuUi.showErrorToast(
              l(
                Lingui.msgTag`Could not upload contacts. You need to re-verify your phone number to proceed`,
              ),
              {kind: #error},
            )
          | _ =>
            AccountSecurityUi.logError("Error uploading contacts", {safeMessage: reason})
            ProfileListMenuUi.showErrorToast(
              l(
                Lingui.msgTag`Could not upload contacts. ${Lingui.Text(
                  SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(reason)),
                )}`,
              ),
              {kind: #error},
            )
          }
        }
      },
    ),
  })

  let {
    mutate: getContacts,
    isPending: isGetContactsPending,
  } = Bindings.ReactQuery.useActionWithSuccessAndError({
    mutationFn: async () => {
      let permissions = await Contact.getPermissionsAsync()
      let permissions = if !permissions.granted && permissions.canAskAgain {
        await Contact.requestPermissionsAsync()
      } else {
        permissions
      }
      PostUi.metric(
        ax,
        "contacts:permission:request",
        dict{
          "status": Bindings.JsValue.toUnknown(permissions.granted ? "granted" : "denied"),
          "accessLevelIOS": Bindings.JsValue.toUnknown(
            ContactImportUi.iosAccess(permissions.accessPrivileges),
          ),
        },
      )
      if !permissions.granted {
        Bindings.NativeControl.raiseReason(ContactImportUi.permissionDenied())
      } else {
        let contacts = await Contact.getContactsAsync({
          fields: [
            Contact.firstName,
            Contact.lastName,
            Contact.phoneNumbersField,
            Contact.imageField,
          ],
        })
        Contacts.contactsWithPhoneNumbersOnly(contacts.data)
      }
    },
    onSuccess: contacts => {
      dispatch(ContactsFlowState.GetContactsSuccess({payload: {contacts: contacts}}))
      uploadContacts(contacts)
    },
    onError: reason =>
      if ContactImportUi.isPermissionDenied(reason) {
        showPermissionDeniedAlert()
      } else {
        AccountSecurityUi.logError("Error getting contacts", {safeMessage: reason})
      },
  })
  let isPending = isUploadPending || isGetContactsPending
  let style = Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug, RescriptUi.mtMd])
  <Bindings.NativeView style={Style.Array([RescriptUi.hFull])}>
    <ContactVerificationUi.Content
      contentContainerStyle={Style.Array([gutters, RescriptUi.flex1, RescriptUi.ptXl])}
      bounces=false
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.fontBold, RescriptUi.text3xl])}>
        {Lingui.trans(Lingui.msgTag`Share your contacts to find friends`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {Lingui.trans(
          Lingui.msgTag`Bluesky helps friends find each other by creating an encoded digital fingerprint, called a "hash", and then looking for matching hashes.`,
        )}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("• ")}
        {Lingui.trans(Lingui.msgTag`We never keep plain phone numbers`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("• ")}
        {Lingui.trans(Lingui.msgTag`We delete hashes after matches are made`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("• ")}
        {Lingui.trans(Lingui.msgTag`We only suggest follows if both people consent`)}
      </RescriptUi.Text>
      <RescriptUi.Text style>
        {React.string("• ")}
        {Lingui.trans(Lingui.msgTag`You can always opt out and delete your data`)}
      </RescriptUi.Text>
      <RescriptUi.Text style={Style.Array([style, RescriptUi.mtLg])}>
        {Lingui.trans(
          Lingui.msgTag`We apply the highest privacy standards, and never share or sell your contact information.`,
        )}
      </RescriptUi.Text>
    </ContactVerificationUi.Content>
    <Bindings.NativeView
      style={Style.Array([
        gutters,
        RescriptUi.ptXs,
        Style.Object(
          dict{
            "paddingBottom": Bindings.JsValue.toUnknown(
              Math.max(insets.bottom, RescriptUi.spaceXl),
            ),
          },
        ),
        RescriptUi.gapMd,
      ])}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.pbXs])}>
        {Lingui.trans(
          Lingui.msgTag`I consent to Bluesky using my contacts for mutual friend discovery and to retain hashed data for matching until I opt out.`,
        )}
      </RescriptUi.Text>
      <FindContactsSettingsUi.Button
        label={l(Lingui.msgTag`Find my friends`)}
        size=#large
        color=#primary
        onPress={() => getContacts()}
        disabled=isPending
      >
        {isUploadPending
          ? <React.Fragment>
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Finding friends...`)}
              </BadgeUi.ButtonText>
              <BadgeUi.SizedButtonIcon icon=SettingsUtilityUi.loaderIcon />
            </React.Fragment>
          : <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Find my friends`)}</BadgeUi.ButtonText>}
      </FindContactsSettingsUi.Button>
      <FindContactsSettingsUi.Button
        label={l(Lingui.msgTag`Cancel`)} size=#large color=#secondary onPress=onCancel
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
      </FindContactsSettingsUi.Button>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"GetContacts"
