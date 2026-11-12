import { useRef, useState } from 'react';
import { ApiError, errorMessage } from '../api/errors';
import { useSnackbar } from '../design/Snackbar';

export type FieldErrors<F extends string> = Partial<Record<F, string>>;

/**
 * A form's submit: one request at a time (a double click sends once), validation and the API's
 * field errors under their fields, anything else in the snackbar (the app's feedback rule).
 */
export function useSubmit<F extends string>(fieldOf: Partial<Record<string, F>>) {
  const snackbar = useSnackbar();
  const running = useRef(false);
  const [busy, setBusy] = useState(false);
  const [errors, setErrors] = useState<FieldErrors<F>>({});

  async function submit(validate: () => FieldErrors<F>, action: () => Promise<void>) {
    if (running.current) return;
    const invalid = validate();
    setErrors(invalid);
    if (Object.values(invalid).some(Boolean)) return;
    running.current = true;
    setBusy(true);
    try {
      await action();
    } catch (error) {
      const field = error instanceof ApiError ? fieldOf[error.code] : undefined;
      if (field) setErrors({ [field]: errorMessage(error) } as FieldErrors<F>);
      else snackbar(errorMessage(error), 'failure');
    } finally {
      running.current = false;
      setBusy(false);
    }
  }

  return { busy, errors, submit };
}

/** A field's local check against a contracts schema; the API checks again. */
export function check(valid: boolean, message: string): string | undefined {
  return valid ? undefined : message;
}
