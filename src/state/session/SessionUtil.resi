type temporaryClient = {client: RescriptAtproto.Client.t, service: string, handle: string}
let isSessionExpired: SessionAccount.t => bool
let isSignupQueued: option<string> => bool
let readLastActiveAccount: unit => option<SessionAccount.t>
let createTemporaryClientsAndResume: array<SessionAccount.t> => promise<array<temporaryClient>>
