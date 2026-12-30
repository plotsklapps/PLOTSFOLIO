/**
 * Tiny zero-dependency reactive state container (signal-like subscriptions).
 */
export type Listener<T> = (value: T) => void;

export class Store<T> {
  private _value: T;
  private listeners = new Set<Listener<T>>();

  constructor(initial: T) {
    this._value = initial;
  }

  get value(): T {
    return this._value;
  }

  set value(next: T) {
    if (Object.is(this._value, next)) return;
    this._value = next;
    for (const fn of this.listeners) {
      fn(next);
    }
  }

  subscribe(fn: Listener<T>, emitImmediately = false): () => void {
    this.listeners.add(fn);
    if (emitImmediately) fn(this._value);
    return () => {
      this.listeners.delete(fn);
    };
  }
}

export type ActiveApp =
  | 'none'
  | 'about'
  | 'projects'
  | 'weather'
  | 'clock'
  | 'notes'
  | 'messages'
  | 'calculator'
  | 'photos';

export type DeviceFormFactor = 'iphoneAir' | 'ipadMini8';

import {
  INITIAL_ALARMS,
  INITIAL_MESSAGES,
  INITIAL_NOTES,
  type ChatMessage,
  type ClockAlarm,
  type PortfolioNote,
} from '../data/portfolio';

export const sIsLocked = new Store<boolean>(true);
export const sActiveApp = new Store<ActiveApp>('none');
export const sFormFactor = new Store<DeviceFormFactor>(
  typeof window !== 'undefined' && window.innerWidth >= 700
    ? 'ipadMini8'
    : 'iphoneAir',
);
export const sNotes = new Store<PortfolioNote[]>([...INITIAL_NOTES]);
export const sAlarms = new Store<ClockAlarm[]>([...INITIAL_ALARMS]);
export const sMessages = new Store<ChatMessage[]>([...INITIAL_MESSAGES]);
export const sFocusGymply = new Store<boolean>(false);
