export type ClientOptions = {
    baseUrl: `${string}://${string}` | (string & {});
};
export type CurrencyCode = string;
export type DecimalString = string;
export type PositiveDecimalString = string;
export type Money = {
    amount: DecimalString;
    currency: CurrencyCode;
};
export type ExchangeRate = {
    from: CurrencyCode;
    to: CurrencyCode;
    rate: PositiveDecimalString;
};
export type PortfolioAssetSummary = {
    id: string;
    code: string;
    name: string;
    assetType: string;
    units: DecimalString;
    unitPrice: Money;
    value: Money;
    convertedValue: Money;
};
export type PortfolioSummary = {
    asOf: string;
    totalValue: Money;
    assetCount: number;
    exchangeRates: Array<ExchangeRate>;
    assets: Array<PortfolioAssetSummary>;
};
export type Problem = {
    type: string;
    title: string;
    status: number;
    detail: string;
    code: string;
    violations?: Array<{
        field: string;
        message: string;
    }>;
};
export type LivenessData = {
    body?: never;
    path?: never;
    query?: never;
    url: '/livez';
};
export type LivenessResponses = {
    /**
     * Service is alive.
     */
    200: unknown;
};
export type ReadinessData = {
    body?: never;
    path?: never;
    query?: never;
    url: '/readyz';
};
export type ReadinessResponses = {
    /**
     * Service is ready.
     */
    200: unknown;
};
export type GetPortfolioSummaryData = {
    body?: never;
    path?: never;
    query?: {
        currency?: string;
    };
    url: '/api/v1/portfolio/summary';
};
export type GetPortfolioSummaryErrors = {
    /**
     * Request validation failed.
     */
    400: Problem;
    /**
     * Missing, invalid, expired, or unacceptable access token.
     */
    401: Problem;
};
export type GetPortfolioSummaryError = GetPortfolioSummaryErrors[keyof GetPortfolioSummaryErrors];
export type GetPortfolioSummaryResponses = {
    /**
     * Portfolio summary as of the latest valuation snapshot.
     */
    200: PortfolioSummary;
};
export type GetPortfolioSummaryResponse = GetPortfolioSummaryResponses[keyof GetPortfolioSummaryResponses];
//# sourceMappingURL=types.gen.d.ts.map