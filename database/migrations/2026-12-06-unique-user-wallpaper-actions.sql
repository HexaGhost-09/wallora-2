-- Enforce one like/save per user and wallpaper.
-- The production audit found duplicate Android likes; retain the oldest row.
WITH ranked AS (
  SELECT id,
         row_number() OVER (
           PARTITION BY user_id, wallpaper_id
           ORDER BY id
         ) AS duplicate_rank
  FROM public.wallpaper_likes
)
DELETE FROM public.wallpaper_likes AS likes
USING ranked
WHERE likes.id = ranked.id
  AND ranked.duplicate_rank > 1;

CREATE UNIQUE INDEX IF NOT EXISTS wallpaper_likes_user_wallpaper_uidx
  ON public.wallpaper_likes (user_id, wallpaper_id);

CREATE UNIQUE INDEX IF NOT EXISTS wallpaper_saved_user_wallpaper_uidx
  ON public.wallpaper_saved (user_id, wallpaper_id);

CREATE INDEX IF NOT EXISTS wallpaper_likes_wallpaper_idx
  ON public.wallpaper_likes (wallpaper_id);
