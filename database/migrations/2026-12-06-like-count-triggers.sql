-- Keep aggregate like counters accurate for both catalogues.
-- Atomic +/- updates avoid a count(*) race when multiple users like at once.

CREATE OR REPLACE FUNCTION public.bump_wallpaper_like_count()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $fn$
BEGIN
  UPDATE public.wallpapers
  SET likes_count = GREATEST(COALESCE(likes_count, 0) +
    CASE WHEN TG_OP = 'INSERT' THEN 1 ELSE -1 END, 0)
  WHERE id = CASE WHEN TG_OP = 'INSERT' THEN NEW.wallpaper_id ELSE OLD.wallpaper_id END;

  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END;
$fn$;

CREATE OR REPLACE FUNCTION public.bump_desktop_wallpaper_like_count()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $fn$
BEGIN
  UPDATE public.desktop_wallpapers
  SET likes_count = GREATEST(COALESCE(likes_count, 0) +
    CASE WHEN TG_OP = 'INSERT' THEN 1 ELSE -1 END, 0)
  WHERE id = CASE WHEN TG_OP = 'INSERT' THEN NEW.wallpaper_id ELSE OLD.wallpaper_id END;

  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END;
$fn$;

DROP TRIGGER IF EXISTS wallpaper_likes_count_trigger ON public.wallpaper_likes;
CREATE TRIGGER wallpaper_likes_count_trigger
  AFTER INSERT OR DELETE ON public.wallpaper_likes
  FOR EACH ROW EXECUTE FUNCTION public.bump_wallpaper_like_count();

DROP TRIGGER IF EXISTS desktop_wallpaper_likes_count_trigger ON public.desktop_wallpaper_likes;
CREATE TRIGGER desktop_wallpaper_likes_count_trigger
  AFTER INSERT OR DELETE ON public.desktop_wallpaper_likes
  FOR EACH ROW EXECUTE FUNCTION public.bump_desktop_wallpaper_like_count();
