# Biah.pk Rishta Ads REST API v1 Integration

Centralized configuration: `lib/core/config/api_config.dart`  
Client service: `lib/services/rishta_api_service.dart`

Base URL:
```text
https://biah.pk/ads/api/v1/
```

---

## 1. Endpoints Used

### A. Fetch Advertisements — `GET ads.php`
- **Query Parameters:** `page`, `limit` (default `20`, max `50`), `city`, `gender`, `marital_status`, `min_age`, `max_age`.
- **Observed Live Response (`2026-12-02`):**
  ```json
  {
    "success": true,
    "message": "Advertisements retrieved successfully.",
    "pagination": {
      "current_page": 1,
      "per_page": 50,
      "total_ads": 0,
      "total_pages": 0
    },
    "filters": {
      "city": "",
      "gender": "",
      "min_age": null,
      "max_age": null,
      "marital_status": ""
    },
    "data": []
  }
  ```
- **Limitation Noted:** At verification time, `total_ads` was `0`, so individual ad object field names (`id`, `ad_text`, `city`, `gender`, `age`, `marital_status`, `created_at`, `expires_at`, `days_remaining`) are parsed defensively with fallback aliases (`ad_id`, `created_date`, `expiry_date`) against the documented contract.

### B. Fetch Cities — `GET cities.php`
- **Observed Live Response (`2026-12-02`):**
  ```json
  {
    "success": true,
    "message": "Cities retrieved successfully.",
    "data": []
  }
  ```
- **Behavior:** No hardcoded city list is used. When `data` is empty (when zero approved ads exist), the Filter sheet states that no active cities are returned by the server, and the Post Ad screen allows typing the city name manually so submissions are never blocked.

### C. Submit Advertisement — `POST submit.php`
- **Content-Type:** `application/json`
- **Required Fields:** `ad_text` (1–300 chars), `city`, `gender` (`Male`/`Female`), `age` (18–100), `marital_status` (`Never Married`/`Divorced`/`Widowed`), `phone_number`, `phone_consent` (`true` enforced in app).
- **Optional Fields:** `contact_name`, `email`.
- **Observed Live Response (`2026-12-02`):**
  ```json
  {
    "success": true,
    "message": "Your advertisement has been submitted for review.",
    "data": {
      "id": "RCA-000008",
      "status": "pending",
      "expires_at": "2026-12-09 10:05:05"
    }
  }
  ```
- **Moderation:** Ads enter `pending` review and are not published immediately.

### D. Reveal Phone Number — `POST reveal-phone.php`
- **Content-Type:** `application/json`
- **Request Body:** `{"ad_id": "<id>"}`
- **Observed Live Behavior (`2026-12-02`):**
  - Sending `{"id": 1}` returned `{"success":false,"message":"Invalid advertisement ID."}`
  - Sending `{"ad_id": 1}` returned `{"success":false,"message":"Phone number is unavailable for this advertisement."}`
  - Accordingly, `RishtaApiService.revealPhone` strictly sends `ad_id` and safely parses `phone` / `phone_number` (top-level or under `data`).
- **Limitation Noted:** Because `total_ads` was `0`, a positive phone-reveal response could not be tested live against an approved ad; the parser is built defensively and unit-tested against mocked responses.

---

## 2. Verified Website & Policy URLs

Tested via `curl` on `2026-12-02`:
- `https://biah.pk/` -> `200 OK`
- `https://biah.pk/ads/` -> `200 OK`
- `https://biah.pk/ads/about.php` -> `200 OK`
- `https://biah.pk/ads/safety.php` -> `200 OK`
- `https://biah.pk/privacy` -> `200 OK`
- `https://biah.pk/terms` -> `200 OK`
- `https://biah.pk/contact` -> `200 OK`
- `https://biah.pk/safety` -> **`404 Not Found`** (explicitly avoided; the app uses `https://biah.pk/ads/safety.php`).

---

## 3. Unsupported Endpoint Notice

The Biah.pk REST API v1 does not provide an advertisement reporting endpoint. The in-app **Report Ad** bottom sheet transparently informs users of this limitation and provides direct reporting via `mailto:support@biah.pk` (prefilled with Ad ID and reason) or `https://biah.pk/contact`.
