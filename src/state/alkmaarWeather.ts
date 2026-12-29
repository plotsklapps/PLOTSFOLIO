import { Store } from './store';

export type WeatherIconKind =
  | 'sun'
  | 'partlyCloudy'
  | 'cloud'
  | 'wind'
  | 'fog'
  | 'rain'
  | 'showers'
  | 'snow'
  | 'thunder';

export interface AlkmaarWeather {
  temperature: number;
  tempMax: number;
  tempMin: number;
  windSpeedKmh: number;
  weatherCode: number;
  conditionLabel: string;
  icon: WeatherIconKind;
  isLive: boolean;
}

export const FALLBACK_WEATHER: AlkmaarWeather = {
  temperature: 8,
  tempMax: 9,
  tempMin: 5,
  windSpeedKmh: 24,
  weatherCode: 3,
  conditionLabel: 'Wind',
  icon: 'wind',
  isLive: false,
};

export const sAlkmaarWeather = new Store<AlkmaarWeather>(FALLBACK_WEATHER);

function describeWmoCode(
  code: number,
  windSpeedKmh: number,
): { label: string; icon: WeatherIconKind } {
  if (code === 0) return { label: 'Clear', icon: 'sun' };
  if (code === 1 || code === 2) {
    return { label: 'Partly Cloudy', icon: 'partlyCloudy' };
  }
  if (code === 3) {
    return windSpeedKmh >= 20
      ? { label: 'Windy', icon: 'wind' }
      : { label: 'Cloudy', icon: 'cloud' };
  }
  if (code === 45 || code === 48) return { label: 'Fog', icon: 'fog' };
  if (code >= 51 && code <= 67) return { label: 'Rain', icon: 'rain' };
  if (code >= 71 && code <= 77) return { label: 'Snow', icon: 'snow' };
  if (code >= 80 && code <= 82) return { label: 'Showers', icon: 'showers' };
  if (code >= 95) return { label: 'Thunderstorm', icon: 'thunder' };
  return { label: 'Windy', icon: 'wind' };
}

const OPEN_METEO_URL =
  'https://api.open-meteo.com/v1/forecast' +
  '?latitude=52.6324&longitude=4.7534' +
  '&current=temperature_2m,weather_code,wind_speed_10m' +
  '&daily=temperature_2m_max,temperature_2m_min' +
  '&timezone=Europe%2FAmsterdam' +
  '&forecast_days=1';

export async function fetchAlkmaarWeather(): Promise<void> {
  try {
    const res = await fetch(OPEN_METEO_URL);
    if (!res.ok) return;
    const data = (await res.json()) as {
      current?: {
        temperature_2m?: number;
        weather_code?: number;
        wind_speed_10m?: number;
      };
      daily?: {
        temperature_2m_max?: number[];
        temperature_2m_min?: number[];
      };
    };

    const current = data.current;
    const daily = data.daily;
    if (!current || !daily) return;

    const temp =
      typeof current.temperature_2m === 'number' ? current.temperature_2m : 8;
    const wind =
      typeof current.wind_speed_10m === 'number' ? current.wind_speed_10m : 20;
    const code =
      typeof current.weather_code === 'number' ? current.weather_code : 3;

    const maxTemp =
      typeof daily.temperature_2m_max?.[0] === 'number'
        ? daily.temperature_2m_max[0]
        : temp + 1;
    const minTemp =
      typeof daily.temperature_2m_min?.[0] === 'number'
        ? daily.temperature_2m_min[0]
        : temp - 3;

    const { label, icon } = describeWmoCode(code, wind);
    sAlkmaarWeather.value = {
      temperature: temp,
      tempMax: maxTemp,
      tempMin: minTemp,
      windSpeedKmh: wind,
      weatherCode: code,
      conditionLabel: label,
      icon,
      isLive: true,
    };
  } catch {
    // Keep graceful Alkmaar fallback when offline or blocked.
  }
}
