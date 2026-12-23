-- Room-registry requests in the Palermo browser client deliberately use the
-- public anon API key plus a random host token, not a signed-in user session.
-- Keep these RPCs callable by anon and remove the unnecessary authenticated grant.
REVOKE EXECUTE ON FUNCTION public.palermo_register_room(text, text, text, text, text, integer, integer, integer, integer, boolean, boolean, text) FROM authenticated;
REVOKE EXECUTE ON FUNCTION public.palermo_update_room(text, text, text, text, text, integer, integer, integer, integer, boolean, boolean, text) FROM authenticated;
REVOKE EXECUTE ON FUNCTION public.palermo_retire_room(text, text) FROM authenticated;

GRANT EXECUTE ON FUNCTION public.palermo_register_room(text, text, text, text, text, integer, integer, integer, integer, boolean, boolean, text) TO anon;
GRANT EXECUTE ON FUNCTION public.palermo_update_room(text, text, text, text, text, integer, integer, integer, integer, boolean, boolean, text) TO anon;
GRANT EXECUTE ON FUNCTION public.palermo_retire_room(text, text) TO anon;
