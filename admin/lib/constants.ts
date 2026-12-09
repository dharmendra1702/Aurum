export const IDLE_LOGOUT_MS = 30 * 60 * 1000;
export const CONFIG_KEYS = [
  { key: 'min_version', label: 'Minimum version', hint: 'Apps older than this show an "update needed" notice. Example: 1.1.0' },
  { key: 'latest_version', label: 'Latest version', hint: 'Newest version on Google Play. Example: 1.2.0' },
  { key: 'update_url', label: 'Update link', hint: 'Usually your Play Store link (https only).' },
  { key: 'message', label: 'Notice banner', hint: 'Short message shown on Home for people who turned update checks on. Leave empty for none.' },
] as const;
