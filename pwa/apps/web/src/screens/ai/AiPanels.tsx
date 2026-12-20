import { useGenerateSessionSummary, useGenerateWeekly, useSessionSummary, useWeeklyReport, useWeeklyReports, useAiConfig } from '../../api/aiQueries.ts';
import { useI18n } from '../../i18n/index.tsx';
import { SectionCard } from '../../ui/components.tsx';
import { AiAnalysisPanel } from './AiAnalysisPanel.tsx';
import { AiReportCard } from './AiReportCard.tsx';

/** Summary of a finished strength session (completed or partial). */
export function AiSessionPanel({ sessionId }: { sessionId: string }) {
  const { t } = useI18n();
  const enabled = useAiConfig().data?.enabled === true;
  const query = useSessionSummary(sessionId, enabled);
  const mutation = useGenerateSessionSummary(sessionId);
  return <AiAnalysisPanel title={t('aiSessionTitle')} query={query} mutation={mutation} />;
}

/** Weekly report for the week starting on [weekStart] (a Monday). */
export function AiWeekPanel({ weekStart }: { weekStart: string }) {
  const { t } = useI18n();
  const enabled = useAiConfig().data?.enabled === true;
  const query = useWeeklyReport(weekStart, enabled);
  const mutation = useGenerateWeekly(weekStart);
  return <AiAnalysisPanel key={weekStart} title={t('aiWeekTitle')} query={query} mutation={mutation} />;
}

/** All stored weekly reports, newest first. */
export function AiSavedReports() {
  const i18n = useI18n();
  const { t } = i18n;
  const enabled = useAiConfig().data?.enabled === true;
  const list = useWeeklyReports(enabled);
  if (!enabled || !list.data || list.data.length === 0) return null;
  return (
    <SectionCard title={t('aiSavedReports')}>
      <div className="stack">
        {list.data.map((a) => (
          <details key={a.id} className="ai-details">
            <summary>{t('aiWeekOf', { date: i18n.shortDate(a.refKey) })}</summary>
            <AiReportCard analysis={a} />
          </details>
        ))}
      </div>
    </SectionCard>
  );
}
