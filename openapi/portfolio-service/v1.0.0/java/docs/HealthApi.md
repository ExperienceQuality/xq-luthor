# HealthApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**liveness**](HealthApi.md#liveness) | **GET** /livez |  |
| [**livenessWithHttpInfo**](HealthApi.md#livenessWithHttpInfo) | **GET** /livez |  |
| [**readiness**](HealthApi.md#readiness) | **GET** /readyz |  |
| [**readinessWithHttpInfo**](HealthApi.md#readinessWithHttpInfo) | **GET** /readyz |  |



## liveness

> void liveness()



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.HealthApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");

        HealthApi apiInstance = new HealthApi(defaultClient);
        try {
            apiInstance.liveness();
        } catch (ApiException e) {
            System.err.println("Exception when calling HealthApi#liveness");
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


null (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Service is alive. |  -  |

## livenessWithHttpInfo

> ApiResponse<Void> livenessWithHttpInfo()



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.ApiResponse;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.HealthApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");

        HealthApi apiInstance = new HealthApi(defaultClient);
        try {
            ApiResponse<Void> response = apiInstance.livenessWithHttpInfo();
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
        } catch (ApiException e) {
            System.err.println("Exception when calling HealthApi#liveness");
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


ApiResponse<Void>

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Service is alive. |  -  |


## readiness

> void readiness()



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.HealthApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");

        HealthApi apiInstance = new HealthApi(defaultClient);
        try {
            apiInstance.readiness();
        } catch (ApiException e) {
            System.err.println("Exception when calling HealthApi#readiness");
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


null (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Service is ready. |  -  |

## readinessWithHttpInfo

> ApiResponse<Void> readinessWithHttpInfo()



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.ApiResponse;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.HealthApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");

        HealthApi apiInstance = new HealthApi(defaultClient);
        try {
            ApiResponse<Void> response = apiInstance.readinessWithHttpInfo();
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
        } catch (ApiException e) {
            System.err.println("Exception when calling HealthApi#readiness");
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


ApiResponse<Void>

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Service is ready. |  -  |

