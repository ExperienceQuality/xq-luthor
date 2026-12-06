# ExerciseLogsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**createExerciseLog**](ExerciseLogsApi.md#createExerciseLog) | **POST** /api/v1/exercise-logs | Create an exercise log for the authenticated user. |
| [**createExerciseLogWithHttpInfo**](ExerciseLogsApi.md#createExerciseLogWithHttpInfo) | **POST** /api/v1/exercise-logs | Create an exercise log for the authenticated user. |
| [**getExerciseLog**](ExerciseLogsApi.md#getExerciseLog) | **GET** /api/v1/exercise-logs/{exerciseLogId} | Get one exercise log owned by the authenticated user. |
| [**getExerciseLogWithHttpInfo**](ExerciseLogsApi.md#getExerciseLogWithHttpInfo) | **GET** /api/v1/exercise-logs/{exerciseLogId} | Get one exercise log owned by the authenticated user. |
| [**listDistinctExercises**](ExerciseLogsApi.md#listDistinctExercises) | **GET** /api/v1/exercise-logs/exercises | List distinct exercise names used by the authenticated user. |
| [**listDistinctExercisesWithHttpInfo**](ExerciseLogsApi.md#listDistinctExercisesWithHttpInfo) | **GET** /api/v1/exercise-logs/exercises | List distinct exercise names used by the authenticated user. |
| [**listExerciseLogs**](ExerciseLogsApi.md#listExerciseLogs) | **GET** /api/v1/exercise-logs | List the authenticated user&#39;s exercise logs. |
| [**listExerciseLogsWithHttpInfo**](ExerciseLogsApi.md#listExerciseLogsWithHttpInfo) | **GET** /api/v1/exercise-logs | List the authenticated user&#39;s exercise logs. |



## createExerciseLog

> ExerciseLog createExerciseLog(createExerciseLogRequest)

Create an exercise log for the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        CreateExerciseLogRequest createExerciseLogRequest = new CreateExerciseLogRequest(); // CreateExerciseLogRequest | 
        try {
            ExerciseLog result = apiInstance.createExerciseLog(createExerciseLogRequest);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#createExerciseLog");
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
| **createExerciseLogRequest** | [**CreateExerciseLogRequest**](CreateExerciseLogRequest.md)|  | |

### Return type

[**ExerciseLog**](ExerciseLog.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Exercise log created. |  * Location -  <br>  |
| **400** | Invalid request. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **409** | Request conflicts with persisted data. |  -  |

## createExerciseLogWithHttpInfo

> ApiResponse<ExerciseLog> createExerciseLogWithHttpInfo(createExerciseLogRequest)

Create an exercise log for the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.ApiResponse;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        CreateExerciseLogRequest createExerciseLogRequest = new CreateExerciseLogRequest(); // CreateExerciseLogRequest | 
        try {
            ApiResponse<ExerciseLog> response = apiInstance.createExerciseLogWithHttpInfo(createExerciseLogRequest);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#createExerciseLog");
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
| **createExerciseLogRequest** | [**CreateExerciseLogRequest**](CreateExerciseLogRequest.md)|  | |

### Return type

ApiResponse<[**ExerciseLog**](ExerciseLog.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Exercise log created. |  * Location -  <br>  |
| **400** | Invalid request. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **409** | Request conflicts with persisted data. |  -  |


## getExerciseLog

> ExerciseLog getExerciseLog(exerciseLogId)

Get one exercise log owned by the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        Long exerciseLogId = 56L; // Long | 
        try {
            ExerciseLog result = apiInstance.getExerciseLog(exerciseLogId);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#getExerciseLog");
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
| **exerciseLogId** | **Long**|  | |

### Return type

[**ExerciseLog**](ExerciseLog.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Exercise log. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Exercise log does not exist or is not owned by the authenticated principal. |  -  |

## getExerciseLogWithHttpInfo

> ApiResponse<ExerciseLog> getExerciseLogWithHttpInfo(exerciseLogId)

Get one exercise log owned by the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.ApiResponse;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        Long exerciseLogId = 56L; // Long | 
        try {
            ApiResponse<ExerciseLog> response = apiInstance.getExerciseLogWithHttpInfo(exerciseLogId);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#getExerciseLog");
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
| **exerciseLogId** | **Long**|  | |

### Return type

ApiResponse<[**ExerciseLog**](ExerciseLog.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Exercise log. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |
| **404** | Exercise log does not exist or is not owned by the authenticated principal. |  -  |


## listDistinctExercises

> List<ExerciseSummary> listDistinctExercises()

List distinct exercise names used by the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        try {
            List<ExerciseSummary> result = apiInstance.listDistinctExercises();
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#listDistinctExercises");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Reason: " + e.getResponseBody());
            System.err.println("Response headers: " + e.getResponseHeaders());
            e.printStackTrace();
        }
    }
}
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**List&lt;ExerciseSummary&gt;**](ExerciseSummary.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Exercise usage summaries. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |

## listDistinctExercisesWithHttpInfo

> ApiResponse<List<ExerciseSummary>> listDistinctExercisesWithHttpInfo()

List distinct exercise names used by the authenticated user.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.ApiResponse;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        try {
            ApiResponse<List<ExerciseSummary>> response = apiInstance.listDistinctExercisesWithHttpInfo();
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#listDistinctExercises");
            System.err.println("Status code: " + e.getCode());
            System.err.println("Response headers: " + e.getResponseHeaders());
            System.err.println("Reason: " + e.getResponseBody());
            e.printStackTrace();
        }
    }
}
```

### Parameters

This endpoint does not need any parameter.

### Return type

ApiResponse<[**List&lt;ExerciseSummary&gt;**](ExerciseSummary.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Exercise usage summaries. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |


## listExerciseLogs

> ExerciseLogPage listExerciseLogs(exerciseName, exerciseNames, sort, limit, cursor)

List the authenticated user&#39;s exercise logs.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        String exerciseName = "exerciseName_example"; // String | Case-insensitive exact exercise-name filter.
        List<String> exerciseNames = Arrays.asList(); // List<String> | Repeated query parameter; matches any supplied name case-insensitively.
        String sort = "loggedAt"; // String | 
        Integer limit = 20; // Integer | 
        String cursor = "cursor_example"; // String | 
        try {
            ExerciseLogPage result = apiInstance.listExerciseLogs(exerciseName, exerciseNames, sort, limit, cursor);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#listExerciseLogs");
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
| **exerciseName** | **String**| Case-insensitive exact exercise-name filter. | [optional] |
| **exerciseNames** | [**List&lt;String&gt;**](String.md)| Repeated query parameter; matches any supplied name case-insensitively. | [optional] |
| **sort** | **String**|  | [optional] [default to loggedAt] [enum: loggedAt, highestSetVolume] |
| **limit** | **Integer**|  | [optional] [default to 20] |
| **cursor** | **String**|  | [optional] |

### Return type

[**ExerciseLogPage**](ExerciseLogPage.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Page of exercise logs. |  -  |
| **400** | Invalid request. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |

## listExerciseLogsWithHttpInfo

> ApiResponse<ExerciseLogPage> listExerciseLogsWithHttpInfo(exerciseName, exerciseNames, sort, limit, cursor)

List the authenticated user&#39;s exercise logs.

### Example

```java
// Import classes:
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.invoker.ApiResponse;
import com.experiencequality.exerciseservice.invoker.Configuration;
import com.experiencequality.exerciseservice.invoker.auth.*;
import com.experiencequality.exerciseservice.invoker.models.*;
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        ExerciseLogsApi apiInstance = new ExerciseLogsApi(defaultClient);
        String exerciseName = "exerciseName_example"; // String | Case-insensitive exact exercise-name filter.
        List<String> exerciseNames = Arrays.asList(); // List<String> | Repeated query parameter; matches any supplied name case-insensitively.
        String sort = "loggedAt"; // String | 
        Integer limit = 20; // Integer | 
        String cursor = "cursor_example"; // String | 
        try {
            ApiResponse<ExerciseLogPage> response = apiInstance.listExerciseLogsWithHttpInfo(exerciseName, exerciseNames, sort, limit, cursor);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling ExerciseLogsApi#listExerciseLogs");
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
| **exerciseName** | **String**| Case-insensitive exact exercise-name filter. | [optional] |
| **exerciseNames** | [**List&lt;String&gt;**](String.md)| Repeated query parameter; matches any supplied name case-insensitively. | [optional] |
| **sort** | **String**|  | [optional] [default to loggedAt] [enum: loggedAt, highestSetVolume] |
| **limit** | **Integer**|  | [optional] [default to 20] |
| **cursor** | **String**|  | [optional] |

### Return type

ApiResponse<[**ExerciseLogPage**](ExerciseLogPage.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Page of exercise logs. |  -  |
| **400** | Invalid request. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |

