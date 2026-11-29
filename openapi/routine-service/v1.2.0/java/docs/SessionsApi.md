# SessionsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**addSession**](SessionsApi.md#addSession) | **POST** /api/v1/routines/{routineId}/sessions |  |
| [**addSessionWithHttpInfo**](SessionsApi.md#addSessionWithHttpInfo) | **POST** /api/v1/routines/{routineId}/sessions |  |
| [**deleteSession**](SessionsApi.md#deleteSession) | **DELETE** /api/v1/routines/{routineId}/sessions/{sessionId} |  |
| [**deleteSessionWithHttpInfo**](SessionsApi.md#deleteSessionWithHttpInfo) | **DELETE** /api/v1/routines/{routineId}/sessions/{sessionId} |  |
| [**getSession**](SessionsApi.md#getSession) | **GET** /api/v1/routines/{routineId}/sessions/{sessionId} |  |
| [**getSessionWithHttpInfo**](SessionsApi.md#getSessionWithHttpInfo) | **GET** /api/v1/routines/{routineId}/sessions/{sessionId} |  |
| [**replaceSession**](SessionsApi.md#replaceSession) | **PUT** /api/v1/routines/{routineId}/sessions/{sessionId} |  |
| [**replaceSessionWithHttpInfo**](SessionsApi.md#replaceSessionWithHttpInfo) | **PUT** /api/v1/routines/{routineId}/sessions/{sessionId} |  |



## addSession

> Session addSession(ifMatch, routineId, sessionWrite)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        SessionWrite sessionWrite = new SessionWrite(); // SessionWrite | 
        try {
            Session result = apiInstance.addSession(ifMatch, routineId, sessionWrite);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#addSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Reason: " + e.getResponseBody());
            System.err.println("Response headers: " + e.getResponseHeaders());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionWrite** | [**SessionWrite**](SessionWrite.md)|  | |

### Return type

[**Session**](Session.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Session created. |  * ETag -  <br>  * Location -  <br>  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **409** | Domain conflict, such as an archived routine. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |

## addSessionWithHttpInfo

> ApiResponse<Session> addSessionWithHttpInfo(ifMatch, routineId, sessionWrite)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.ApiResponse;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        SessionWrite sessionWrite = new SessionWrite(); // SessionWrite | 
        try {
            ApiResponse<Session> response = apiInstance.addSessionWithHttpInfo(ifMatch, routineId, sessionWrite);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#addSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Response headers: " + e.getResponseHeaders());
            System.err.println("Reason: " + e.getResponseBody());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionWrite** | [**SessionWrite**](SessionWrite.md)|  | |

### Return type

ApiResponse<[**Session**](Session.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Session created. |  * ETag -  <br>  * Location -  <br>  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **409** | Domain conflict, such as an archived routine. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |


## deleteSession

> void deleteSession(ifMatch, routineId, sessionId)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        try {
            apiInstance.deleteSession(ifMatch, routineId, sessionId);
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#deleteSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Reason: " + e.getResponseBody());
            System.err.println("Response headers: " + e.getResponseHeaders());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |

### Return type


null (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | Session deleted and remaining positions compacted. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |

## deleteSessionWithHttpInfo

> ApiResponse<Void> deleteSessionWithHttpInfo(ifMatch, routineId, sessionId)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.ApiResponse;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        try {
            ApiResponse<Void> response = apiInstance.deleteSessionWithHttpInfo(ifMatch, routineId, sessionId);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#deleteSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Response headers: " + e.getResponseHeaders());
            System.err.println("Reason: " + e.getResponseBody());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |

### Return type


ApiResponse<Void>

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | Session deleted and remaining positions compacted. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |


## getSession

> Session getSession(routineId, sessionId)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        try {
            Session result = apiInstance.getSession(routineId, sessionId);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#getSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Reason: " + e.getResponseBody());
            System.err.println("Response headers: " + e.getResponseHeaders());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |

### Return type

[**Session**](Session.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Session details. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |

## getSessionWithHttpInfo

> ApiResponse<Session> getSessionWithHttpInfo(routineId, sessionId)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.ApiResponse;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        try {
            ApiResponse<Session> response = apiInstance.getSessionWithHttpInfo(routineId, sessionId);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#getSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Response headers: " + e.getResponseHeaders());
            System.err.println("Reason: " + e.getResponseBody());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |

### Return type

ApiResponse<[**Session**](Session.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Session details. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |


## replaceSession

> Session replaceSession(ifMatch, routineId, sessionId, sessionWrite)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        SessionWrite sessionWrite = new SessionWrite(); // SessionWrite | 
        try {
            Session result = apiInstance.replaceSession(ifMatch, routineId, sessionId, sessionWrite);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#replaceSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Reason: " + e.getResponseBody());
            System.err.println("Response headers: " + e.getResponseHeaders());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |
| **sessionWrite** | [**SessionWrite**](SessionWrite.md)|  | |

### Return type

[**Session**](Session.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Session replaced. |  * ETag -  <br>  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **409** | Domain conflict, such as an archived routine. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |

## replaceSessionWithHttpInfo

> ApiResponse<Session> replaceSessionWithHttpInfo(ifMatch, routineId, sessionId, sessionWrite)



### Example

```java
// Import classes:
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.invoker.ApiResponse;
import com.experiencequality.routineservice.invoker.Configuration;
import com.experiencequality.routineservice.invoker.auth.*;
import com.experiencequality.routineservice.invoker.models.*;
import com.experiencequality.routineservice.api.SessionsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        SessionsApi apiInstance = new SessionsApi(defaultClient);
        String ifMatch = "ifMatch_example"; // String | 
        UUID routineId = UUID.randomUUID(); // UUID | 
        UUID sessionId = UUID.randomUUID(); // UUID | 
        SessionWrite sessionWrite = new SessionWrite(); // SessionWrite | 
        try {
            ApiResponse<Session> response = apiInstance.replaceSessionWithHttpInfo(ifMatch, routineId, sessionId, sessionWrite);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling SessionsApi#replaceSession");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Response headers: " + e.getResponseHeaders());
            System.err.println("Reason: " + e.getResponseBody());
            e.printStackTrace();
        }
    }
}
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **ifMatch** | **String**|  | |
| **routineId** | **UUID**|  | |
| **sessionId** | **UUID**|  | |
| **sessionWrite** | [**SessionWrite**](SessionWrite.md)|  | |

### Return type

ApiResponse<[**Session**](Session.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Session replaced. |  * ETag -  <br>  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Resource does not exist or is not owned by the authenticated principal. |  -  |
| **409** | Domain conflict, such as an archived routine. |  -  |
| **412** | If-Match does not match the current routine version. |  -  |
| **428** | Required If-Match header is missing. |  -  |

