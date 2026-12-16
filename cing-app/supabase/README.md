# Supabase

專案 `cing-app`（ref `iyjoasafkcnmmsfzseuk`）。Migration 已以 `cleaning_workflow_rpcs` 套用：
新增 `cleaning_jobs.distance_km` 與 RPC `accept_job / cancel_job / submit_cleaning / review_job / submit_brief`
（皆 security definer + 角色檢查，僅 authenticated 可呼叫）。示範資料由 host@c-ing.app / cleaner@c-ing.app 擁有。
連線設定可用 `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_KEY=…` 覆蓋。
