// Server only: the company's deliveries (FR-CMP-03).
//
// The backend endpoints arrive with Notion tasks 60-63 and are connected end to end in task 68.
// These types are the contract the pages are built and tested against (doc 12; the same field
// names as the mobile app's delivery model). Until then, a 404 from the list means "not
// available yet", and the pages say so.
import type { DeliveryStatus } from '@gaarsi/ui';
import { backend } from './backend';

export type SizeCategory = 'SMALL' | 'MEDIUM' | 'LARGE';

export interface Point {
  lat: number;
  lng: number;
}

export interface DeliverySummary {
  id: string;
  trackingCode: string;
  status: DeliveryStatus;
  pickupText: string;
  dropoffText: string;
  recipientName: string;
  recipientPhone: string;
  customer: { fullName: string; phone: string } | null;
  driver: { id: string; fullName: string } | null;
  /** Decimal string, set only by the backend (BR-08). */
  feeAmount: string | null;
  currency: string | null;
  createdAt: string;
}

export interface Delivery extends DeliverySummary {
  pickup: Point;
  dropoff: Point;
  pickupLandmark: string | null;
  dropoffLandmark: string | null;
  parcelDescription: string;
  sizeCategory: SizeCategory;
  notes: string | null;
  distanceM: number | null;
  paymentMethod: 'CASH';
  failureReason: string | null;
}

/** One status change (BR-02, `delivery_events`). */
export interface DeliveryEvent {
  id: string;
  fromStatus: DeliveryStatus | null;
  toStatus: DeliveryStatus;
  createdAt: string;
  actor: { fullName: string; role: string } | null;
  note: string | null;
}

export interface Quote {
  distanceM: number;
  feeAmount: string;
  currency: string;
}

export const PAGE_SIZE = 20;

/** Before pickup, a company can cancel (BR-01 side exit; permissions matrix). */
export const CANCELLABLE: readonly DeliveryStatus[] = ['PENDING', 'ASSIGNED', 'ACCEPTED'];

export const SIZE_LABELS: Record<SizeCategory, string> = {
  SMALL: 'Small (fits in a bag)',
  MEDIUM: 'Medium (a box)',
  LARGE: 'Large (needs a car)',
};

export type Unavailable = { ok: false; unavailable: true };

const unavailable = (status: number): Unavailable | null =>
  status === 404 || status === 501 ? { ok: false, unavailable: true } : null;

export async function listDeliveries(filters: { status?: string; q?: string; cursor?: string }) {
  const query = new URLSearchParams({ limit: String(PAGE_SIZE) });
  if (filters.status) query.set('status', filters.status);
  if (filters.q) query.set('q', filters.q);
  if (filters.cursor) query.set('cursor', filters.cursor);
  const result = await backend<{ data: DeliverySummary[]; nextCursor: string | null }>(
    'GET',
    `/company/deliveries?${query}`,
  );
  if (result.ok) return { ok: true as const, ...result.data, unavailable: false as const };
  return unavailable(result.error.status) ?? { ...result, unavailable: false as const };
}

/** The delivery and its timeline, or null when it is not this company's. */
export async function getDelivery(id: string) {
  const [detail, events] = await Promise.all([
    backend<{ delivery: Delivery }>('GET', `/company/deliveries/${encodeURIComponent(id)}`),
    backend<{ data: DeliveryEvent[] }>('GET', `/deliveries/${encodeURIComponent(id)}/events`),
  ]);
  if (!detail.ok) {
    if (detail.error.status === 404) return { ok: true as const, delivery: null, events: [] };
    return detail;
  }
  return {
    ok: true as const,
    delivery: detail.data.delivery,
    // The timeline is shown oldest first; without it the page still shows the delivery.
    events: events.ok
      ? [...events.data.data].sort((a, b) => a.createdAt.localeCompare(b.createdAt))
      : null,
  };
}
