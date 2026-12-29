import { Store } from './store';

export interface BatterySnapshot {
  level: number;
  charging: boolean;
}

interface NavigatorBatteryManager extends EventTarget {
  level: number;
  charging: boolean;
}

interface NavigatorWithBattery extends Navigator {
  getBattery?: () => Promise<NavigatorBatteryManager>;
}

/**
 * Live device battery percentage with a realistic 72% fallback for browsers
 * that intentionally hide battery status (Safari / iOS WebKit / Firefox).
 */
export const sBattery = new Store<BatterySnapshot>({
  level: 72,
  charging: false,
});

export async function startBatteryMonitoring(): Promise<void> {
  const nav = navigator as NavigatorWithBattery;
  if (typeof nav.getBattery !== 'function') return;

  try {
    const manager = await nav.getBattery();
    const sync = (): void => {
      const pct = Math.round(manager.level * 100);
      // Guard against WebKit/Edge-on-iOS returning 0% when blocked.
      if (pct > 0 && pct <= 100) {
        sBattery.value = {
          level: pct,
          charging: Boolean(manager.charging),
        };
      }
    };
    sync();
    manager.addEventListener('levelchange', sync);
    manager.addEventListener('chargingchange', sync);
  } catch {
    // Keep 72% fallback silently.
  }
}
