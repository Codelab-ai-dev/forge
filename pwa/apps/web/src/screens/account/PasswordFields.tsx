import { useI18n } from '../../i18n/index.tsx';

export const MIN_PASSWORD = 10;

/** Why a new password + confirmation pair is not acceptable yet, or null. */
export function passwordProblem(password: string, confirm: string): 'short' | 'mismatch' | null {
  if (password.length < MIN_PASSWORD) return 'short';
  if (password !== confirm) return 'mismatch';
  return null;
}

/** New password and confirmation with inline errors; `show` turns validation messages on. */
export function NewPasswordFields({
  idPrefix,
  password,
  confirm,
  onPassword,
  onConfirm,
  show,
}: {
  idPrefix: string;
  password: string;
  confirm: string;
  onPassword: (v: string) => void;
  onConfirm: (v: string) => void;
  show: boolean;
}) {
  const { t } = useI18n();
  const problem = passwordProblem(password, confirm);
  return (
    <>
      <div className="field">
        <label htmlFor={`${idPrefix}-new`}>{t('accountNewPassword')}</label>
        <input
          id={`${idPrefix}-new`}
          className="input"
          type="password"
          autoComplete="new-password"
          required
          minLength={MIN_PASSWORD}
          maxLength={200}
          value={password}
          aria-invalid={show && problem === 'short' ? true : undefined}
          aria-describedby={`${idPrefix}-new-help`}
          onChange={(e) => onPassword(e.target.value)}
        />
        <span className={show && problem === 'short' ? 'field-error' : 'help'} id={`${idPrefix}-new-help`}>
          {t('accountPasswordHint', { min: MIN_PASSWORD })}
        </span>
      </div>
      <div className="field">
        <label htmlFor={`${idPrefix}-confirm`}>{t('accountConfirmPassword')}</label>
        <input
          id={`${idPrefix}-confirm`}
          className="input"
          type="password"
          autoComplete="new-password"
          required
          maxLength={200}
          value={confirm}
          aria-invalid={show && problem === 'mismatch' ? true : undefined}
          aria-describedby={`${idPrefix}-confirm-error`}
          onChange={(e) => onConfirm(e.target.value)}
        />
        <p className="field-error" id={`${idPrefix}-confirm-error`} role="alert" style={{ minHeight: '1.2em' }}>
          {show && problem === 'mismatch' ? t('accountPasswordMismatch') : ''}
        </p>
      </div>
    </>
  );
}
