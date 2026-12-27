import {type Logger} from '#/logger'
import {type Convo} from './agent'
export declare const logger: Logger
export declare function fetchHistory(service: Convo): Promise<void>
export declare function resync(service: Convo): Promise<void>
