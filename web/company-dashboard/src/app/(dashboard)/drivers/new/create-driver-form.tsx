'use client';

import { Button, Card, Select, TextField } from '@gaarsi/ui';
import { CircleCheck, Copy, UserPlus } from 'lucide-react';
import Link from 'next/link';
import { useActionState, useEffect, useRef, useState } from 'react';
import { createDriver, type CreateState } from '../actions';
import { linkButton } from '../../link-button';

const dateFormat = new Intl.DateTimeFormat('en-GB', { dateStyle: 'long' });

/** Shown once: the new driver and the temporary password to hand over. */
function Created({
  created,
  onAnother,
}: {
  created: NonNullable<CreateState['created']>;
  onAnother: () => void;
}) {
  const heading = useRef<HTMLHeadingElement>(null);
  const [copied, setCopied] = useState(false);
  useEffect(() => heading.current?.focus(), []);

  return (
    <Card>
      <div className="flex flex-col gap-4">
        <h2
          ref={heading}
          tabIndex={-1}
          className="flex items-center gap-2 font-display text-lg font-bold text-success-text outline-none"
        >
          <CircleCheck aria-hidden size={22} strokeWidth={2} />
          {created.driver.fullName} was added
        </h2>
        <p>
          Give {created.driver.fullName} this temporary password in person. They sign in with{' '}
          <span className="font-semibold tabular-nums">{created.driver.phone}</span> and choose
          their own password straight away.
        </p>
        <div className="flex flex-wrap items-center gap-3 rounded-md bg-navy-surface px-4 py-3">
          <span className="text-sm text-muted-foreground">Temporary password</span>
          <code
            data-testid="temporary-password"
            className="font-mono text-xl font-bold tracking-wider text-navy"
          >
            {created.temporaryPassword}
          </code>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            icon={Copy}
            onClick={async () => {
              await navigator.clipboard?.writeText(created.temporaryPassword);
              setCopied(true);
            }}
          >
            {copied ? 'Copied' : 'Copy'}
          </Button>
        </div>
        <p className="text-sm text-muted-foreground">
          It is shown only once and works until {dateFormat.format(new Date(created.expiresAt))}.
          GAARSI keeps only a secure hash of it.
        </p>
        <div className="flex flex-wrap gap-3">
          <Link href="/drivers" className={linkButton('primary')}>
            Back to drivers
          </Link>
          <Button type="button" variant="secondary" onClick={onAnother}>
            Add another driver
          </Button>
        </div>
      </div>
    </Card>
  );
}

function Form({ vehicleTypes, onAnother }: { vehicleTypes: string[]; onAnother: () => void }) {
  const [state, action, pending] = useActionState(createDriver, {});
  if (state.created) return <Created created={state.created} onAnother={onAnother} />;
  const v = state.values ?? {};
  const e = state.errors ?? {};
  return (
    <Card>
      {/* React resets a form after its action; a new key brings back what was typed. */}
      <form
        key={JSON.stringify(v)}
        action={action}
        noValidate
        className="flex max-w-xl flex-col gap-5"
        aria-label="Add driver"
      >
        {state.message && (
          <p role="alert" className="rounded-md bg-error-surface px-4 py-3 text-error-text">
            {state.message}
          </p>
        )}
        <TextField
          label="Full name"
          name="fullName"
          autoComplete="off"
          required
          maxLength={120}
          defaultValue={v.fullName}
          error={e.fullName}
        />
        <TextField
          label="Phone number"
          name="phone"
          type="tel"
          inputMode="tel"
          autoComplete="off"
          required
          placeholder="+252634000000"
          hint="The driver signs in with this number. It cannot be changed later."
          defaultValue={v.phone}
          error={e.phone}
        />
        <Select
          label="Vehicle"
          name="vehicleType"
          required
          placeholder="Choose a vehicle"
          options={vehicleTypes.map((t) => ({ value: t, label: t }))}
          defaultValue={v.vehicleType ?? ''}
          error={e.vehicleType}
        />
        <TextField
          label="Plate number (optional)"
          name="plateNumber"
          autoComplete="off"
          maxLength={20}
          defaultValue={v.plateNumber}
          error={e.plateNumber}
        />
        <Select
          label="App language"
          name="preferredLanguage"
          options={[
            { value: 'so', label: 'Somali' },
            { value: 'en', label: 'English' },
          ]}
          defaultValue={v.preferredLanguage || 'so'}
        />
        <div className="flex flex-wrap gap-3">
          <Button type="submit" icon={UserPlus} loading={pending}>
            Add driver
          </Button>
          <Link href="/drivers" className={linkButton('secondary')}>
            Cancel
          </Link>
        </div>
      </form>
    </Card>
  );
}

/**
 * "Add another driver" starts a fresh form (and forgets the shown password). So does leaving the
 * page: Next keeps a left page hidden for the Back button, and the temporary password must not
 * stay in it.
 */
export function CreateDriverForm({ vehicleTypes }: { vehicleTypes: string[] }) {
  const [round, setRound] = useState(0);
  useEffect(() => () => setRound((n) => n + 1), []);
  return <Form key={round} vehicleTypes={vehicleTypes} onAnother={() => setRound((n) => n + 1)} />;
}
