module Factory = RescriptAtproto.Client.Factory

@module("#/analytics/identifiers") @return(nullable)
external getDeviceId: unit => option<string> = "getDeviceId"

@module("#/analytics/identifiers") @return(nullable)
external getSessionId: unit => option<string> = "getSessionId"

type agent = Factory.agentInput<Fetch.init, Fetch.response>

type options = {
  headers?: Fetch.headersInput,
  service?: Null.t<string>,
  labelers?: Null.t<Iterable.t<string>>,
  appLabelers?: Null.t<Iterable.t<string>>,
  validateRequest?: bool,
  validateResponse?: bool,
  strictResponseProcessing?: bool,
  includeDeviceSessionHeaders?: bool,
}

// Existing request init and client options are open foreign objects. Preserve
// their own properties and native/web Babel spread semantics.
module ForeignCopies: {
  let initWithHeaders: (Fetch.init, Fetch.headers) => Fetch.init
  let clientRest: options => dict<unknown>
  let clientOptions: dict<unknown> => Factory.options<Fetch.headersInput>
} = {
  external initFromFields: dict<unknown> => Fetch.init = "%identity"
  external optionsFromFields: dict<unknown> => Factory.options<Fetch.headersInput> = "%identity"

  let initWithHeaders = (init, headers) => {
    let override: Fetch.headersOverride = {headers: headers}
    if AppEnv.isWeb {
      let complete = dict{}
      JsObject.copyOwnEnumerableTo(complete, init)
      JsObject.copyOwnEnumerableTo(complete, override)
      initFromFields(complete)
    } else {
      JsObject.copyWithOverrides(init, override)
    }
  }

  let clientRest = options =>
    if AppEnv.isWeb {
      JsObject.omitOwnEnumerable(options, ["includeDeviceSessionHeaders"])
    } else {
      JsObject.omitBabelRest(options, ["includeDeviceSessionHeaders"])
    }

  let clientOptions = rest => {
    let base = dict{"strictResponseProcessing": JsValue.toUnknown(false)}
    if AppEnv.isWeb {
      JsObject.copyOwnEnumerableTo(base, rest)
      optionsFromFields(base)
    } else {
      optionsFromFields(JsObject.assignOne(base, rest))
    }
  }
}

let withDeviceSessionHeaders = (input: agent): agent => {
  let agent = Factory.buildAgent(input)
  let wrapper: Factory.agentRecord<Fetch.init, Fetch.response> = {
    did: None,
    fetchHandler: (path, init) => {
      let headers = Fetch.headers(Fetch.initHeaders(init))
      let deviceId = getDeviceId()
      let sessionId = getSessionId()
      switch deviceId {
      | Some(id) if id !== "" => Fetch.setHeader(headers, "x-atproto-device-id", id)
      | _ => ()
      }
      switch sessionId {
      | Some(id) if id !== "" => Fetch.setHeader(headers, "x-atproto-session-id", id)
      | _ => ()
      }
      Factory.fetchHandler(agent, path, ForeignCopies.initWithHeaders(init, headers))
    },
  }
  let wrapper = JsObject.defineGetter(
    wrapper,
    "did",
    {get: () => Factory.agentDid(agent), enumerable: true, configurable: true},
  )
  Factory.fromAgentRecord(wrapper)
}

let createLexClient = (agent: agent, options: option<options>) => {
  let options = options->Option.getOr({})
  let includeDeviceSessionHeaders = options.includeDeviceSessionHeaders === Some(true)
  let rest = ForeignCopies.clientRest(options)
  let input = includeDeviceSessionHeaders ? withDeviceSessionHeaders(agent) : agent
  Factory.make(input, ForeignCopies.clientOptions(rest))
}

let createServiceClient = service =>
  createLexClient(Factory.fromAgentConfig({service: service}), Some({appLabelers: Null.null}))
