type agent = RescriptAtproto.Client.Factory.agentInput<Fetch.init, Fetch.response>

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

let createLexClient: (agent, option<options>) => RescriptAtproto.Client.t
let createServiceClient: string => RescriptAtproto.Client.t
