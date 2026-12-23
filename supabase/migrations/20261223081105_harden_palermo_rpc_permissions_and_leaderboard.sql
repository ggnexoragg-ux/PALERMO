-- Keep admin SECURITY DEFINER procedures unavailable to anonymous callers.
REVOKE EXECUTE ON FUNCTION public.palermo_admin_dashboard() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.palermo_admin_delete_bug_report(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.palermo_admin_retire_room(text) FROM PUBLIC, anon;

-- The v2 recorder is the only result-writing RPC used by the current client.
-- It requires an authenticated account and is idempotent by (user_id, match_id).
REVOKE EXECUTE ON FUNCTION public.palermo_record_match_result_v2(uuid, boolean, boolean, text, text, integer, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.palermo_record_match_result_v2(uuid, boolean, boolean, text, text, integer, integer) TO authenticated;

-- The old recorder increments aggregate stats without a match id or deduplication.
-- It is not called by the current client, so remove client-role access.
REVOKE EXECUTE ON FUNCTION public.palermo_record_match_result(boolean, boolean) FROM PUBLIC, anon, authenticated;

-- Achievement calculation is an internal helper invoked by the v2 SECURITY DEFINER RPC.
REVOKE EXECUTE ON FUNCTION public.palermo_calculate_achievements(uuid) FROM PUBLIC, anon, authenticated;

-- Pin search_path for privileged routines whose object references are schema-qualified.
ALTER FUNCTION public.palermo_admin_dashboard() SET search_path = '';
ALTER FUNCTION public.palermo_admin_delete_bug_report(uuid) SET search_path = '';
ALTER FUNCTION public.palermo_admin_retire_room(text) SET search_path = '';
ALTER FUNCTION public.palermo_record_match_result_v2(uuid, boolean, boolean, text, text, integer, integer) SET search_path = '';
ALTER FUNCTION public.palermo_record_match_result(boolean, boolean) SET search_path = '';
ALTER FUNCTION public.palermo_calculate_achievements(uuid) SET search_path = '';

-- Evaluate auth.uid() once per request rather than once per history row.
ALTER POLICY "Users can read own Palermo match history"
ON public.palermo_match_history
USING ((select auth.uid()) = user_id);

-- Support the leaderboard's ranked-player filter and sort order.
CREATE INDEX IF NOT EXISTS palermo_profiles_leaderboard_idx
ON public.palermo_profiles (wins DESC, mvps DESC, games_played DESC)
WHERE games_played > 0;
