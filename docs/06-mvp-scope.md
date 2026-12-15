# 06 · MVP Scope

> Source of truth: Notion. Exported 2026-12-14.

> The MVP covers four roles and two AI features. Anything not listed here is Version 2 or later. Scope changes must update this page first.

## Customer — Flutter

- [ ] Registration and login
- [ ] Create delivery requests
- [ ] Enter pickup and destination (map pin, saved place, landmark description)
- [ ] View delivery status and timeline
- [ ] Track driver on a live map
- [ ] Delivery history
- [ ] Receive notifications (in-app and push)
- [ ] Basic AI delivery assistant

## Driver — Flutter

- [ ] Login (company-issued account)
- [ ] Driver profile
- [ ] View assigned deliveries
- [ ] Accept eligible assignments
- [ ] Update delivery status
- [ ] Share GPS during active deliveries only
- [ ] Complete deliveries
- [ ] Delivery history

## Company Admin — Web

- [ ] Secure login
- [ ] Company dashboard
- [ ] Manage parcels and deliveries
- [ ] Manage drivers
- [ ] Assign drivers
- [ ] Monitor active deliveries
- [ ] View live delivery locations
- [ ] Basic reports
- [ ] Company settings (including staff, pricing, API keys and webhook)

## Super Admin — Separate Web Dashboard

- [ ] Secure login
- [ ] Manage companies
- [ ] Approve company registrations
- [ ] Activate or suspend companies
- [ ] Manage platform users
- [ ] Platform-wide statistics
- [ ] Platform configuration
- [ ] Audit log review

The Company Dashboard and the Super Admin Dashboard are **separate web applications** with separate navigation, separate login pages and separate permission checks on the backend.

## AI — MVP

- [ ] Somali/English delivery assistant (answers only from verified backend data)
- [ ] Address clarification assistance (suggestion the user confirms on the map)

AI never invents order statuses, parcel locations or payment values.

## Cross-cutting MVP requirements

- [ ] Multi-tenant isolation enforced on the backend and proven by tests
- [ ] Audit logging of sensitive actions
- [ ] Somali and English UI strings
- [ ] Native local setup guide (Windows: PostgreSQL + PostGIS service)
- [ ] CI with lint, type check and tests
- [ ] Mock partner integration demo (API key + webhook)

## Excluded from MVP

Tracked as Future Enhancement tasks and on **[16 · Future Enhancements](16-future-enhancements.md)**:

- Online payment gateways
- Advanced route optimization
- Machine-learning ETA prediction
- Warehouse management
- Complex financial accounting
- Loyalty systems
- Advanced analytics
- Production integrations with real external companies without authorization

## Version 2 candidates (after MVP release)

Password reset by OTP · 2FA for admins · proof-of-delivery photo and signature · customer ratings · dark mode · SMS notifications · offline queue for driver status updates · multi-stop deliveries.
