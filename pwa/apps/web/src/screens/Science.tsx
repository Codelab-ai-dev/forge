import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { type SessionPlan, startOfWeek, today } from '@forge/domain';
import { Link } from 'react-router';
import { api, get } from '../api/http.ts';
import { useAiConfig } from '../api/aiQueries.ts';
import { useI18n } from '../i18n/index.tsx';
import { AppBar, SectionCard } from '../ui/components.tsx';
import { useToast } from '../ui/toast.tsx';
import { useReadOnly } from './coach/CoachContext.tsx';
import '../styles/science.css';

const goals = ['strength', 'hypertrophy', 'power', 'endurance'] as const;
type Profile = Record<(typeof goals)[number], number> & {
  minutes: number;
  competitionWeekday: number;
  equipment: string;
  preferences: string;
};
type Paper = {
  pmid: string;
  title: string;
  finding: string;
  state: string;
  topic: string;
  journal?: string;
  published?: string;
};
type Science = {
  feedback: string[];
  profile: Profile | null;
  admin: boolean;
  papers: Paper[];
  alerts: number;
  checks: number;
  sessions: number;
  decision: string | null;
  plan: null | {
    papers: Paper[];
    version: number;
    warnings: number;
    constraints: { strengthSessionsPerWeek: number; weeklySetsPerMuscle: string; maxSessionMinutes?: number };
    priorities: Profile | null;
  };
};
const endpoint = () => '/api/science/' + startOfWeek(today());
export function useScience(program = '', enabled = true) {
  const path = endpoint();
  return useQuery({
    queryKey: ['science', path, program],
    queryFn: () => get<Science>(path + '?program=' + encodeURIComponent(program)),
    enabled,
  });
}
function useCopy() {
  const { locale } = useI18n();
  return (es: string, en: string) => (locale === 'es' ? es : en);
}
export function ScienceLink() {
  const l = useCopy(),
    ro = useReadOnly();
  return ro ? null : (
    <Link className="btn btn-tonal" to="/science">
      {l('Ciencia y objetivos', 'Science and goals')}
    </Link>
  );
}
function Sources({ papers }: { papers: Paper[] }) {
  const l = useCopy();
  return (
    <>
      {papers.map((p) => (
        <article key={p.pmid}>
          <a href={'https://pubmed.ncbi.nlm.nih.gov/' + p.pmid + '/'} target="_blank" rel="noreferrer">
            {p.title} ↗
          </a>
          <p>
            {p.pmid === '41843416' && p.finding.startsWith('Healthy adults,')
              ? l(
                  'En adultos sanos, las cargas altas favorecieron la fuerza máxima y un mayor volumen semanal favoreció la hipertrofia. Son tendencias de grupo.',
                  p.finding,
                )
              : p.pmid === '34757594' && p.finding.startsWith('Adult concurrent')
                ? l(
                    'En adultos, combinar cardio y fuerza en la misma sesión puede limitar las mejoras de fuerza explosiva.',
                    p.finding,
                  )
                : p.finding}
          </p>
        </article>
      ))}
    </>
  );
}
export function Rationale({ id, session }: { id: string; session?: SessionPlan | null }) {
  const l = useCopy(),
    data = useScience(id, !!id).data,
    plan = data?.plan;
  const work = session?.exercises.filter((x) => !x.isMobility) ?? [];
  const detail =
    session && work.length > 0 ? (
      <p>
        {session.focus && session.focus + ' · '} {work.reduce((sum, x) => sum + x.prescription.sets, 0)}{' '}
        {l('series de trabajo', 'working sets')} ·{' '}
        {session.week?.isDeload
          ? l('Descarga para reducir la demanda.', 'Deload to reduce demand.')
          : l('Primer ejercicio', 'First scheduled movement')}{' '}
        {session.week?.isDeload ? '' : work[0].name}
      </p>
    ) : null;
  if (!plan)
    return detail ? (
      <details className="card science">
        <summary>{l('Enfoque de la sesión', 'Session focus')}</summary>
        {detail}
      </details>
    ) : null;
  const c = plan.constraints,
    p = plan.priorities;
  return (
    <details className="card science" open={plan.warnings > 0}>
      <summary>
        {l('¿Por qué este plan?', 'Why this plan?')} · v{plan.version}
      </summary>
      {detail}
      {plan.warnings > 0 && (
        <p role="alert">
          {l('Revisa el borrador antes de usarlo. Criterios sin resolver', 'Review before using. Unresolved checks')} ·{' '}
          {plan.warnings}
        </p>
      )}
      <p>
        {l('Criterios de FORGE al generar el borrador', 'FORGE criteria at generation')} · {c.strengthSessionsPerWeek}{' '}
        {l('días de fuerza por semana', 'strength days per week')} · {c.weeklySetsPerMuscle.replace(' to ', '–')}{' '}
        {l('series por grupo muscular', 'sets per muscle group')}{' '}
        {c.maxSessionMinutes && ' · ' + c.maxSessionMinutes + ' min'}
      </p>
      {p && (
        <p>
          {l('Fuerza / hipertrofia / potencia / resistencia', 'Strength / size / power / endurance')} ·{' '}
          {goals.map((g) => p[g] + '%').join(' / ')}
        </p>
      )}
      <p>
        {l(
          'Fuentes consultadas al crear el plan. Las cifras individuales son estimaciones de FORGE.',
          'Sources at generation. Individual targets are FORGE estimates.',
        )}
      </p>
      <Sources
        papers={plan.papers.map(
          (x) =>
            data?.papers.find((y) => y.pmid === x.pmid && y.state === 'approved' && y.finding === x.finding) ?? {
              ...x,
              finding: l('Referencia histórica. Revisar vigencia.', 'Historical reference. Check current status.'),
            },
        )}
      />
    </details>
  );
}
export function ScienceScreen() {
  const l = useCopy(),
    q = useScience();
  return (
    <div className="log">
      <AppBar title={l('Ciencia y objetivos', 'Science and goals')} />
      <main className="page science">
        {q.data ? (
          <Pilot data={q.data} />
        ) : q.isError ? (
          <button className="btn btn-tonal" onClick={() => q.refetch()}>
            {l('Reintentar', 'Retry')}
          </button>
        ) : (
          '…'
        )}
      </main>
    </div>
  );
}
function Pilot({ data: d }: { data: Science }) {
  const l = useCopy(),
    { locale } = useI18n(),
    config = useAiConfig().data,
    qc = useQueryClient(),
    toast = useToast();
  const [p, set] = useState<Profile>(
    d.profile ?? {
      strength: 40,
      hypertrophy: 30,
      power: 20,
      endurance: 10,
      minutes: 60,
      competitionWeekday: 0,
      equipment: '',
      preferences: '',
    },
  );
  const [refs, setRefs] = useState<Paper[]>([]);
  const [question, ask] = useState(''),
    [feedback, comment] = useState(''),
    [chat, append] = useState<string[]>([]);
  const sum = goals.reduce((a, g) => a + p[g], 0);
  const missing = [
    sum !== 100 ? l(`reparte exactamente 100 puntos (ahora ${sum})`, `split exactly 100 points (now ${sum})`) : '',
    p.minutes < 15 || p.minutes > 180 || !Number.isInteger(p.minutes)
      ? l('minutos por sesión entre 15 y 180', 'minutes per session between 15 and 180')
      : '',
    !p.equipment.trim() ? l('indica el material disponible', 'list your available equipment') : '',
  ].filter(Boolean);
  const save = useMutation({
    mutationFn: (body: Record<string, unknown>) =>
      api<{ summary: string; recommendations: string[]; sources: Paper[]; concerns: string[] }>(
        'POST',
        endpoint(),
        body,
        {},
        90000,
      ),
    onSuccess: (r, b) => {
      if (b.action === 'chat') {
        setRefs(r.sources);
        append((x) => [...x, String(b.question), [r.summary, ...r.concerns, ...r.recommendations].join('\n')]);
        ask('');
        qc.invalidateQueries({ queryKey: ['ai', 'config'] });
      } else {
        if (b.action === 'feedback') comment('');
        qc.invalidateQueries({ queryKey: ['science'] });
        toast(
          b.action === 'profile'
            ? l('Prioridades guardadas', 'Priorities saved')
            : b.action === 'feedback'
              ? l('Comentario registrado', 'Feedback logged')
              : b.action === 'review'
                ? l('Revisión guardada', 'Review saved')
                : l('Decisión guardada', 'Decision saved'),
        );
      }
    },
  });
  const approved = d.papers.filter(
    (p) =>
      p.state === 'approved' &&
      (!d.admin || p.topic === 'general' || !d.profile || d.profile[p.topic as (typeof goals)[number]] > 0),
  );
  const btn = (name: string, body: Record<string, unknown>, disabled = false) => (
    <button className="btn btn-tonal" disabled={disabled || save.isPending} onClick={() => save.mutate(body)}>
      {name}
    </button>
  );
  const labels = l('Fuerza,Hipertrofia,Potencia,Resistencia', 'Strength,Hypertrophy,Power,Endurance').split(',');
  return (
    <>
      <SectionCard title={l('Esta semana', 'This week')} highlight>
        <p>
          {l('Última semana completa', 'Last full week')} · {d.sessions}{' '}
          {d.sessions === 1 ? l('sesión', 'session') : l('sesiones', 'sessions')} · {d.checks}{' '}
          {d.checks === 1
            ? l('registro de recuperación', 'recovery log')
            : l('registros de recuperación', 'recovery logs')}
        </p>
        {d.decision === 'hold' ? (
          <>
            <p>{l('Subidas de carga pausadas esta semana.', 'Load increases paused this week.')}</p>
            {btn(l('Deshacer', 'Undo'), { action: 'decision', choice: 'dismiss' })}
          </>
        ) : d.alerts && d.sessions ? (
          <>
            <p>
              {d.alerts}{' '}
              {l(
                'registros con señales de fatiga o molestias. Puedes ocultar las sugerencias de subir peso hasta el domingo.',
                'logs with fatigue or discomfort signals. Hide load increases through Sunday.',
              )}
            </p>
            {btn(l('Pausar aumentos', 'Pause increases'), { action: 'decision', choice: 'hold' })}
            {d.decision !== 'dismiss' ? (
              btn(l('Rechazar', 'Dismiss'), { action: 'decision', choice: 'dismiss' })
            ) : (
              <p>{l('Rechazado', 'Dismissed')}</p>
            )}
          </>
        ) : (
          <p>
            {l(
              'Sin propuesta de ajuste. Registra tus sesiones y recuperación.',
              'No change proposed. Log your sessions and recovery.',
            )}
          </p>
        )}
      </SectionCard>
      <SectionCard title={l('Prioridades del próximo plan', 'Next plan priorities')}>
        <p>
          {l(
            'Distribuye 100 puntos. Guardar no modifica tu rutina actual.',
            'Distribute 100 points. Saving leaves your current plan unchanged.',
          )}
        </p>
        {goals.map((g, i) => (
          <label key={g}>
            {labels[i]} · {p[g]}%
            <input type="range" value={p[g]} onChange={(e) => set({ ...p, [g]: +e.target.value })} />
          </label>
        ))}
        <strong>{sum} / 100</strong>
        <label>
          {l('Minutos por sesión', 'Minutes per session')}
          <input
            type="number"
            min={15}
            max={180}
            value={p.minutes || ''}
            onChange={(e) => set({ ...p, minutes: +e.target.value })}
          />
        </label>
        <label>
          {l('Día de competición', 'Competition day')}
          <select value={p.competitionWeekday} onChange={(e) => set({ ...p, competitionWeekday: +e.target.value })}>
            {l(
              'Ninguno,Lunes,Martes,Miércoles,Jueves,Viernes,Sábado,Domingo',
              'None,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday',
            )
              .split(',')
              .map((v, i) => (
                <option key={i} value={i}>
                  {v}
                </option>
              ))}
          </select>
        </label>
        <label>
          {l('Material disponible', 'Available equipment')}
          <input
            required
            maxLength={180}
            placeholder={l('Ej.: mancuernas, barra, máquinas', 'E.g. dumbbells, barbell, machines')}
            value={p.equipment} onChange={(e) => set({ ...p, equipment: e.target.value })} />
        </label>
        <label>
          {l('Preferencias y ejercicios a evitar', 'Preferences and exercises to avoid')}
          <textarea
            maxLength={300}
            value={p.preferences}
            onChange={(e) => set({ ...p, preferences: e.target.value })}
          />
        </label>
        <p>
          {l(
            'Con tu consentimiento, Groq recibe estos datos al usar la IA. Evita datos identificativos.',
            'With consent, these details go to Groq when using AI. Avoid identifying information.',
          )}
        </p>
        {btn(l('Guardar prioridades', 'Save priorities'), { action: 'profile', ...p }, missing.length > 0)}
        {missing.length > 0 ? (
          <p className="muted body-sm" id="science-missing">
            {l('Para guardar: ', 'To save: ')}
            {missing.join(' · ')}
          </p>
        ) : null}
      </SectionCard>
      <SectionCard title={l('Pregunta sobre tu semana', 'Ask about your week')}>
        {config?.enabled && config.consented ? (
          <>
            <p>
              {l(
                'Groq recibirá tu pregunta, contexto reciente, perfil y registros de la semana. Cada consulta consume una generación.',
                'Groq receives your question, recent context, profile and weekly logs. Each question uses one generation.',
              )}
            </p>
            {chat.map((m, i) => (
              <p key={i} style={{ whiteSpace: 'pre-line' }}>
                {i % 2 ? 'FORGE · ' : ''}
                {m}
              </p>
            ))}
            {chat.length > 0 && (
              <>
                <strong>{l('Fuentes de la última respuesta', 'Last answer sources')}</strong>
                {refs.length ? <Sources papers={refs} /> : <p>{l('Sin fuente directa.', 'No direct source.')}</p>}
              </>
            )}
            <textarea
              aria-label={l('Pregunta', 'Question')}
              maxLength={500}
              value={question}
              onChange={(e) => ask(e.target.value)}
            />
            {btn(
              l('Consultar', 'Ask'),
              { action: 'chat', question, locale, conversation: chat.slice(-4).join('\n').slice(-950) },
              !question.trim(),
            )}
          </>
        ) : (
          <Link to="/profile">
            {l(
              'Revisa la disponibilidad y el consentimiento de IA en Perfil',
              'Check AI availability and consent in Profile',
            )}
          </Link>
        )}
        <h3>{l('Lecturas de referencia', 'Reference reading')}</h3>
        <Sources papers={approved} />
      </SectionCard>
      <SectionCard title={l('Diario privado del piloto', 'Private pilot log')}>
        <textarea
          aria-label={l('Comentario', 'Comment')}
          value={feedback}
          maxLength={600}
          onChange={(e) => comment(e.target.value)}
        />
        {d.feedback?.map((x, i) => (
          <p key={i}>{x}</p>
        ))}
        {btn(l('Registrar comentario', 'Log feedback'), { action: 'feedback', comment: feedback }, !feedback.trim())}
      </SectionCard>
      {d.admin && (
        <SectionCard title="PubMed">
          {d.papers.map((x) => (
            <details key={x.pmid}>
              <summary>
                {x.state} · {x.title}
              </summary>
              {(x.journal || x.published) && <p className="muted">{[x.journal, x.published].filter(Boolean).join(' · ')}</p>}
              <a href={'https://pubmed.ncbi.nlm.nih.gov/' + x.pmid + '/'} target="_blank" rel="noreferrer">
                PubMed ↗
              </a>
              <form
                onSubmit={(e) => {
                  e.preventDefault();
                  save.mutate({ action: 'review', pmid: x.pmid, ...Object.fromEntries(new FormData(e.currentTarget)) });
                }}
              >
                <select aria-label={l('Tema', 'Topic')} name="topic" defaultValue={x.topic}>
                  {['general', ...goals].map((g) => (
                    <option key={g}>{g}</option>
                  ))}
                </select>
                <textarea
                  name="finding"
                  required
                  minLength={15}
                  maxLength={700}
                  defaultValue={x.finding}
                  placeholder={l(
                    'Población, resultado, límites y justificación',
                    'Population, result, limitations and rationale',
                  )}
                />
                <select aria-label={l('Decisión', 'Decision')} name="state" required defaultValue="">
                  <option value="">—</option>
                  {['approved', 'rejected', 'withdrawn'].map((g) => (
                    <option key={g}>{g}</option>
                  ))}
                </select>
                <button className="btn btn-tonal" disabled={save.isPending}>
                  {l('Confirmar revisión', 'Confirm review')}
                </button>
              </form>
            </details>
          ))}
        </SectionCard>
      )}
      <p className="science-error" role="alert">
        {save.isError && !save.isPending
          ? l('Falló la solicitud. Revisa la conexión y la cuota.', 'Request failed. Check connectivity and quota.')
          : ''}
      </p>
    </>
  );
}
