# Day 5 - Deployed API Smoke Test Results

## Deployment Information

- Application: Quotes API
- Hosting: Azure Container Apps
- Container App: quotes-api-day5
- Revision: quotes-api-day5--0000004
- Image: crgiixw34ui3ui2.azurecr.io/quotes-api:day5-root
- Health endpoint: Healthy
- Running replicas: 1

## Smoke Test Results

| # | Method | Endpoint | Test Scenario | Actual Result | Status |
|---|---|---|---|---|---|
| 1 | GET | /health | Check application health | 200 OK | Pass |
| 2 | POST | /api/auth/login | Login with invalid credentials | 401 Unauthorized | Pass |
| 3 | POST | /api/auth/refresh | Submit invalid refresh token | 401 Unauthorized | Pass |
| 4 | POST | /api/auth/logout | Submit unique invalid refresh token | 200 OK | Needs Investigation |
| 5 | GET | /api/quotes | Retrieve public quote list | 200 OK; empty list | Pass |
| 6 | GET | /api/quotes/{id} | Retrieve a nonexistent quote | 404 Not Found | Pass |
| 7 | POST | /api/quotes | Create quote without access token | 401 Unauthorized | Pass |
| 8 | PUT | /api/quotes/{id} | Update quote without access token | 401 Unauthorized | Pass |
| 9 | DELETE | /api/quotes/{id} | Delete quote without access token | 401 Unauthorized | Pass |
| 10 | POST | /api/collections | Create collection without access token | 401 Unauthorized | Pass |
| 11 | POST | /api/collections/{id}/items | Add item without access token | 401 Unauthorized | Pass |
| 12 | DELETE | /api/collections/{id}/items/{quoteId} | Remove item without access token | 401 Unauthorized | Pass |

## Findings and Fragile Areas

### 1. Logout response mismatch

The deployed logout endpoint returned HTTP 200 when given a unique invalid refresh token.

The inspected source implementation checks whether the token exists or is already revoked and returns Unauthorized when either condition is true.

Expected response: 401 Unauthorized.

Actual response: 200 OK.

This discrepancy needs further investigation. No application code or Azure configuration was changed during this smoke test.

### 2. Empty quote database

The public quote list endpoint returned HTTP 200 with an empty list.

The endpoint is reachable, but successful quote creation and retrieval using authenticated requests have not yet been verified against the deployed database.

### 3. Production test account

A valid production test account has not been established. The inspected development user seeder runs only in the Development environment.

Therefore, successful authenticated login, quote CRUD, collection operations, and refresh-token rotation remain unverified.

## Testing Limitations

All 12 endpoint routes were exercised, but this does not mean all 12 passed complete end-to-end workflows.

Most protected endpoint checks verified that unauthenticated requests were rejected correctly.

Successful authenticated workflows, request validation scenarios, and full refresh-token lifecycle testing remain outstanding.

## Conclusion

The deployed API is reachable and its health endpoint reports a healthy status. Public endpoint behavior and several authentication rejection paths were verified.

The logout response mismatch and the absence of a confirmed production test account are the main findings to investigate before considering the deployed API fully smoke-tested.
