CREATE OR REPLACE FUNCTION public.is_workspace_member()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid()) $$;

REVOKE EXECUTE ON FUNCTION public.is_workspace_member() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_workspace_member() TO authenticated, service_role;

-- New sign-ups no longer become workspace members automatically.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (NEW.id, NEW.email, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email));
  RETURN NEW;
END; $function$;

DROP POLICY "topics shared ALL" ON public.topics;
CREATE POLICY "workspace members manage topics" ON public.topics FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "content plan shared" ON public.content_plan;
CREATE POLICY "workspace members manage content plan" ON public.content_plan FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "auth manage books" ON public.kb_book_chunks;
DROP POLICY "auth read books" ON public.kb_book_chunks;
CREATE POLICY "workspace members manage books" ON public.kb_book_chunks FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "shared playlists" ON public.youtube_playlists;
CREATE POLICY "workspace members manage playlists" ON public.youtube_playlists FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "shared materials" ON public.raw_materials;
CREATE POLICY "workspace members manage materials" ON public.raw_materials FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "profiles readable by authenticated" ON public.profiles;
CREATE POLICY "own profile or workspace members read profiles" ON public.profiles FOR SELECT TO authenticated
  USING (id = (select auth.uid()) OR (select public.is_workspace_member()));

DROP POLICY "shared integration settings" ON public.integration_settings;
CREATE POLICY "workspace members manage integration settings" ON public.integration_settings FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "digests all" ON public.digests;
CREATE POLICY "workspace members manage digests" ON public.digests FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "outputs all" ON public.content_outputs;
CREATE POLICY "workspace members manage outputs" ON public.content_outputs FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "styles all" ON public.style_templates;
CREATE POLICY "workspace members manage styles" ON public.style_templates FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "shared channels" ON public.channels;
CREATE POLICY "workspace members manage channels" ON public.channels FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));

DROP POLICY "positions all" ON public.expert_positions;
CREATE POLICY "workspace members manage positions" ON public.expert_positions FOR ALL TO authenticated
  USING ((select public.is_workspace_member())) WITH CHECK ((select public.is_workspace_member()));