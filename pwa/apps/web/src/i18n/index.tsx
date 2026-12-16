import { toLocalMidnight, type LocalDate } from '@forge/domain';
import { IntlMessageFormat } from 'intl-messageformat';
import { createContext, useContext, useMemo, type ReactNode } from 'react';
import en from './en.json';
import es from './es.json';

export type MessageKey = keyof typeof es;
type Values = Record<string, string | number>;

const catalogs = { es, en } as const;
export type Locale = keyof typeof catalogs;

export interface I18n {
  locale: Locale;
  t: (key: MessageKey, values?: Values) => string;
  /** "jue 22 oct" */
  shortDate: (d: LocalDate) => string;
  /** "jueves, 22 de octubre de 2026" */
  longDate: (d: LocalDate) => string;
  /** Up to [decimals] fraction digits, without trailing zeros ("84", "84,5"). */
  number: (value: number, decimals?: number) => string;
}

export function createI18n(locale: Locale): I18n {
  const catalog = catalogs[locale] as Record<string, string>;
  const cache = new Map<string, IntlMessageFormat>();
  const short = new Intl.DateTimeFormat(locale, { weekday: 'short', day: 'numeric', month: 'short' });
  const long = new Intl.DateTimeFormat(locale, { dateStyle: 'full' });
  const numbers = new Map<number, Intl.NumberFormat>();
  return {
    locale,
    t(key, values) {
      const source = catalog[key] ?? key;
      if (!values) return source.includes('{') ? format(key, source, {}) : source;
      return format(key, source, values);
    },
    shortDate: (d) => short.format(toLocalMidnight(d)),
    longDate: (d) => long.format(toLocalMidnight(d)),
    number(value, decimals = 0) {
      let f = numbers.get(decimals);
      if (!f) numbers.set(decimals, (f = new Intl.NumberFormat(locale, { maximumFractionDigits: decimals })));
      return f.format(value);
    },
  };

  function format(key: string, source: string, values: Values): string {
    let mf = cache.get(key);
    if (!mf) cache.set(key, (mf = new IntlMessageFormat(source, locale)));
    return String(mf.format(values));
  }
}

/** Spanish by default, as in the Android app; English when the browser prefers it. */
export function detectLocale(): Locale {
  const preferred = typeof navigator === 'undefined' ? [] : navigator.languages ?? [navigator.language];
  for (const l of preferred) {
    const base = l.toLowerCase().split('-')[0];
    if (base === 'es') return 'es';
    if (base === 'en') return 'en';
  }
  return 'es';
}

const I18nContext = createContext<I18n>(createI18n('es'));

export function I18nProvider({ locale, children }: { locale: Locale; children: ReactNode }) {
  const value = useMemo(() => createI18n(locale), [locale]);
  return <I18nContext.Provider value={value}>{children}</I18nContext.Provider>;
}

export const useI18n = () => useContext(I18nContext);
