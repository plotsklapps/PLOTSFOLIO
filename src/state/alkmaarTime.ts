import { Store } from './store';

/**
 * Snapshot of current wall-clock time in Europe/Amsterdam (CET/CEST),
 * completely independent of the visitor's local timezone.
 */
export interface AlkmaarTimeSnapshot {
  hour: number;
  minute: number;
  second: number;
  day: number;
  weekdayLong: string;
  weekdayShort: string;
  monthLong: string;
  monthShort: string;
  hm: string;
  shortDate: string;
  fullDate: string;
  statusDate: string;
}

const partsFormatter = new Intl.DateTimeFormat('en-US', {
  timeZone: 'Europe/Amsterdam',
  hour12: false,
  year: 'numeric',
  month: 'long',
  day: 'numeric',
  weekday: 'long',
  hour: '2-digit',
  minute: '2-digit',
  second: '2-digit',
});

const shortFormatter = new Intl.DateTimeFormat('en-US', {
  timeZone: 'Europe/Amsterdam',
  month: 'short',
  weekday: 'short',
});

export function readAlkmaarTime(date: Date = new Date()): AlkmaarTimeSnapshot {
  const parts = partsFormatter.formatToParts(date);
  const shortParts = shortFormatter.formatToParts(date);

  const get = (list: Intl.DateTimeFormatPart[], type: string): string =>
    list.find((p) => p.type === type)?.value ?? '';

  const rawHour = Number.parseInt(get(parts, 'hour'), 10);
  const hour = Number.isNaN(rawHour) ? 0 : rawHour % 24;
  const minute = Number.parseInt(get(parts, 'minute'), 10) || 0;
  const second = Number.parseInt(get(parts, 'second'), 10) || 0;
  const day = Number.parseInt(get(parts, 'day'), 10) || 1;
  const weekdayLong = get(parts, 'weekday') || 'Monday';
  const monthLong = get(parts, 'month') || 'January';
  const weekdayShort = get(shortParts, 'weekday') || weekdayLong.slice(0, 3);
  const monthShort = get(shortParts, 'month') || monthLong.slice(0, 3);

  const hh = String(hour).padStart(2, '0');
  const mm = String(minute).padStart(2, '0');

  return {
    hour,
    minute,
    second,
    day,
    weekdayLong,
    weekdayShort,
    monthLong,
    monthShort,
    hm: `${hh}:${mm}`,
    shortDate: `${weekdayShort} ${monthShort} ${day}`,
    fullDate: `${weekdayLong}, ${monthLong} ${day}`,
    statusDate: `${weekdayShort} ${monthShort} ${day}`,
  };
}

export function formatAlkmaarOffsetHm(offsetSeconds: number): string {
  const target = new Date(Date.now() + offsetSeconds * 1000);
  return readAlkmaarTime(target).hm;
}

export const sAlkmaarTime = new Store<AlkmaarTimeSnapshot>(readAlkmaarTime());

let clockTimer: number | null = null;

export function startAlkmaarClock(): void {
  if (clockTimer !== null) return;
  sAlkmaarTime.value = readAlkmaarTime();
  clockTimer = window.setInterval(() => {
    sAlkmaarTime.value = readAlkmaarTime();
  }, 1000);
}
