# Performance Optimization — Caching & Reduced Listeners

Goal: Cache static data, only fetch updates when needed, avoid unnecessary real-time listeners.

## Steps

- [x] 1. Create `lib/services/cache_service.dart` — lightweight in-memory TTL cache (`get`, `set`, `getOrFetch`, `invalidate`, `invalidatePrefix`).
- [x] 2. Enable Firestore offline persistence in `lib/main.dart`.
- [x] 3. Refactor `NotificationService` — one-time `.get()` fetches backed by short-TTL cache; invalidate on mark-as-read.
- [x] 4. Refactor `StudentDashboard` — remove unread-badge `StreamBuilder`; fetch once + refresh after returning from Notifications page.
- [x] 5. Refactor `NotificationsPage` — one-time fetch + pull-to-refresh; update items locally on tap.
- [x] 6. Refactor `TeacherStudentsPage` — one-time fetch + pull-to-refresh; update status locally after approve/reject.
- [x] 7. Refactor `ManageStudentsPage` — convert to `StatefulWidget`; one-time fetch + pull-to-refresh.
- [x] 8. Refactor `ManageTeachersPage` — one-time fetch; reload after add/approve/reject/delete.
- [x] 9. Refactor `ConnectivityService` — lifecycle-aware checks, no perpetual polling.
- [x] 10. Verify with `flutter analyze`.

