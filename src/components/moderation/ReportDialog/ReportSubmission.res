module Client = RescriptAtproto.Client

@tag("$type")
type inputSubject =
  | @as("com.atproto.admin.defs#repoRef") Account({did: string})
  | @as("com.atproto.repo.strongRef") Record({uri: string, cid: string})
  | @as("chat.bsky.convo.defs#messageRef")
  Message({messageId: string, convoId: string, did: string})
  | @as("chat.bsky.convo.defs#convoRef") Conversation({convoId: string, did: string})

type modTool = {name: string, meta: {videoTimestampSeconds: float}}
type input = {reasonType: string, reason: option<string>, subject: inputSubject, modTool?: modTool}

@module("#/lexicons") @scope(("com", "atproto", "moderation"))
external createReport: Client.method<input, unknown> = "createReport"

@val external dev: bool = "__DEV__"
type logParams = {labeler: {handle: string}, report: input}
@module("#/logger") @scope("logger") external logInfo: (string, logParams) => unit = "info"

type variables = {
  subject: ReportSubject.parsed,
  state: ReportState.state,
  videoTimestampSeconds: Nullable.t<float>,
}

let inputSubject = (subject: ReportSubject.parsed): inputSubject =>
  switch subject {
  | ReportSubject.Account({did}) => Account({did: did})
  | Post({uri, cid})
  | Status({uri, cid})
  | List({uri, cid})
  | Feed({uri, cid})
  | StarterPack({uri, cid})
  | ProfileLink({uri, cid})
  | Article({uri, cid})
  | Photo({uri, cid})
  | Publication({uri, cid})
  | Gallery({uri, cid})
  | Livestream({uri, cid})
  | Record({uri, cid}) =>
    Record({uri, cid})
  // The createReport subject union is open to the two chat-service reference types.
  | ConvoMessage({message, convoId}) =>
    Message({messageId: message.id, convoId, did: message.sender.did})
  | Convo({convoId, did}) => Conversation({convoId, did})
  }

let useSubmitReportMutation = () => {
  let {translate: l} = Lingui.useLingui()
  let firstPartyClient = SessionContexts.useFirstPartyProxyClient()
  let thirdPartyClient = SessionContexts.useThirdPartyProxyClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({subject, state, videoTimestampSeconds}: variables) => {
      let (selectedOption, labeler) = switch (state.selectedOption, state.selectedLabeler) {
      | (None, _) =>
        JsExn.throw(JsError.make(l(Lingui.msgTag`Please select a reason for this report`)))
      | (_, None) => JsExn.throw(JsError.make(l(Lingui.msgTag`Please select a moderation service`)))
      | (Some(option), Some(labeler)) => (option, labeler)
      }
      let reasonTypes =
        ProfileModeration.labelerReasonTypes(labeler)->Nullable.toOption->Option.getOr([])
      let reasonType = selectedOption.reason
      let supportsNew = reasonTypes->Array.includes(reasonType)
      // Only fall back when the selected service declares the legacy reason but not the new one.
      let reasonType = switch ReportConstants.\"NEW_TO_OLD_REASONS_MAP"->Dict.get(reasonType) {
      | Some(legacy) if reasonTypes->Array.includes(legacy) && !supportsNew => legacy
      | _ => reasonType
      }
      let creator = ProfileModeration.labelerCreator(labeler)
      let report: input = {reasonType, reason: state.details, subject: inputSubject(subject)}
      let report = switch (
        state.includeVideoTimestamp,
        videoTimestampSeconds->Nullable.toOption,
        subject,
      ) {
      | (true, Some(seconds), Post(_)) if ProfileModeration.did(creator) === BskyModeration.did => {
          ...report,
          modTool: {
            name: ReportConstants.\"REPORT_MOD_TOOL_NAME",
            meta: {videoTimestampSeconds: seconds},
          },
        }
      | _ => report
      }
      if dev {
        logInfo(
          "Submitting report (dry run)",
          {labeler: {handle: ProfileModeration.handle(creator)}, report},
        )
      } else {
        let did = ProfileModeration.did(creator)
        let client = SessionContexts.isBlueskyModerationService(did)
          ? firstPartyClient
          : thirdPartyClient
        // The response is intentionally unused; third-party report IDs can exceed
        // the safe JS integer range. Keep both response-processing flags disabled.

        (
          await Client.callWithResponseOptions(
            client,
            createReport,
            report,
            {
              service: `${did}#atproto_labeler`,
              validateResponse: false,
              strictResponseProcessing: false,
            },
          )
        )->ignore
      }
    },
  })
}
