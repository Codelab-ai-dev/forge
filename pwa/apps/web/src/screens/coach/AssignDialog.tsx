import { today } from '@forge/domain';
import { useEffect, useId, useState } from 'react';
import { useAssignProgram, useCoachAthletes, useCoachPrograms } from '../../api/coachQueries.ts';
import { ApiError, NetworkError } from '../../api/http.ts';
import { useI18n } from '../../i18n/index.tsx';
import { Dialog, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';
import { nextMonday } from './helpers.ts';

/** Assign a library program to an athlete from a start date. One of the two is usually fixed. */
export function AssignDialog({
  open,
  onClose,
  programId: fixedProgram,
  athleteId: fixedAthlete,
  onDone,
}: {
  open: boolean;
  onClose: () => void;
  programId?: string;
  athleteId?: string;
  onDone?: () => void;
}) {
  const { t } = useI18n();
  const toast = useToast();
  const programs = useCoachPrograms();
  const athletes = useCoachAthletes();
  const assign = useAssignProgram();
  const [programId, setProgramId] = useState(fixedProgram ?? '');
  const [athleteId, setAthleteId] = useState(fixedAthlete ?? '');
  const [start, setStart] = useState(() => nextMonday(today()));
  const programField = useId();
  const athleteField = useId();
  const startField = useId();

  useEffect(() => {
    if (!open) return;
    setProgramId(fixedProgram ?? '');
    setAthleteId(fixedAthlete ?? '');
    setStart(nextMonday(today()));
    assign.reset();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open, fixedProgram, fixedAthlete]);

  const programList = (programs.data ?? []).filter((p) => p.status !== 'archived');
  const athleteList = athletes.data ?? [];
  const activeOf = athleteList.find((a) => a.athleteId === athleteId)?.activeProgram ?? null;
  const ready = programId !== '' && athleteId !== '' && /^\d{4}-\d{2}-\d{2}$/.test(start);
  const failure = assign.error;
  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!ready) return;
    assign.mutate(
      { athleteId, programId, start },
      {
        onSuccess: () => {
          toast(t('coachAssigned'));
          onDone?.();
          onClose();
        },
      },
    );
  };
  return (
    <Dialog
      open={open}
      onClose={onClose}
      sheet
      title={t('coachAssignTitle')}
      actions={
        <>
          <button type="button" className="btn btn-text" onClick={onClose}>
            {t('actionCancel')}
          </button>
          <button type="submit" form="co-assign-form" className="btn btn-filled" disabled={!ready || assign.isPending}>
            {assign.isPending ? <Spinner small /> : null}
            {t('coachAssign')}
          </button>
        </>
      }
    >
      <form id="co-assign-form" className="stack" onSubmit={submit}>
        {fixedProgram ? null : (
          <div className="field">
            <label htmlFor={programField}>{t('coachAssignProgram')}</label>
            <select id={programField} className="input" value={programId} onChange={(e) => setProgramId(e.target.value)}>
              <option value="">{t('coachChoose')}</option>
              {programList.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.name}
                </option>
              ))}
            </select>
            {programs.data !== undefined && programList.length === 0 ? <p className="help">{t('coachProgramsEmpty')}</p> : null}
          </div>
        )}
        {fixedAthlete ? null : (
          <div className="field">
            <label htmlFor={athleteField}>{t('coachAssignAthlete')}</label>
            <select id={athleteField} className="input" value={athleteId} onChange={(e) => setAthleteId(e.target.value)}>
              <option value="">{t('coachChoose')}</option>
              {athleteList.map((a) => (
                <option key={a.athleteId} value={a.athleteId}>
                  {a.displayName}
                </option>
              ))}
            </select>
          </div>
        )}
        <div className="field">
          <label htmlFor={startField}>{t('coachAssignStart')}</label>
          <input id={startField} className="input" type="date" value={start} onChange={(e) => setStart(e.target.value)} />
        </div>
        {activeOf ? <p className="help">{t('coachAssignReplaces', { name: activeOf.name })}</p> : null}
        {failure ? (
          <p className="field-error" role="alert">
            {failure instanceof NetworkError
              ? t('needsConnection')
              : failure instanceof ApiError && failure.status === 404
                ? t('coachAssignNotFound')
                : t('coachActionFailed')}
          </p>
        ) : null}
      </form>
    </Dialog>
  );
}
