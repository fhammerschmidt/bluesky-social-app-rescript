let \"ZENDESK_SUPPORT_URL" = "https://blueskyweb.zendesk.com/hc/requests/new"

type supportCode = [#AA_DID | #AA_BIRTHDATE]
type supportCodes = {@as("AA_DID") did: supportCode, @as("AA_BIRTHDATE") birthdate: supportCode}
let \"SupportCode": supportCodes = {did: #AA_DID, birthdate: #AA_BIRTHDATE}

type supportInput = {code: supportCode, email?: string}

/** Create a pre-filled support ticket link, without opening it. */
let useCreateSupportLink = () => {
  let {translate} = Lingui.useLingui()
  let {currentAccount} = SessionContexts.useSession()
  React.useCallback2(({code, ?email}: supportInput) => {
    let url = Url.make(\"ZENDESK_SUPPORT_URL")
    switch currentAccount {
    | Some(account) if JsValue.isTruthy(account) =>
      let email = switch email {
      | Some(email) if JsValue.isTruthy(email) => email
      | _ => account.email->Option.filter(JsValue.isTruthy)->Option.getOr("")
      }
      let params = Url.searchParams(url)
      Url.set(params, "tf_anonymous_requester_email", email)
      Url.set(
        params,
        "tf_description",
        `[Code: ${(code :> string)}] — ` ++
        translate(Lingui.msg({message: "Please write your message below:"})),
      )
      Url.set(params, "tf_17205412673421", `${account.handle} (${account.did})`)
    | _ => ()
    }
    Url.toString(url)
  }, (translate, currentAccount))
}
