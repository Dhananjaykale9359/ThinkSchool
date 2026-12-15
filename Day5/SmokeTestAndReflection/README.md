# Day 5 - Smoke Test and Week 1 Reflection

## Overview

This task verifies the deployed Quotes API on Azure and reviews the work completed during Week 1.

The goal is to check whether the deployed application is reachable, verify endpoint behavior, identify fragile areas, and reflect on the engineering workflow.

## Deployment

- Platform: Azure Container Apps
- Application: quotes-api-day5
- Revision: quotes-api-day5--0000004
- Health endpoint: /health
- Health status: Healthy

## Smoke Testing

All 12 API endpoint routes were exercised against the deployed URL.

The checks covered:

- Application health
- Authentication and refresh-token rejection
- Public quote retrieval
- Quote creation, update, and deletion authorization
- Collection creation and item authorization

The detailed results and observed responses are available in [SmokeTestResults.md](SmokeTestResults.md).

## Important Findings

1. The logout endpoint returned HTTP 200 for an invalid refresh token, while the inspected source implementation indicates that HTTP 401 is expected.
2. The deployed quote database returned an empty list.
3. A valid production test account was not established, so successful authenticated workflows remain unverified.

These findings are documented rather than hidden. No previous task files or application source code were changed as part of this documentation work.

## Week 1 Reflection

The written Week 1 reflection is maintained separately in [Week1Reflection.md](Week1Reflection.md).

## Conclusion

The deployed API is reachable and responds to health and several endpoint checks. The smoke test also identified behavior that needs further investigation.

The main lesson is that deploying an application is not enough. An engineer must verify its behavior, understand its limitations, and communicate issues clearly.
