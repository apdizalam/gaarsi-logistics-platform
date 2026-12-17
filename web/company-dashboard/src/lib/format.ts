/** Shared display formats for the dashboard (English for now; Somali arrives with i18n). */
const dateTime = new Intl.DateTimeFormat('en-GB', {
  day: 'numeric',
  month: 'short',
  hour: '2-digit',
  minute: '2-digit',
  timeZone: 'Africa/Mogadishu',
});

export const formatDateTime = (iso: string) => dateTime.format(new Date(iso));

export function formatMoney(amount: string | null, currency: string | null): string {
  if (amount == null || !currency) return '—';
  const n = Number(amount);
  if (!Number.isFinite(n)) return '—';
  return new Intl.NumberFormat('en-US', { style: 'currency', currency }).format(n);
}

export function formatDistance(metres: number | null): string {
  if (metres == null) return '—';
  return metres < 1000 ? `${Math.round(metres)} m` : `${(metres / 1000).toFixed(1)} km`;
}
