-- 在每支業務 RPC 開頭加上審核檢查
do $$
declare
  f text;
  def text;
begin
  foreach f in array array['accept_job(uuid)','cancel_job(uuid)','submit_cleaning(uuid, jsonb)',
                           'review_job(uuid, jsonb, text)','submit_brief(uuid, jsonb)'] loop
    def := pg_get_functiondef(('public.' || f)::regprocedure);
    if position('require_approved' in def) = 0 then
      def := regexp_replace(def, E'\nbegin\n', E'\nbegin\n  perform private.require_approved();\n');
      execute def;
    end if;
  end loop;
end $$;
