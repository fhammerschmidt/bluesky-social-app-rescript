type sessionRecord = {id: string, lastEventAt?: float}
let readSessionRecord: unit => option<sessionRecord>
let getSessionId: unit => string
