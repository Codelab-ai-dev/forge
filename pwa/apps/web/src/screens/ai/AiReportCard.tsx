import type { AiAnalysisDto } from '@forge/domain';
import { useI18n, type MessageKey } from '../../i18n/index.tsx';
import '../../styles/ai.css';

function Section({ title, items }: { title: string; items: string[] }) {
  if (items.length === 0) return null;
  return (
    <section className="ai-section">
      <h4 className="ai-section-title">{title}</h4>
      <ul>
        {items.map((x, i) => (
          <li key={i}>{x}</li>
        ))}
      </ul>
    </section>
  );
}

/** Stored AI analysis. Every string is rendered as text, never as HTML. */
export function AiReportCard({ analysis, title }: { analysis: AiAnalysisDto; title?: string }) {
  const { t, locale } = useI18n();
  const { report } = analysis;
  const when = new Date(analysis.createdAt);
  const date = Number.isNaN(when.getTime()) ? '' : new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeStyle: 'short' }).format(when);
  const sections: [MessageKey, string[]][] = [
    ['aiPositives', report.highlights ?? []],
    ['aiConcerns', report.concerns ?? []],
    ['aiRecommendations', report.recommendations ?? []],
  ];
  return (
    <article className="ai-report" aria-label={title}>
      <p className="ai-headline">{report.headline}</p>
      <p className="ai-summary">{report.summary}</p>
      {sections.map(([key, items]) => (
        <Section key={key} title={t(key)} items={items} />
      ))}
      <footer className="ai-footer">
        {date ? <p>{t('aiGeneratedOn', { date })}</p> : null}
        <p>{t('aiDisclaimer')}</p>
      </footer>
    </article>
  );
}
