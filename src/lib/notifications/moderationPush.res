module AtUri = RescriptAtproto.AtUri
module Identifier = RescriptAtproto.Identifiers

@unboxed type version = | @as("1") V1

type common = {
  reason: [#"moderation-inbox"],
  version: version,
  recipientDid: string,
  serviceDid: string,
}

@tag("section")
type payload =
  | @as("reports") Reports({...common, reportId: string})
  | @as("subjects") Subjects({...common, subject: string})
  | @as("accountStatus") AccountStatus({...common})

// Only inspect properties after the original non-null object guard. String
// reads in the validation path are preceded by the same native typeof checks.
@get_index external read: (unknown, string) => unknown = ""
@get_index external string: (unknown, string) => string = ""
let matchesString = (value, key, expected) => read(value, key) === JsValue.toUnknown(expected)
let isString = (value, key) => read(value, key)->Type.typeof == #string
let reportRegex = /^[1-9]\d{0,9}$/

let parseModerationPush = value => {
  if !JsValue.isTruthy(value) || value->Type.typeof != #object {
    Null.null
  } else if (
    !matchesString(value, "reason", "moderation-inbox") ||
    !matchesString(value, "version", "1") ||
    !isString(value, "recipientDid") ||
    !Identifier.isValidDid(string(value, "recipientDid")) ||
    !isString(value, "serviceDid") ||
    !Identifier.isValidDid(string(value, "serviceDid"))
  ) {
    Null.null
  } else {
    let recipientDid = string(value, "recipientDid")
    let serviceDid = string(value, "serviceDid")
    if (
      matchesString(value, "section", "reports") &&
      isString(value, "reportId") &&
      reportRegex->RegExp.test(string(value, "reportId"))
    ) {
      Null.make(
        Reports({
          reason: #"moderation-inbox",
          version: V1,
          recipientDid,
          serviceDid,
          reportId: string(value, "reportId"),
        }),
      )
    } else {
      let subject = if matchesString(value, "section", "subjects") && isString(value, "subject") {
        if (
          Identifier.isValidDid(string(value, "subject")) &&
          string(value, "subject") == string(value, "recipientDid")
        ) {
          Some(string(value, "subject"))
        } else if AtUri.isUriString(string(value, "subject"), {strict: false}) {
          let uri = AtUri.make(string(value, "subject"))
          if (
            uri->AtUri.host == string(value, "recipientDid") &&
            JsValue.isTruthy(uri->AtUri.collection) &&
            JsValue.isTruthy(uri->AtUri.rkey)
          ) {
            Some(string(value, "subject"))
          } else {
            None
          }
        } else {
          None
        }
      } else {
        None
      }
      switch subject {
      | Some(subject) =>
        Null.make(
          Subjects({
            reason: #"moderation-inbox",
            version: V1,
            recipientDid,
            serviceDid,
            subject,
          }),
        )
      | None =>
        matchesString(value, "section", "accountStatus")
          ? Null.make(
              AccountStatus({
                reason: #"moderation-inbox",
                version: V1,
                recipientDid,
                serviceDid,
              }),
            )
          : Null.null
      }
    }
  }
}

let recipientDid = payload =>
  switch payload {
  | Reports({recipientDid})
  | Subjects({recipientDid})
  | AccountStatus({recipientDid}) => recipientDid
  }

let moderationPushDestination = payload =>
  switch payload {
  | Reports({serviceDid, reportId}) =>
    CommonRoute.ModerationInboxReportDetails({
      params: {moderationService: serviceDid, id: reportId},
    })
  | Subjects({serviceDid, subject}) =>
    CommonRoute.ModerationInboxNoticeDetails({params: {moderationService: serviceDid, subject}})
  | AccountStatus(_) => CommonRoute.ModerationInbox({params: {tab: #account, status: #"open"}})
  }
