-- Enable Neon Data API access with Neon Auth JWTs.
-- Public catalog data is readable by anonymous and authenticated users.
-- User-specific likes/saves are restricted to the JWT subject via RLS.

GRANT USAGE ON SCHEMA public TO anonymous, authenticated;

GRANT SELECT ON public.wallpapers, public.categories, public.wallpaper_tag_groups, public.desktop_wallpapers
  TO anonymous, authenticated;

GRANT SELECT, INSERT, DELETE ON public.wallpaper_likes, public.wallpaper_saved,
  public.desktop_wallpaper_likes, public.desktop_wallpaper_saved TO authenticated;

GRANT USAGE, SELECT ON SEQUENCE public.wallpaper_likes_id_seq,
  public.desktop_wallpaper_likes_id_seq TO authenticated;

ALTER TABLE public.wallpapers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.desktop_wallpapers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallpaper_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallpaper_saved ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.desktop_wallpaper_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.desktop_wallpaper_saved ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS wallpapers_public_read ON public.wallpapers;
CREATE POLICY wallpapers_public_read ON public.wallpapers
  FOR SELECT TO anonymous, authenticated USING (true);

DROP POLICY IF EXISTS categories_public_read ON public.categories;
CREATE POLICY categories_public_read ON public.categories
  FOR SELECT TO anonymous, authenticated USING (true);

DROP POLICY IF EXISTS desktop_wallpapers_active_read ON public.desktop_wallpapers;
CREATE POLICY desktop_wallpapers_active_read ON public.desktop_wallpapers
  FOR SELECT TO anonymous, authenticated USING (is_active = TRUE);

ALTER TABLE public.wallpaper_likes ALTER COLUMN user_id SET DEFAULT auth.user_id();
ALTER TABLE public.wallpaper_saved ALTER COLUMN user_id SET DEFAULT auth.user_id();
ALTER TABLE public.desktop_wallpaper_likes ALTER COLUMN user_id SET DEFAULT auth.user_id();
ALTER TABLE public.desktop_wallpaper_saved ALTER COLUMN user_id SET DEFAULT auth.user_id();

DROP POLICY IF EXISTS wallpaper_likes_own_rows ON public.wallpaper_likes;
CREATE POLICY wallpaper_likes_own_rows ON public.wallpaper_likes
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

DROP POLICY IF EXISTS wallpaper_saved_own_rows ON public.wallpaper_saved;
CREATE POLICY wallpaper_saved_own_rows ON public.wallpaper_saved
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

DROP POLICY IF EXISTS desktop_wallpaper_likes_own_rows ON public.desktop_wallpaper_likes;
CREATE POLICY desktop_wallpaper_likes_own_rows ON public.desktop_wallpaper_likes
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

DROP POLICY IF EXISTS desktop_wallpaper_saved_own_rows ON public.desktop_wallpaper_saved;
CREATE POLICY desktop_wallpaper_saved_own_rows ON public.desktop_wallpaper_saved
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());
