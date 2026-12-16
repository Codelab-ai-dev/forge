import { ChevronRight, ClipboardList, Copy, Pencil, Plus, Send } from 'lucide-react';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { useBlueprints, useCoachPrograms, useCreateLibraryProgram } from '../../api/coachQueries.ts';
import { NetworkError } from '../../api/http.ts';
import { useI18n } from '../../i18n/index.tsx';
import { AppBar, AsyncView, Dialog, EmptyState, Spinner } from '../../ui/components.tsx';
import { useToast } from '../../ui/toast.tsx';
import '../../styles/coach.css';
import { AssignDialog } from './AssignDialog.tsx';

/** /coach/programs: the coach's program library. */
export function CoachProgramsScreen() {
  const { t } = useI18n();
  const toast = useToast();
  const navigate = useNavigate();
  const programs = useCoachPrograms();
  const create = useCreateLibraryProgram();
  const [picking, setPicking] = useState(false);
  const [assigning, setAssigning] = useState<string | null>(null);
  const fail = (e: unknown) => toast(e instanceof NetworkError ? t('needsConnection') : t('coachActionFailed'));
  return (
    <>
      <AppBar
        title={t('coachProgramsTitle')}
        back="/coach"
        actions={
          <button type="button" className="btn btn-text" onClick={() => setPicking(true)}>
            <Plus size={18} aria-hidden />
            {t('coachProgramNew')}
          </button>
        }
      />
      <main className="page no-nav">
        <p className="muted body-sm">{t('coachProgramsHint')}</p>
        <AsyncView query={programs}>
          {(list) =>
            list.length === 0 ? (
              <EmptyState
                icon={ClipboardList}
                title={t('coachProgramsEmpty')}
                body={t('coachProgramsEmptyHint')}
                action={
                  <button type="button" className="btn btn-filled" onClick={() => setPicking(true)}>
                    {t('coachProgramNew')}
                  </button>
                }
              />
            ) : (
              <ul className="co-list">
                {list.map((p) => (
                  <li key={p.id} className="card co-program">
                    <div>
                      <p className="title-md">{p.name}</p>
                      <p className="muted body-sm">{t('coachProgramMeta', { weeks: p.durationWeeks })}</p>
                    </div>
                    <div className="co-actions">
                      <Link className="btn btn-tonal" to={`/programs/${p.id}/edit`}>
                        <Pencil size={18} aria-hidden />
                        {t('actionEdit')}
                      </Link>
                      <button type="button" className="btn btn-filled" onClick={() => setAssigning(p.id)}>
                        <Send size={18} aria-hidden />
                        {t('coachAssign')}
                      </button>
                      <button
                        type="button"
                        className="btn btn-text"
                        disabled={create.isPending}
                        onClick={() => create.mutate({ fromProgramId: p.id }, { onSuccess: () => toast(t('coachProgramDuplicated')), onError: fail })}
                      >
                        <Copy size={18} aria-hidden />
                        {t('coachProgramDuplicate')}
                      </button>
                    </div>
                  </li>
                ))}
              </ul>
            )
          }
        </AsyncView>
      </main>
      <BlueprintPicker
        open={picking}
        onClose={() => setPicking(false)}
        busy={create.isPending}
        onPick={(blueprintKey) =>
          create.mutate(
            { blueprintKey },
            {
              onSuccess: (p) => {
                setPicking(false);
                toast(t('coachProgramCreated'));
                navigate(`/programs/${p.id}/edit`);
              },
              onError: fail,
            },
          )
        }
      />
      <AssignDialog open={assigning != null} onClose={() => setAssigning(null)} programId={assigning ?? undefined} />
    </>
  );
}

function BlueprintPicker({ open, onClose, onPick, busy }: { open: boolean; onClose: () => void; onPick: (key: string) => void; busy: boolean }) {
  const { t } = useI18n();
  const blueprints = useBlueprints();
  return (
    <Dialog
      open={open}
      onClose={onClose}
      sheet
      title={t('coachProgramNew')}
      actions={
        <button type="button" className="btn btn-text" onClick={onClose}>
          {t('actionCancel')}
        </button>
      }
    >
      <p className="muted body-sm">{t('coachBlueprintHint')}</p>
      {blueprints.data === undefined ? (
        blueprints.isError ? <p className="field-error">{t('errorTitle')}</p> : <Spinner />
      ) : (
        <ul className="co-list">
          {blueprints.data.map((b) => (
            <li key={b.key}>
              <button type="button" className="co-pick" disabled={busy} onClick={() => onPick(b.key)}>
                <span className="grow">
                  <span className="title-md" style={{ display: 'block' }}>
                    {b.name}
                  </span>
                  <span className="muted body-sm" style={{ display: 'block' }}>
                    {t('coachBlueprintMeta', { weeks: b.durationWeeks, days: b.strengthDaysPerWeek })}
                  </span>
                  {b.description ? (
                    <span className="muted body-sm" style={{ display: 'block' }}>
                      {b.description}
                    </span>
                  ) : null}
                </span>
                <ChevronRight size={18} aria-hidden className="muted" />
              </button>
            </li>
          ))}
        </ul>
      )}
    </Dialog>
  );
}
