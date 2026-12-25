// com.atproto.server.listAppPasswords#appPassword and revokeAppPassword input.
type t = {name: string, createdAt: string, privileged: Nullable.t<bool>}
type revoke = {name: string}

type create = {name: string, privileged: bool}
type created = {name: string, password: string, createdAt: string, privileged: Nullable.t<bool>}
