export type Metric = {
  date: string;
  installs: number;
  uninstalls: number;
  active_installs: number;
  rating_avg: number | null;
  ratings_count: number;
  crashes: number;
};

export type Announcement = {
  id: string;
  title: string;
  body: string;
  kind: 'news' | 'update' | 'tip';
  link: string | null;
  published: boolean;
  published_at: string;
  expires_at: string | null;
};

export type Feedback = {
  id: string;
  message: string;
  contact: string | null;
  app_version: string | null;
  created_at: string;
  resolved: boolean;
};
