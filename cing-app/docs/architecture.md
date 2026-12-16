# c-ing 後端架構規劃

## 現況（Demo / 夥伴測試）
- Flutter（房東端 + 清潔員端）直接連 Supabase：Auth、Postgres、RLS、RPC。
- RPC：`accept_job`、`cancel_job`、`submit_cleaning`、`review_job`、`submit_brief`（security definer + 角色檢查）。
- App 透過 `lib/data/backend.dart` 存取資料；未注入後端時使用假資料（測試用）。

## 目標架構

```
Flutter（房東 / 清潔員） ──REST + WebSocket──► Go API（模組化單體）
                                               ├─ 登入、角色權限（JWT）
                                               ├─ 訂房 / 清潔案狀態機（交易）
                                               ├─ 即時訊息、案件狀態推送
                                               ├─ 背景任務（排程、提醒）
                                               └─ 照片上傳（S3 預簽網址）
                                                     │
                     Postgres（+ pgvector） ◄──────────┤
                     Redis（pub/sub、快取）  ◄──────────┤
                     S3 相容儲存（R2 / MinIO） ◄────────┤
                                                     │ 內部 HTTP / 佇列
                                               Python AI 服務（FastAPI）
                                               ├─ 清潔照片檢查（視覺模型）
                                               └─ 客服 / 房客問答（RAG）
```

### 選型理由
- **Postgres**：開源標準，資料與 migration 可攜，不綁特定廠商。
- **Go**：核心 API。適合即時、高併發，部署為單一執行檔。
- **Python**：AI 生態最完整；獨立成服務，AI 變慢或故障時不影響主流程。
- **Docker Compose + VPS**：低月費、可自行維運。

## 設計重點（每項需在實作時補上做法與取捨）
1. **狀態機與交易**：open → booked → cleaning → pending_review → returned / done；防止重複接案（鎖 / 樂觀並行控制）。
2. **權限**：房東 / 清潔員 / 房客的讀寫範圍；API 層與資料庫層的分工。
3. **即時**：WebSocket 推送訊息與案件狀態、斷線重連、多實例以 Redis pub/sub 同步。
4. **檔案**：預簽網址直傳；縮圖與清理由背景任務處理。
5. **AI 整合**：非同步、逾時、降級，不阻塞主流程。
6. **維運**：CI/CD、migration、結構化日誌、健康檢查、定期備份（pg_dump 異地）。

## 階段
1. 夥伴測試：維持 Supabase。
2. Go API：登入、狀態機、權限；沿用現有資料表；Flutter 只換資料存取層。
3. WebSocket 即時訊息、照片上傳、背景任務。
4. Python AI 服務：先做清潔照片檢查。
