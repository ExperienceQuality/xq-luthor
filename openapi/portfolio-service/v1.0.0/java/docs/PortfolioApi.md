# PortfolioApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getPortfolioSummary**](PortfolioApi.md#getPortfolioSummary) | **GET** /api/v1/portfolio/summary |  |
| [**getPortfolioSummaryWithHttpInfo**](PortfolioApi.md#getPortfolioSummaryWithHttpInfo) | **GET** /api/v1/portfolio/summary |  |



## getPortfolioSummary

> PortfolioSummary getPortfolioSummary(currency)



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.auth.*;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.PortfolioApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        PortfolioApi apiInstance = new PortfolioApi(defaultClient);
        String currency = "VND"; // String | 
        try {
            PortfolioSummary result = apiInstance.getPortfolioSummary(currency);
            System.out.println(result);
        } catch (ApiException e) {
            System.err.println("Exception when calling PortfolioApi#getPortfolioSummary");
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
| **currency** | **String**|  | [optional] [default to VND] |

### Return type

[**PortfolioSummary**](PortfolioSummary.md)


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Portfolio summary as of the latest valuation snapshot. |  -  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |

## getPortfolioSummaryWithHttpInfo

> ApiResponse<PortfolioSummary> getPortfolioSummaryWithHttpInfo(currency)



### Example

```java
// Import classes:
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.invoker.ApiResponse;
import com.experiencequality.portfolioservice.invoker.Configuration;
import com.experiencequality.portfolioservice.invoker.auth.*;
import com.experiencequality.portfolioservice.invoker.models.*;
import com.experiencequality.portfolioservice.api.PortfolioApi;

public class Example {
    public static void main(String[] args) {
        ApiClient defaultClient = Configuration.getDefaultApiClient();
        defaultClient.setBasePath("http://localhost");
        
        // Configure HTTP bearer authorization: bearerAuth
        HttpBearerAuth bearerAuth = (HttpBearerAuth) defaultClient.getAuthentication("bearerAuth");
        bearerAuth.setBearerToken("BEARER TOKEN");

        PortfolioApi apiInstance = new PortfolioApi(defaultClient);
        String currency = "VND"; // String | 
        try {
            ApiResponse<PortfolioSummary> response = apiInstance.getPortfolioSummaryWithHttpInfo(currency);
            System.out.println("Status code: " + response.getStatusCode());
            System.out.println("Response headers: " + response.getHeaders());
            System.out.println("Response body: " + response.getData());
        } catch (ApiException e) {
            System.err.println("Exception when calling PortfolioApi#getPortfolioSummary");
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
| **currency** | **String**|  | [optional] [default to VND] |

### Return type

ApiResponse<[**PortfolioSummary**](PortfolioSummary.md)>


### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json, application/problem+json

### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | Portfolio summary as of the latest valuation snapshot. |  -  |
| **400** | Request validation failed. |  -  |
| **401** | Missing, invalid, expired, or unacceptable access token. |  -  |

