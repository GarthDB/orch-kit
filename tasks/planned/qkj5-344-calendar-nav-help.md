# qkj5.344: calendar recipe draws previous/next buttons and help text
STATUS: ready
HOST: local (Figma token needed)
VARIANT: data
CONFLICT: G1 (calendar only; check tasks/calendar-*.md and running authors before starting)

Goal: calendar recipe draws previous-button, next-button (quiet action-button, first and last visible month) and help-text.
Bead: qkj5.344. Verified on origin/main 2026-12-05: visuals/calendar.json has no previous/next/help parts; components/calendar.json anatomy describes them (lines ~244-253). date-picker.json already uses kind:"component" parts (field-label, help-text, in-field-button).
In scope: kind:"component" parts in visuals/calendar.json with sizeMap, presentWhen/placement for first/last month, relationships; fixtures for calendar; changeset.
Out of scope: anatomy component field (not built), weekday/title colors, other calendar tasks.
Constraints: data-only; Figma compare yourself; calendar renders without these parts must match base.
Precedent: date-picker.json nested component parts; PR 2277 (nested icon override) for nested forwarding.
Stop if: the engine cannot place a nested part on only the first/last repeated month; report the exact limit.
