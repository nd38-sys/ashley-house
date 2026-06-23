-- 記錄稽核日誌 append-only 的已知限制（全面稽核發現）。依決策「維持現狀、只記錄」，不修改凍結的稽核模組程式碼。
insert into public.system_docs (id, section, title, content, sort_order) values
('c3333333-0000-4000-8000-000000000008', '資安', '稽核日誌 append-only 的已知限制（TRUNCATE）',
 E'audit_logs 以「無 UPDATE/DELETE 政策 + prevent_audit_mutation 觸發器」實作 append-only，對前端 anon/authenticated 經由 PostgREST 完全擋住改/刪。已知限制：(1) Supabase 預設 GRANT ALL 使 anon/authenticated/service_role 在 DB 角色層擁有 TRUNCATE 權，而 TRUNCATE 不受 RLS 與 BEFORE UPDATE/DELETE 觸發器約束，理論上可清空整張稽核表；(2) service_role 可用 session_replication_role=replica 暫停觸發器後改/刪。實務風險低：PostgREST 沒有 TRUNCATE 動詞，一般使用者經 API 打不到，需直連資料庫（持有 DB 角色憑證）才能利用；service_role 僅用於後端 Edge Function、不外洩到前端。決策：維持現狀、僅記錄；若日後要硬化，於正式環境對 audit_logs 執行 REVOKE TRUNCATE/UPDATE/DELETE FROM anon, authenticated（屬凍結的稽核模組，需經負責人同意）。',
 37)
on conflict (id) do nothing;
