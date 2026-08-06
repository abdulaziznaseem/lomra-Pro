/** Single source of truth for URLs, so links survive route renames. */
export const routes = {
  discover: "/discover",
  wanted: "/wanted",
  sell: "/sell",
  messages: "/messages",
  settings: "/settings",
  book: (id: string) => `/book/${id}`,
  listing: (id: string) => `/listing/${id}`,
  profile: (username: string) => `/u/${username}`,
} as const;
