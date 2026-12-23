type rec item = {@as("type") kind: string, key: string, items?: array<item>, sentAt?: string}
let groupSystemMessages: array<item> => array<item>
