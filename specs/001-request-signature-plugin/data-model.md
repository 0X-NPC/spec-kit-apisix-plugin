# Data Model: Plugin Configuration Schema

**Feature**: Request Body Signature Plugin
**Date**: 2025-11-12

This document defines the configuration schema for the `request-signature` plugin. The schema will be used by APISIX to validate the plugin's configuration on a route or service.

## Entity: `request-signature` Plugin Configuration

This entity represents the set of rules that govern how the request body is rewritten and signed.

| Field Name | Type | Required | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `body_attribute` | string | No | `body` | The attribute name in the new JSON body where the original request body will be placed. |
| `static_params` | object | No | `{}` | A key-value map of static parameters (e.g., `appId`, `apiKey`) to be added to the new JSON body. |
| `signature` | object | No | `{ "enabled": true }` | Configuration for the signature generation. |
| `signature.enabled` | boolean | No | `true` | Whether to enable or disable signature generation. |
| `signature.secret_key` | string | Yes (if enabled) | | The secret key used for the MD5 signature calculation. This is required if `signature.enabled` is `true`. |
| `signature.signature_attribute` | string | No | `signature` | The attribute name in the new JSON body where the calculated signature will be placed. |

### Validation Rules

- `body_attribute` must be a non-empty string.
- `static_params` must be a JSON object where keys are strings and values are strings or numbers.
- `signature` must be a JSON object.
- If `signature.enabled` is `true`, then `signature.secret_key` must be a non-empty string.
- `signature.signature_attribute` must be a non-empty string.

### Example Configuration

```json
{
  "body_attribute": "content",
  "static_params": {
    "appId": "b9a8f7e6d5c4",
    "version": "1.0"
  },
  "signature": {
    "enabled": true,
    "secret_key": "my-super-secret-key",
    "signature_attribute": "sign"
  }
}
```
